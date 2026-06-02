-- MySQL dump 10.13  Distrib 8.0.42, for Win64 (x86_64)
--
-- Host: localhost    Database: ecommerce_db
-- ------------------------------------------------------
-- Server version	8.0.42

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `addresses`
--

DROP TABLE IF EXISTS `addresses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `addresses` (
  `id` int NOT NULL AUTO_INCREMENT,
  `buyer_id` int NOT NULL,
  `receiver_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `province` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `city` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `district` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `detail_address` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_default` tinyint DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `buyer_id` (`buyer_id`),
  CONSTRAINT `addresses_ibfk_1` FOREIGN KEY (`buyer_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=29 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `addresses`
--

LOCK TABLES `addresses` WRITE;
/*!40000 ALTER TABLE `addresses` DISABLE KEYS */;
INSERT INTO `addresses` VALUES (1,1,'杨龙龙','1234567890','天津','天津','道里','默认地址114514',1,'2025-11-30 07:44:59','2025-11-30 08:08:52'),(2,2,'买家6','13800138006','北京市','北京市','朝阳区','默认地址2',1,'2025-11-30 07:44:59','2025-11-30 07:44:59'),(3,3,'买家7','13800138007','北京市','北京市','朝阳区','默认地址3',1,'2025-11-30 07:44:59','2025-11-30 07:44:59'),(10,1,'李毅里','88888888','江西省','赣州','石城','法亲王的气氛',0,'2025-12-07 11:39:03','2025-12-07 11:39:03'),(19,5,'而非祈福','1234567800','北京市','北京市','朝阳区','默认地址',1,'2025-12-07 14:40:57','2025-12-07 14:40:57'),(20,5,'幺零零','1234567890','北京','北京','石城','而各个器官',0,'2025-12-07 14:41:37','2025-12-07 14:41:37'),(22,17,'买家17','13800138017','北京市','北京市','朝阳区','默认地址0',1,'2025-12-11 14:49:46','2025-12-11 14:49:46'),(23,21,'买家21','13800138021','北京市','北京市','朝阳区','默认地址0',1,'2025-12-18 11:31:37','2025-12-18 11:31:37'),(26,23,'买家23','13800138023','北京市','北京市','朝阳区','默认地址0',1,'2025-12-21 05:18:50','2025-12-21 05:18:50'),(27,5,'杨龙龙','1234567890','天津','天津','v二五五八','默认地址114514',0,'2025-12-21 05:20:12','2025-12-21 05:20:12'),(28,24,'买家24','13800138024','北京市','北京市','朝阳区','默认地址0',1,'2025-12-21 05:27:12','2025-12-21 05:27:12');
/*!40000 ALTER TABLE `addresses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `appeals`
--

DROP TABLE IF EXISTS `appeals`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `appeals` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `reason` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('pending','approved','rejected','viewed') COLLATE utf8mb4_unicode_ci DEFAULT 'pending',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `processed_at` timestamp NULL DEFAULT NULL,
  `processed_by` int DEFAULT NULL,
  `admin_remarks` text COLLATE utf8mb4_unicode_ci COMMENT '管理员处理备注',
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `processed_by` (`processed_by`),
  CONSTRAINT `appeals_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `appeals_ibfk_2` FOREIGN KEY (`processed_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=27 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `appeals`
--

LOCK TABLES `appeals` WRITE;
/*!40000 ALTER TABLE `appeals` DISABLE KEYS */;
INSERT INTO `appeals` VALUES (16,22,'同年被授予他们是try十三日','viewed','2025-12-21 05:38:50','2025-12-21 05:39:12',1,'十八日桑塔纳让他拿'),(17,22,'等同于都没有，的，td','viewed','2025-12-21 05:41:06','2025-12-21 05:41:28',1,'允许解冻'),(18,22,'是那样set让你们色弱么','viewed','2025-12-21 05:45:17','2025-12-21 05:45:41',1,'达特茅斯他们身上'),(19,5,'我想要解冻','viewed','2025-12-21 06:44:05','2025-12-21 06:44:30',1,'允许解冻'),(20,2,'日本他让你问题呢','viewed','2025-12-21 07:05:37','2025-12-21 07:05:51',1,'儿啊v贴吧那'),(21,2,'三天以内star有那么一天什么是','viewed','2025-12-21 07:23:43','2025-12-21 07:23:58',1,'条内容没人'),(22,2,'爱人不能他们我','viewed','2025-12-21 07:36:24','2025-12-21 07:36:35',1,'什么人，'),(23,22,'率塔恩他让你是','viewed','2025-12-21 12:30:53','2025-12-21 12:31:13',1,'您的申诉已获批准，账户已解冻。'),(24,22,'11111','viewed','2025-12-21 13:15:07','2025-12-21 13:15:24',1,'您的申诉已获批准，账户已解冻。'),(25,5,'放牛娃i扶额v其热情我不去','pending','2025-12-24 01:20:16',NULL,NULL,NULL),(26,21,'而与阿比让v他八日那儿被别人呀','pending','2025-12-24 01:20:32',NULL,NULL,NULL);
/*!40000 ALTER TABLE `appeals` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `buyers`
--

DROP TABLE IF EXISTS `buyers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `buyers` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `real_name` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `gender` tinyint DEFAULT '0' COMMENT '0:未知, 1:男, 2:女',
  `birthday` date DEFAULT NULL,
  `avatar` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `buyers_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `buyers`
--

LOCK TABLES `buyers` WRITE;
/*!40000 ALTER TABLE `buyers` DISABLE KEYS */;
INSERT INTO `buyers` VALUES (1,5,'时代的人','111111111',1,'2005-04-22',NULL,'2025-11-28 09:13:39','2025-12-21 05:20:00'),(2,6,'买家6','13800138006',0,NULL,NULL,'2025-11-30 07:44:59','2025-11-30 07:44:59'),(3,7,'买家7','13800138007',0,NULL,NULL,'2025-11-30 07:44:59','2025-11-30 07:44:59'),(11,17,'太累了','13800138017',1,'2003-11-02',NULL,'2025-12-11 14:49:46','2025-12-11 14:50:40'),(12,21,'买家21','13800138021',0,NULL,NULL,'2025-12-18 11:31:37','2025-12-18 11:31:37'),(13,23,'买家23','13800138023',0,NULL,NULL,'2025-12-21 05:18:50','2025-12-21 05:18:50'),(14,24,'买家24','13800138024',0,NULL,NULL,'2025-12-21 05:27:12','2025-12-21 05:27:12');
/*!40000 ALTER TABLE `buyers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cart`
--

DROP TABLE IF EXISTS `cart`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cart` (
  `id` int NOT NULL AUTO_INCREMENT,
  `buyer_id` int DEFAULT NULL,
  `product_id` int DEFAULT NULL,
  `quantity` int DEFAULT '1',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `buyer_id` (`buyer_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `cart_ibfk_1` FOREIGN KEY (`buyer_id`) REFERENCES `users` (`id`),
  CONSTRAINT `cart_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=80 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cart`
--

LOCK TABLES `cart` WRITE;
/*!40000 ALTER TABLE `cart` DISABLE KEYS */;
/*!40000 ALTER TABLE `cart` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `categories`
--

DROP TABLE IF EXISTS `categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `categories` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `categories`
--

LOCK TABLES `categories` WRITE;
/*!40000 ALTER TABLE `categories` DISABLE KEYS */;
INSERT INTO `categories` VALUES (1,'电子产品','各种电子商品应有尽有'),(2,'服装','男女服装'),(3,'家居用品','家庭日常用品'),(4,'图书','各类书籍'),(5,'运动户外','运动器材和户外装备'),(7,'婴幼儿用品','包括');
/*!40000 ALTER TABLE `categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `merchants`
--

DROP TABLE IF EXISTS `merchants`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `merchants` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int DEFAULT NULL,
  `shop_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `contact_info` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` tinyint DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `merchants_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `merchants`
--

LOCK TABLES `merchants` WRITE;
/*!40000 ALTER TABLE `merchants` DISABLE KEYS */;
INSERT INTO `merchants` VALUES (1,2,'数码专营店','联系电话:13800138000',1),(2,3,'时尚服装店','联系电话:13800138001',1),(3,4,'家居生活馆','联系电话:13800138002',1),(8,18,'婴幼儿用品专卖店','奶粉、尿不湿、奶瓶、玩具等应有尽有',1),(11,22,'默认店铺','',1);
/*!40000 ALTER TABLE `merchants` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `order_items`
--

DROP TABLE IF EXISTS `order_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_items` (
  `id` int NOT NULL AUTO_INCREMENT,
  `order_id` int DEFAULT NULL,
  `product_id` int DEFAULT NULL,
  `quantity` int DEFAULT NULL,
  `price` decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `order_id` (`order_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `order_items_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`),
  CONSTRAINT `order_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=93 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `order_items`
--

LOCK TABLES `order_items` WRITE;
/*!40000 ALTER TABLE `order_items` DISABLE KEYS */;
INSERT INTO `order_items` VALUES (40,18,1,1,2999.00),(41,18,2,1,5999.00),(42,18,3,1,399.00),(43,19,2,3,5999.00),(44,20,5,3,2499.00),(45,21,2,3,5999.00),(46,22,6,3,99.00),(47,23,9,4,299.00),(48,23,4,3,1299.00),(49,23,11,4,299.00),(50,24,6,1,99.00),(51,25,11,1,299.00),(52,26,9,2,299.00),(53,26,4,3,1299.00),(56,29,6,1,99.00),(57,30,1,1,2800.00),(58,31,11,1,299.00),(59,32,1,1,2800.00),(60,33,3,1,399.00),(61,34,1,1,2800.00),(62,35,2,1,5999.00),(63,36,2,1,5999.00),(64,37,6,6,99.00),(65,38,27,4,241.00),(66,39,5,3,2499.00),(67,40,17,4,45.00),(68,41,5,1,2499.00),(69,42,3,1,399.00),(70,43,1,2,2800.00),(71,44,1,2,2800.00),(72,45,1,2,2800.00),(73,46,1,2,2800.00),(74,47,6,1,99.00),(75,48,3,1,399.00),(76,49,4,1,1299.00),(77,50,3,1,399.00),(78,51,4,1,1299.00),(79,52,3,1,399.00),(80,53,4,1,1299.00),(81,54,3,1,399.00),(82,55,4,1,1299.00),(83,56,3,1,399.00),(84,57,4,1,1299.00),(85,58,3,1,399.00),(86,59,4,1,1299.00),(87,60,3,1,399.00),(88,61,2,1,5999.00),(89,62,23,1,129.00),(90,63,2,1,5999.00),(91,64,6,1,99.00),(92,65,12,3,89.00);
/*!40000 ALTER TABLE `order_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `orders`
--

DROP TABLE IF EXISTS `orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `orders` (
  `id` int NOT NULL AUTO_INCREMENT,
  `buyer_id` int DEFAULT NULL,
  `total_amount` decimal(10,2) NOT NULL,
  `status` enum('pending','paid','shipped','completed','cancelled') COLLATE utf8mb4_unicode_ci DEFAULT 'pending',
  `payment_method` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `shipping_address` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `confirmed_at` timestamp NULL DEFAULT NULL,
  `note` text COLLATE utf8mb4_unicode_ci COMMENT '订单备注',
  PRIMARY KEY (`id`),
  KEY `buyer_id` (`buyer_id`),
  CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`buyer_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=66 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `orders`
--

LOCK TABLES `orders` WRITE;
/*!40000 ALTER TABLE `orders` DISABLE KEYS */;
INSERT INTO `orders` VALUES (18,5,9397.00,'completed','alipay','江西省赣州石城法亲王的气氛','2025-12-02 14:15:44','2025-12-06 15:23:28',NULL),(19,5,17997.00,'paid','alipay','天津天津道里默认地址114514','2025-12-04 13:51:36',NULL,NULL),(20,5,7497.00,'completed','alipay','天津天津道里默认地址114514','2025-12-04 13:56:47','2025-12-09 12:55:10',NULL),(21,NULL,17997.00,'completed','wechat','用户已注销','2025-12-08 09:44:43','2025-12-17 13:12:25',NULL),(22,NULL,297.00,'completed','alipay','用户已注销','2025-12-08 09:49:58','2025-12-17 13:13:19',NULL),(23,5,6289.00,'completed','alipay','北京北京石城而各个器官','2025-12-09 10:58:59','2025-12-17 13:28:59',NULL),(24,5,99.00,'completed','wechat','北京市北京市朝阳区默认地址','2025-12-09 11:08:02','2025-12-21 05:28:38',NULL),(25,5,299.00,'paid','alipay','北京市北京市朝阳区默认地址','2025-12-09 11:12:29',NULL,NULL),(26,5,4495.00,'completed','alipay','北京市北京市朝阳区默认地址','2025-12-09 11:14:12','2025-12-17 13:29:16',NULL),(27,5,59.00,'paid','wechat','北京市北京市朝阳区默认地址','2025-12-09 11:21:42',NULL,NULL),(28,5,2598.00,'cancelled','wechat','北京市北京市朝阳区默认地址','2025-12-09 11:21:42',NULL,NULL),(29,5,99.00,'completed','alipay','北京市北京市朝阳区默认地址','2025-12-09 11:39:15','2025-12-21 05:20:53',NULL),(30,5,2800.00,'paid','alipay','北京市北京市朝阳区默认地址','2025-12-09 11:39:15',NULL,NULL),(31,5,299.00,'paid','alipay','北京市北京市朝阳区默认地址','2025-12-09 11:39:15',NULL,NULL),(32,5,2800.00,'paid','alipay','北京市北京市朝阳区默认地址','2025-12-09 12:21:56',NULL,NULL),(33,5,399.00,'paid','alipay','北京市北京市朝阳区默认地址','2025-12-09 12:21:56',NULL,NULL),(34,5,2800.00,'completed','wechat','北京北京石城而各个器官','2025-12-09 13:26:07','2025-12-20 15:56:46',NULL),(35,5,5999.00,'completed','wechat','北京市北京市朝阳区默认地址','2025-12-09 14:41:29','2025-12-19 04:53:00',NULL),(36,5,5999.00,'shipped','wechat','北京北京石城而各个器官','2025-12-10 12:10:36',NULL,NULL),(37,5,594.00,'completed','wechat','北京北京石城而各个器官','2025-12-11 12:42:53','2025-12-17 13:28:40',NULL),(38,5,964.00,'shipped','alipay','北京市北京市朝阳区默认地址','2025-12-11 12:54:20',NULL,NULL),(39,5,7497.00,'shipped','wechat','北京市北京市朝阳区默认地址','2025-12-11 12:56:34',NULL,NULL),(40,5,180.00,'completed','alipay','北京市北京市朝阳区默认地址','2025-12-11 13:04:34',NULL,'5hbawbney5njam6a'),(41,17,2499.00,'completed','wechat','北京市北京市朝阳区默认地址0','2025-12-11 14:52:29','2025-12-11 14:53:33',NULL),(42,NULL,399.00,'completed','alipay','用户已注销','2025-12-16 08:21:57','2025-12-17 13:11:55',NULL),(43,21,5600.00,'cancelled','wechat','北京市北京市朝阳区默认地址0','2025-12-18 15:01:41',NULL,NULL),(44,21,5600.00,'cancelled','alipay','北京市北京市朝阳区默认地址0','2025-12-18 15:02:32',NULL,NULL),(45,21,5600.00,'cancelled','alipay','北京市北京市朝阳区默认地址0','2025-12-18 15:10:27',NULL,NULL),(46,21,5600.00,'shipped','alipay','北京市北京市朝阳区默认地址0','2025-12-18 15:16:50',NULL,NULL),(47,21,99.00,'paid','alipay','北京市北京市朝阳区默认地址0','2025-12-18 15:16:50',NULL,NULL),(48,21,399.00,'cancelled','alipay','北京市北京市朝阳区默认地址0','2025-12-18 15:17:36',NULL,NULL),(49,21,1299.00,'cancelled','alipay','北京市北京市朝阳区默认地址0','2025-12-18 15:17:36',NULL,NULL),(50,21,399.00,'cancelled','alipay','北京市北京市朝阳区默认地址0','2025-12-18 15:18:18',NULL,NULL),(51,21,1299.00,'cancelled','alipay','北京市北京市朝阳区默认地址0','2025-12-18 15:18:18',NULL,NULL),(52,21,399.00,'cancelled','alipay','北京市北京市朝阳区默认地址0','2025-12-18 15:24:50',NULL,NULL),(53,21,1299.00,'cancelled','alipay','北京市北京市朝阳区默认地址0','2025-12-18 15:24:50',NULL,NULL),(54,21,399.00,'cancelled','alipay','北京市北京市朝阳区默认地址0','2025-12-18 15:25:19',NULL,NULL),(55,21,1299.00,'cancelled','alipay','北京市北京市朝阳区默认地址0','2025-12-18 15:25:19',NULL,NULL),(56,21,399.00,'cancelled','alipay','北京市北京市朝阳区默认地址0','2025-12-18 15:26:57',NULL,NULL),(57,21,1299.00,'cancelled','alipay','北京市北京市朝阳区默认地址0','2025-12-18 15:26:57',NULL,NULL),(58,21,399.00,'cancelled','wechat','北京市北京市朝阳区默认地址0','2025-12-18 15:27:28',NULL,NULL),(59,21,1299.00,'cancelled','wechat','北京市北京市朝阳区默认地址0','2025-12-18 15:27:28',NULL,NULL),(60,21,399.00,'shipped','alipay','北京市北京市朝阳区默认地址0','2025-12-18 15:36:52',NULL,NULL),(61,5,5999.00,'cancelled','alipay','北京北京石城而各个器官','2025-12-20 06:43:28',NULL,NULL),(62,5,129.00,'paid','alipay','北京市北京市朝阳区默认地址','2025-12-20 15:44:19',NULL,NULL),(63,5,5999.00,'shipped','alipay','北京市北京市朝阳区默认地址','2025-12-21 05:20:26',NULL,NULL),(64,5,99.00,'paid','alipay','北京市北京市朝阳区默认地址','2025-12-21 05:28:11',NULL,NULL),(65,5,267.00,'paid','alipay','北京市北京市朝阳区默认地址','2025-12-24 01:16:25',NULL,NULL);
/*!40000 ALTER TABLE `orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `products`
--

DROP TABLE IF EXISTS `products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `products` (
  `id` int NOT NULL AUTO_INCREMENT,
  `merchant_id` int DEFAULT NULL,
  `category_id` int DEFAULT NULL,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `price` decimal(10,2) NOT NULL,
  `stock` int DEFAULT '0',
  `image_url` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` tinyint DEFAULT '1',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `merchant_id` (`merchant_id`),
  KEY `category_id` (`category_id`),
  CONSTRAINT `products_ibfk_1` FOREIGN KEY (`merchant_id`) REFERENCES `merchants` (`id`),
  CONSTRAINT `products_ibfk_2` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=30 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `products`
--

LOCK TABLES `products` WRITE;
/*!40000 ALTER TABLE `products` DISABLE KEYS */;
INSERT INTO `products` VALUES (1,1,1,'智能手机','高性能智能手机，6.1英寸屏幕，128GB存储',2800.00,800,'/images/智能手机.jpg',1,'2025-11-28 07:11:56'),(2,1,1,'笔记本电脑','轻薄便携笔记本，14英寸屏幕，512GB固态硬盘',5999.00,40,'/images/笔记本电脑.jpg',1,'2025-11-28 07:11:56'),(3,1,1,'无线耳机','蓝牙5.0无线耳机，降噪功能，续航20小时',399.00,196,'/images/无线耳机.jpg',1,'2025-11-28 07:11:56'),(4,1,1,'智能手表','健康监测智能手表，心率血压检测，50米防水',1299.00,69,'/images/智能手表.jpg',1,'2025-11-28 07:11:56'),(5,1,1,'平板电脑','10.5英寸高清屏幕，支持手写笔，办公娱乐两不误',2499.00,53,'/images/平板电脑.jpg',1,'2025-11-28 07:11:56'),(6,2,2,'男士T恤','纯棉舒适T恤，多种颜色可选',99.00,286,'/images/男士T恤.jpg',1,'2025-11-28 07:11:56'),(7,2,2,'女士连衣裙','夏季新款连衣裙，雪纺材质，透气舒适',199.00,150,'/images/女士连衣裙.jpg',1,'2025-11-28 07:11:56'),(8,2,2,'牛仔裤','经典款牛仔裤，修身版型，舒适耐穿',159.00,180,'/images/牛仔裤.jpg',1,'2025-11-28 07:11:56'),(9,2,2,'运动鞋','轻便跑步鞋，缓震设计，适合各种运动',299.00,114,'/images/运动鞋.jpg',1,'2025-11-28 07:11:56'),(10,2,2,'羽绒服','冬季保暖羽绒服，含绒量90%，防风防水',599.00,80,'/images/羽绒服.jpg',1,'2025-11-28 07:11:56'),(11,3,3,'床品四件套','纯棉床品四件套，柔软亲肤，多种花色',299.00,94,'/images/床品四件套.jpg',1,'2025-11-28 07:11:56'),(12,3,3,'台灯','护眼LED台灯，可调节亮度和色温',89.00,197,'/images/台灯.jpg',1,'2025-11-28 07:11:56'),(13,3,3,'电饭煲','智能电饭煲，多功能烹饪，24小时预约',399.00,60,'/images/电饭煲.jpg',1,'2025-11-28 07:11:56'),(14,3,3,'咖啡机','全自动咖啡机，一键制作多种咖啡',1299.00,28,'/images/咖啡机.jpg',1,'2025-11-28 07:11:56'),(15,3,3,'吸尘器','无线手持吸尘器，强劲吸力，续航60分钟',499.00,70,'/images/吸尘器.jpg',1,'2025-11-28 07:11:56'),(16,1,4,'编程入门指南','零基础学习编程的经典教材，通俗易懂',59.00,499,'/images/编程入门指南.jpg',1,'2025-11-28 07:11:56'),(17,1,4,'历史的故事','中国历史通俗读物，图文并茂',45.00,296,'/images/历史的故事.jpg',1,'2025-11-28 07:11:56'),(18,1,4,'烹饪大全','家常菜做法大全，详细步骤图文解析',78.00,200,'/images/烹饪大全.jpg',1,'2025-11-28 07:11:56'),(19,2,5,'瑜伽垫','防滑加厚瑜伽垫，环保材质',129.00,150,'/images/瑜伽垫.jpg',1,'2025-11-28 07:11:56'),(20,2,5,'哑铃套装','可调节重量哑铃套装，适合家庭健身',399.00,80,'/images/哑铃套装.jpg',1,'2025-11-28 07:11:56'),(21,3,5,'帐篷','双人户外帐篷，防风防雨，轻松搭建',299.00,60,'/images/帐篷.jpg',1,'2025-11-28 07:11:56'),(22,1,1,'移动电源','20000毫安大容量移动电源，支持快充',159.00,250,'/images/移动电源.jpg',1,'2025-11-28 07:11:56'),(23,2,2,'太阳镜','UV400防护太阳镜，时尚潮流设计',129.00,119,'/images/太阳镜.jpg',1,'2025-11-28 07:11:56'),(24,3,3,'加湿器','静音加湿器，大容量，智能恒湿',199.00,90,'/images/加湿器.jpg',1,'2025-11-28 07:11:56'),(26,1,1,'智能键盘','认识neat那你让他们我',257.00,100,'/images/智能键盘.jpg',1,'2025-12-10 12:58:22'),(27,1,1,'防滑鼠标','超级好用的鼠标',241.00,496,'/images/88f8ae8d-9cdb-4331-978b-c1ae00a2ce44_.jpg',1,'2025-12-11 11:48:29'),(29,1,1,'vision pro','新型头戴式设备，可以提供全新体验',6000.00,300,'/images/46e39ee1-26b7-4323-be6b-1a435b72172d_visionpro.png',1,'2025-12-20 03:05:58');
/*!40000 ALTER TABLE `products` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `reviews`
--

DROP TABLE IF EXISTS `reviews`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `reviews` (
  `id` int NOT NULL AUTO_INCREMENT,
  `product_id` int NOT NULL,
  `buyer_id` int NOT NULL,
  `order_item_id` int NOT NULL,
  `rating` int NOT NULL,
  `comment` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_review` (`product_id`,`buyer_id`,`order_item_id`),
  KEY `buyer_id` (`buyer_id`),
  KEY `order_item_id` (`order_item_id`),
  CONSTRAINT `reviews_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`),
  CONSTRAINT `reviews_ibfk_2` FOREIGN KEY (`buyer_id`) REFERENCES `buyers` (`id`),
  CONSTRAINT `reviews_ibfk_3` FOREIGN KEY (`order_item_id`) REFERENCES `order_items` (`id`),
  CONSTRAINT `reviews_chk_1` CHECK (((`rating` >= 1) and (`rating` <= 5)))
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reviews`
--

LOCK TABLES `reviews` WRITE;
/*!40000 ALTER TABLE `reviews` DISABLE KEYS */;
INSERT INTO `reviews` VALUES (1,1,1,40,5,'与传统服用','2025-12-11 11:13:45'),(2,2,1,41,5,'推出的要让他','2025-12-11 11:20:28'),(3,3,1,42,5,'u以小人之心粗T恤','2025-12-11 11:20:45'),(4,5,1,44,3,'u有下次看来粗人','2025-12-11 11:21:02'),(5,5,11,68,5,'搞那么啊推荐','2025-12-11 14:53:40'),(9,6,1,64,5,'也加热呃呃我就','2025-12-17 13:28:46'),(10,9,1,47,5,'可燃液体特价','2025-12-17 13:29:06'),(11,9,1,52,5,'他们人什么是闷热','2025-12-17 13:29:21'),(12,2,1,62,5,'人体处于虚荣心','2025-12-19 04:53:09'),(13,17,1,67,5,'enrsmtrsmtetmsm','2025-12-20 15:57:04'),(14,6,1,56,5,'二十八太嫩是人体内什么什么','2025-12-21 05:21:02'),(15,1,1,61,5,'我以为你是他也没我们是','2025-12-21 05:21:22'),(16,6,1,50,5,'奥尔特人bats那','2025-12-21 05:28:46');
/*!40000 ALTER TABLE `reviews` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `role` enum('admin','merchant','buyer') COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` tinyint DEFAULT '1',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'admin','admin123','admin@example.com','admin',1,'2025-11-28 07:11:56'),(2,'merchant1','merchant123','merchant1@example.com','merchant',1,'2025-11-28 07:11:56'),(3,'merchant2','merchant123','merchant2@example.com','merchant',1,'2025-11-28 07:11:56'),(4,'merchant3','merchant123','merchant3@example.com','merchant',1,'2025-11-28 07:11:56'),(5,'buyer1','buyer123','buyer1@example.com','buyer',0,'2025-11-28 07:11:56'),(6,'buyer2','buyer123','buyer2@example.com','buyer',1,'2025-11-28 07:11:56'),(7,'buyer3','buyer123','buyer3@example.com','buyer',1,'2025-11-28 07:11:56'),(17,'buyer4','buyer123','buyer123@test.com','buyer',1,'2025-12-11 14:49:46'),(18,'m1','123456','merchant123@test.com','merchant',1,'2025-12-16 08:44:52'),(21,'buyer0','buyer123','buyer1@test.com','buyer',0,'2025-12-18 11:31:37'),(22,'merchant10','merchant123','buyer123@test.com','merchant',1,'2025-12-20 03:07:05'),(23,'buyer888','123456','buyer123@test.com','buyer',1,'2025-12-21 05:18:50'),(24,'buyer66','123456','buyer123@test.com','buyer',1,'2025-12-21 05:27:11');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-12-26 15:23:00
