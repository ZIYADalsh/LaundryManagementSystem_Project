-- =============================================================
-- Laundry Management System Database Script
-- Ready SQL script for MySQL / MariaDB using XAMPP
-- Project stack: Laravel 10 + PHP + MySQL
-- Database name: laundry_system
-- =============================================================

SET NAMES utf8mb4;
SET time_zone = '+00:00';

CREATE DATABASE IF NOT EXISTS `laundry_system`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `laundry_system`;

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS `payments`;
DROP TABLE IF EXISTS `delivery_statuses`;
DROP TABLE IF EXISTS `invoices`;
DROP TABLE IF EXISTS `order_details`;
DROP TABLE IF EXISTS `pricing`;
DROP TABLE IF EXISTS `orders`;
DROP TABLE IF EXISTS `catalog`;
DROP TABLE IF EXISTS `settings`;
DROP TABLE IF EXISTS `users`;
DROP TABLE IF EXISTS `migrations`;

SET FOREIGN_KEY_CHECKS = 1;

-- =============================================================
-- 1) Users table
-- Stores admin, employee, and customer accounts.
-- Login uses number_phone + password.
-- =============================================================
CREATE TABLE `users` (
  `user_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `full_name` VARCHAR(150) NOT NULL,
  `number_phone` VARCHAR(30) NOT NULL,
  `location` VARCHAR(255) NOT NULL,
  `password` VARCHAR(255) NULL,
  `role` ENUM('admin','employee','customer') NOT NULL DEFAULT 'customer',
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  `remember_token` VARCHAR(100) NULL,
  `created_at` TIMESTAMP NULL DEFAULT NULL,
  `updated_at` TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `users_number_phone_unique` (`number_phone`),
  KEY `users_role_index` (`role`),
  KEY `users_is_active_index` (`is_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================
-- 2) Catalog table
-- Stores both laundry items and services.
-- catalog_type = item or service.
-- =============================================================
CREATE TABLE `catalog` (
  `catalog_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `catalog_type` VARCHAR(50) NOT NULL,
  `catalog_name` VARCHAR(150) NOT NULL,
  PRIMARY KEY (`catalog_id`),
  KEY `catalog_catalog_type_index` (`catalog_type`),
  KEY `catalog_catalog_name_index` (`catalog_name`),
  UNIQUE KEY `catalog_type_name_unique` (`catalog_type`, `catalog_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================
-- 3) Orders table
-- Main order header linked to one customer in users table.
-- =============================================================
CREATE TABLE `orders` (
  `order_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `order_date` DATE NOT NULL,
  `order_time` TIME NOT NULL,
  `order_continue` VARCHAR(50) NOT NULL DEFAULT 'normal',
  `urgent_flag` TINYINT(1) NOT NULL DEFAULT 0,
  `delivery_required` TINYINT(1) NOT NULL DEFAULT 0,
  `expected_pickup_at` DATETIME NULL DEFAULT NULL,
  PRIMARY KEY (`order_id`),
  KEY `orders_user_id_index` (`user_id`),
  KEY `orders_order_date_index` (`order_date`),
  CONSTRAINT `orders_user_id_foreign`
    FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================
-- 4) Pricing table
-- Links item + service and stores base price, urgent extra, delivery price.
-- =============================================================
CREATE TABLE `pricing` (
  `pricing_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `item_catalog_id` BIGINT UNSIGNED NOT NULL,
  `service_catalog_id` BIGINT UNSIGNED NOT NULL,
  `base_price` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `urgent_extra` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `delivery_price` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (`pricing_id`),
  UNIQUE KEY `pricing_item_service_unique` (`item_catalog_id`, `service_catalog_id`),
  KEY `pricing_item_catalog_id_index` (`item_catalog_id`),
  KEY `pricing_service_catalog_id_index` (`service_catalog_id`),
  CONSTRAINT `pricing_item_catalog_id_foreign`
    FOREIGN KEY (`item_catalog_id`) REFERENCES `catalog` (`catalog_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `pricing_service_catalog_id_foreign`
    FOREIGN KEY (`service_catalog_id`) REFERENCES `catalog` (`catalog_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================
-- 5) Order Details table
-- Stores every item/service line in an order and calculated line totals.
-- =============================================================
CREATE TABLE `order_details` (
  `order_detail_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `order_id` BIGINT UNSIGNED NOT NULL,
  `item_catalog_id` BIGINT UNSIGNED NOT NULL,
  `service_catalog_id` BIGINT UNSIGNED NOT NULL,
  `quantity` INT UNSIGNED NOT NULL DEFAULT 1,
  `customer_note` TEXT NULL,
  `base_price` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `base_total` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `urgent_extra` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `urgent_extra_total` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `delivery_required` TINYINT(1) NOT NULL DEFAULT 0,
  `delivery_fee` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `delivery_price` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `urgency_level` VARCHAR(50) NOT NULL DEFAULT 'normal',
  `line_total` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (`order_detail_id`),
  KEY `order_details_order_id_index` (`order_id`),
  KEY `order_details_item_catalog_id_index` (`item_catalog_id`),
  KEY `order_details_service_catalog_id_index` (`service_catalog_id`),
  CONSTRAINT `order_details_order_id_foreign`
    FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `order_details_item_catalog_id_foreign`
    FOREIGN KEY (`item_catalog_id`) REFERENCES `catalog` (`catalog_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `order_details_service_catalog_id_foreign`
    FOREIGN KEY (`service_catalog_id`) REFERENCES `catalog` (`catalog_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================
-- 6) Invoices table
-- One order can generate one or two invoices: normal and/or urgent.
-- invoice_group_number groups invoices belonging to the same order.
-- =============================================================
CREATE TABLE `invoices` (
  `invoice_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `order_id` BIGINT UNSIGNED NOT NULL,
  `invoice_group_number` VARCHAR(255) NULL,
  `invoice_type` ENUM('normal','urgent') NOT NULL DEFAULT 'normal',
  `invoice_date` DATE NOT NULL,
  `invoice_time` TIME NOT NULL,
  `invoice_status` VARCHAR(50) NOT NULL DEFAULT 'unpaid',
  `total_amount` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `paid_amount` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `remaining_amount` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `created_at` TIMESTAMP NULL DEFAULT NULL,
  `updated_at` TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (`invoice_id`),
  KEY `invoices_order_id_index` (`order_id`),
  KEY `invoices_invoice_group_number_index` (`invoice_group_number`),
  KEY `invoices_invoice_type_index` (`invoice_type`),
  KEY `invoices_invoice_status_index` (`invoice_status`),
  KEY `invoices_invoice_date_index` (`invoice_date`),
  CONSTRAINT `invoices_order_id_foreign`
    FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================
-- 7) Payments table
-- Stores invoice payments and supports partial/full payment tracking.
-- =============================================================
CREATE TABLE `payments` (
  `payment_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `invoice_id` BIGINT UNSIGNED NOT NULL,
  `amount` DECIMAL(10,2) NOT NULL,
  `method` VARCHAR(50) NOT NULL,
  `payment_date` TIMESTAMP NULL DEFAULT NULL,
  `created_at` TIMESTAMP NULL DEFAULT NULL,
  `updated_at` TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (`payment_id`),
  KEY `payments_invoice_id_index` (`invoice_id`),
  CONSTRAINT `payments_invoice_id_foreign`
    FOREIGN KEY (`invoice_id`) REFERENCES `invoices` (`invoice_id`)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================
-- 8) Delivery Statuses table
-- Stores order delivery/status history.
-- =============================================================
CREATE TABLE `delivery_statuses` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `order_id` BIGINT UNSIGNED NOT NULL,
  `status` VARCHAR(255) NOT NULL,
  `updated_at` TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `delivery_statuses_order_id_index` (`order_id`),
  CONSTRAINT `delivery_statuses_order_id_foreign`
    FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================
-- 9) Settings table
-- Stores configurable business settings such as delivery fee and urgency percent.
-- =============================================================
CREATE TABLE `settings` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `key` VARCHAR(255) NOT NULL,
  `value` VARCHAR(255) NOT NULL,
  `created_at` TIMESTAMP NULL DEFAULT NULL,
  `updated_at` TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `settings_key_unique` (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================
-- 10) Laravel migrations table
-- Added so Laravel does not try to re-run existing migrations if this SQL is imported.
-- =============================================================
CREATE TABLE `migrations` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `migration` VARCHAR(255) NOT NULL,
  `batch` INT NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================
-- Initial Data / Seeders
-- =============================================================
-- Default users
-- Login accounts:
-- Admin    : 7777777788 / admin123
-- Employee : 0555555555 / employee123
-- Customer : 0500000001 / customer123
INSERT INTO `users` (`full_name`, `number_phone`, `location`, `password`, `role`, `is_active`, `created_at`, `updated_at`) VALUES
  ('مدير النظام', '7777777788', 'الرياض', '$2y$12$73VO5WgK1egT1KM5.nFDs.Ebjmbl4jpfL66XG.3PEd5but8ILTmtm', 'admin', 1, NOW(), NOW()),
  ('أحمد الموظف', '0555555555', 'جدة', '$2y$12$cdILkar3qFSFiVa91ccPCOqvaYa1xGeAqZEwnRVCsL2bx9SZN9lue', 'employee', 1, NOW(), NOW()),
  ('فهد العميل', '0500000001', 'الدمام', '$2y$12$klm/Sij8XqZQrK6220UK2upGkMXgUh42MVvki2mJOdpkvZwy9NNHC', 'customer', 1, NOW(), NOW()),
  ('خالد غير نشط', '0500000002', 'مكة', '$2y$12$42EYsKZVH2fnFRlgxt5HOeAxDdQGnOSw8XkzWg1BMy5XpFCaDRZ5G', 'customer', 0, NOW(), NOW());

-- Catalog items and services
INSERT INTO `catalog` (`catalog_type`, `catalog_name`) VALUES
  ('item', 'الثوب'),
  ('item', 'الشال'),
  ('item', 'الشال الصوف'),
  ('item', 'الكوت'),
  ('item', 'البدلة'),
  ('item', 'البطانية صغير'),
  ('item', 'البطانية وسط'),
  ('item', 'البطانية كبير'),
  ('item', 'فساتين'),
  ('item', 'فساتين افراح'),
  ('item', 'فساتين سهرات'),
  ('item', 'يورقان'),
  ('item', 'يورقانات وسط'),
  ('item', 'يورقانات'),
  ('item', 'المعوز'),
  ('item', 'شمزان'),
  ('item', 'بنطلون'),
  ('item', 'جاكت يلق'),
  ('item', 'جاكت'),
  ('item', 'دجلة'),
  ('item', 'طراحات خفيف'),
  ('item', 'طراحات ثقيل'),
  ('item', 'منشفة'),
  ('item', 'منشفة الحج'),
  ('item', 'الدجلة'),
  ('item', 'فستان عادي'),
  ('item', 'فستان الافراح'),
  ('item', 'بدلة كاملة'),
  ('service', 'غسيل وكوي'),
  ('service', 'غسيل بخار مع كوي'),
  ('service', 'تنظيف جاف'),
  ('service', 'كوي');

-- Pricing records: base_price and urgent_extra = 30% of base price
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 300.00, 90.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'غسيل وكوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'الثوب';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 300.00, 90.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'غسيل وكوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'الشال';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 300.00, 90.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'غسيل وكوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'الشال الصوف';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 500.00, 150.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'غسيل وكوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'الكوت';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 700.00, 210.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'غسيل بخار مع كوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'الكوت';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 1300.00, 390.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'تنظيف جاف'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'الكوت';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 2300.00, 690.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'تنظيف جاف'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'البدلة';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 1500.00, 450.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'غسيل وكوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'البدلة';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 1000.00, 300.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'كوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'البطانية صغير';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 2000.00, 600.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'كوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'البطانية وسط';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 3000.00, 900.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'كوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'البطانية كبير';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 1000.00, 300.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'غسيل وكوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'فساتين';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 8000.00, 2400.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'غسيل وكوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'فساتين افراح';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 1500.00, 450.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'غسيل وكوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'فساتين سهرات';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 2000.00, 600.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'غسيل وكوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'يورقان';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 1300.00, 390.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'كوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'يورقانات وسط';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 3000.00, 900.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'تنظيف جاف'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'يورقانات';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 300.00, 90.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'غسيل وكوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'المعوز';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 300.00, 90.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'غسيل وكوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'شمزان';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 300.00, 90.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'غسيل وكوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'بنطلون';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 400.00, 120.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'غسيل وكوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'جاكت يلق';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 300.00, 90.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'غسيل وكوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'جاكت';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 800.00, 240.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'تنظيف جاف'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'جاكت';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 1500.00, 450.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'غسيل وكوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'دجلة';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 2000.00, 600.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'تنظيف جاف'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'دجلة';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 800.00, 240.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'غسيل وكوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'طراحات خفيف';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 1500.00, 450.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'غسيل وكوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'طراحات ثقيل';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 400.00, 120.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'كوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'منشفة';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 600.00, 180.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'غسيل وكوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'منشفة الحج';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 300.00, 90.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'كوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'الكوت';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 200.00, 60.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'كوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'الثوب';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 200.00, 60.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'كوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'الشال';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 300.00, 90.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'كوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'الدجلة';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 300.00, 90.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'كوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'فستان عادي';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 2000.00, 600.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'كوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'فستان الافراح';
INSERT INTO `pricing` (`item_catalog_id`, `service_catalog_id`, `base_price`, `urgent_extra`, `delivery_price`)
SELECT i.`catalog_id`, s.`catalog_id`, 300.00, 90.00, 0.00
FROM `catalog` i
JOIN `catalog` s ON s.`catalog_type` = 'service' AND s.`catalog_name` = 'كوي'
WHERE i.`catalog_type` = 'item' AND i.`catalog_name` = 'بدلة كاملة';

-- System settings
INSERT INTO `settings` (`key`, `value`, `created_at`, `updated_at`) VALUES
  ('delivery_fee', '500', NOW(), NOW()),
  ('urgent_percentage', '30', NOW(), NOW()),
  ('normal_pickup_days', '2', NOW(), NOW()),
  ('urgent_3h_hours', '3', NOW(), NOW()),
  ('urgent_5h_hours', '5', NOW(), NOW()),
  ('urgent_half_day_hours', '12', NOW(), NOW());

-- Mark Laravel migrations as executed
INSERT INTO `migrations` (`migration`, `batch`) VALUES
  ('2024_10_01_000001_create_users_table', 1),
  ('2024_10_01_000002_create_catalog_table', 1),
  ('2024_10_01_000003_create_orders_table', 1),
  ('2024_10_01_000004_create_pricing_table', 1),
  ('2024_10_01_000005_create_order_details_table', 1),
  ('2024_10_01_000006_create_invoices_table', 1),
  ('2025_01_01_000007_create_payments_table', 1),
  ('2025_01_01_000008_create_delivery_statuses_table', 1),
  ('2025_01_01_000009_create_settings_table', 1),
  ('2025_01_15_000000_add_auth_fields_to_users_table', 1),
  ('2025_01_15_000001_add_price_columns_to_order_details_table', 1),
  ('2026_05_09_151520_update_invoices_for_split_bills', 1),
  ('2026_05_09_235959_ensure_split_invoice_schema_is_ready', 1);

-- =============================================================
-- Quick verification queries
-- =============================================================
SELECT 'Database created successfully' AS message;
SELECT COUNT(*) AS users_count FROM `users`;
SELECT COUNT(*) AS catalog_count FROM `catalog`;
SELECT COUNT(*) AS pricing_count FROM `pricing`;
SELECT COUNT(*) AS settings_count FROM `settings`;
