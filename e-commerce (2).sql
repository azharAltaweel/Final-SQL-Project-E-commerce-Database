-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Sep 23, 2025 at 02:25 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.0.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `e-commerce`
--

DELIMITER $$
--
-- Procedures
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `CreateNewOrder` (IN `p_user_id` INT, IN `p_product_id` INT, IN `p_quantity` INT)   BEGIN
    DECLARE v_order_id INT;
    DECLARE v_price DECIMAL(10,2);

    -- Get product price
    SELECT price INTO v_price
    FROM Products
    WHERE product_id = p_product_id;

    -- Insert a new order (status Pending)
    INSERT INTO Orders (user_id, order_date, status)
    VALUES (p_user_id, NOW(), 'Pending');

    -- Get the ID of the newly created order
    SET v_order_id = LAST_INSERT_ID();

    -- Insert order item
    INSERT INTO OrderItems (order_id, product_id, quantity, price)
    VALUES (v_order_id, p_product_id, p_quantity, v_price);

    -- Update product stock
    UPDATE Products
    SET stock = stock - p_quantity
    WHERE product_id = p_product_id;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

CREATE TABLE `categories` (
  `category_id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `description` varchar(300) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `categories`
--

INSERT INTO `categories` (`category_id`, `name`, `description`) VALUES
(1, 'Electronics', 'Devices and gadgets'),
(2, 'Books', 'Many kinds of books'),
(3, 'Clothing', 'Men and women clothing');

-- --------------------------------------------------------

--
-- Stand-in structure for view `fullorderdetails`
-- (See below for the actual view)
--
CREATE TABLE `fullorderdetails` (
`order_id` int(11)
,`user_name` varchar(100)
,`product_name` varchar(100)
,`quantity` int(11)
,`price` decimal(10,2)
,`total_price` decimal(20,2)
);

-- --------------------------------------------------------

--
-- Table structure for table `orderitems`
--

CREATE TABLE `orderitems` (
  `order_item_id` int(11) NOT NULL,
  `order_id` int(11) DEFAULT NULL,
  `product_id` int(11) DEFAULT NULL,
  `quantity` int(11) DEFAULT NULL,
  `price` decimal(10,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `orderitems`
--

INSERT INTO `orderitems` (`order_item_id`, `order_id`, `product_id`, `quantity`, `price`) VALUES
(2, 1, 5, 2, 20.00),
(3, 1, 8, 3, 15.50),
(4, 2, 2, 1, 1200.00),
(5, 2, 9, 2, 40.10),
(6, 3, 3, 1, 150.00),
(7, 3, 6, 1, 35.00),
(8, 3, 10, 1, 80.80),
(9, 4, 3, 1, 150.00),
(10, 4, 8, 1, 35.00),
(11, 4, 5, 2, 80.00),
(12, 4, 5, 1, 80.00),
(13, 3, 2, 20, 800.00),
(14, 5, 10, 3, 80.00);

--
-- Triggers `orderitems`
--
DELIMITER $$
CREATE TRIGGER `check_stock_before_insert` BEFORE INSERT ON `orderitems` FOR EACH ROW BEGIN
    DECLARE available_stock INT;

    SELECT stock INTO available_stock
    FROM Products
    WHERE product_id = NEW.product_id;

    IF NEW.quantity > available_stock THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: Requested quantity exceeds available stock.';
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `orders`
--

CREATE TABLE `orders` (
  `order_id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `order_date` timestamp NOT NULL DEFAULT current_timestamp(),
  `status` enum('Pending','Shipped','Delivered') DEFAULT 'Pending'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `orders`
--

INSERT INTO `orders` (`order_id`, `user_id`, `order_date`, `status`) VALUES
(1, 1, '2025-09-22 09:14:48', 'Shipped'),
(2, 2, '2025-09-22 09:14:48', 'Shipped'),
(3, 3, '2025-09-22 09:14:48', 'Delivered'),
(4, 5, '2025-09-22 09:14:48', 'Delivered'),
(5, 4, '2025-09-23 00:22:10', 'Pending');

-- --------------------------------------------------------

--
-- Table structure for table `products`
--

CREATE TABLE `products` (
  `product_id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `description` varchar(300) DEFAULT NULL,
  `price` decimal(10,2) DEFAULT NULL,
  `stock` int(11) DEFAULT NULL,
  `category_id` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `products`
--

INSERT INTO `products` (`product_id`, `name`, `description`, `price`, `stock`, `category_id`, `created_at`) VALUES
(2, 'Laptop', 'High performance laptop', 1200.00, 29, 1, '2025-09-22 09:09:07'),
(3, 'Headphones', 'Noise-cancelling headphones', 150.00, 98, 1, '2025-09-22 09:09:07'),
(4, 'Smartwatch', 'Fitness smartwatch', 200.00, 40, 1, '2025-09-22 09:09:07'),
(5, 'Novel - Mystery', 'Bestselling mystery novel', 20.00, 195, 2, '2025-09-22 09:09:07'),
(6, 'Science Book', 'Educational science book', 35.00, 149, 2, '2025-09-22 09:09:07'),
(7, 'History Book', 'Detailed history reference', 25.00, 120, 2, '2025-09-22 09:09:07'),
(8, 'T-Shirt', 'Cotton T-shirt', 15.00, 296, 3, '2025-09-22 09:09:07'),
(9, 'Jeans', 'Slim fit jeans', 40.00, 198, 3, '2025-09-22 09:09:07'),
(10, 'Jacket', 'Winter jacket', 80.00, 96, 3, '2025-09-22 09:09:07');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `user_id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) DEFAULT NULL,
  `password` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`user_id`, `name`, `email`, `password`, `created_at`) VALUES
(1, 'Azhar Abdalmajeed', 'ali@example.com', 'a111', '2025-09-22 09:05:51'),
(2, 'Sara Ahmad', 'sara@example.com', 'b222', '2025-09-22 09:05:51'),
(3, 'Khaled Emran', 'mohammed@example.com', 'c333', '2025-09-22 09:05:51'),
(4, 'Leen Anas', 'huda@example.com', 'd444', '2025-09-22 09:05:51'),
(5, 'Osama Omar', 'omar@example.com', 'e555', '2025-09-22 09:05:51');

-- --------------------------------------------------------

--
-- Structure for view `fullorderdetails`
--
DROP TABLE IF EXISTS `fullorderdetails`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `fullorderdetails`  AS SELECT `o`.`order_id` AS `order_id`, `u`.`name` AS `user_name`, `p`.`name` AS `product_name`, `oi`.`quantity` AS `quantity`, `oi`.`price` AS `price`, `oi`.`quantity`* `oi`.`price` AS `total_price` FROM (((`orders` `o` join `users` `u` on(`o`.`user_id` = `u`.`user_id`)) join `orderitems` `oi` on(`o`.`order_id` = `oi`.`order_id`)) join `products` `p` on(`oi`.`product_id` = `p`.`product_id`)) ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`category_id`);

--
-- Indexes for table `orderitems`
--
ALTER TABLE `orderitems`
  ADD PRIMARY KEY (`order_item_id`),
  ADD KEY `order_id` (`order_id`),
  ADD KEY `product_id` (`product_id`);

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`order_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`product_id`),
  ADD KEY `category_id` (`category_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`user_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `category_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `orderitems`
--
ALTER TABLE `orderitems`
  MODIFY `order_item_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=15;

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `order_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `products`
--
ALTER TABLE `products`
  MODIFY `product_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `user_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `orderitems`
--
ALTER TABLE `orderitems`
  ADD CONSTRAINT `orderitems_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`),
  ADD CONSTRAINT `orderitems_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`);

--
-- Constraints for table `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`);

--
-- Constraints for table `products`
--
ALTER TABLE `products`
  ADD CONSTRAINT `products_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`category_id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
