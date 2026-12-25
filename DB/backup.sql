-- MySQL dump 10.13  Distrib 8.0.46, for Linux (x86_64)
--
-- Host: localhost    Database: Order_Processing_system
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `Order_Processing_system`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `Order_Processing_system` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `Order_Processing_system`;

--
-- Table structure for table `AUTHOR`
--

DROP TABLE IF EXISTS `AUTHOR`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `AUTHOR` (
  `AuthorID` int NOT NULL,
  `Name` varchar(150) NOT NULL,
  PRIMARY KEY (`AuthorID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `AUTHOR`
--

LOCK TABLES `AUTHOR` WRITE;
/*!40000 ALTER TABLE `AUTHOR` DISABLE KEYS */;
INSERT INTO `AUTHOR` VALUES (1,'Ahmed Khaled'),(2,'Mona Hassan'),(3,'George Orwell'),(4,'Stephen Hawking'),(5,'Naguib Mahfouz'),(6,'Yuval Noah Harari');
/*!40000 ALTER TABLE `AUTHOR` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `BookAuthors`
--

DROP TABLE IF EXISTS `BookAuthors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `BookAuthors` (
  `AuthorID` int NOT NULL,
  `ISBN` int NOT NULL,
  PRIMARY KEY (`AuthorID`,`ISBN`),
  KEY `FK_Books_TO_BookAuthors` (`ISBN`),
  CONSTRAINT `FK_AUTHOR_TO_BookAuthors` FOREIGN KEY (`AuthorID`) REFERENCES `AUTHOR` (`AuthorID`),
  CONSTRAINT `FK_Books_TO_BookAuthors` FOREIGN KEY (`ISBN`) REFERENCES `Books` (`ISBN`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `BookAuthors`
--

LOCK TABLES `BookAuthors` WRITE;
/*!40000 ALTER TABLE `BookAuthors` DISABLE KEYS */;
INSERT INTO `BookAuthors` VALUES (1,1000000001),(2,1000000002),(3,1000000003),(4,1000000004),(5,1000000005),(6,1000000006),(1,1000000007),(2,1000000008);
/*!40000 ALTER TABLE `BookAuthors` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Books`
--

DROP TABLE IF EXISTS `Books`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Books` (
  `ISBN` int NOT NULL,
  `TITLE` varchar(200) NOT NULL,
  `PublisherID` int NOT NULL,
  `Publication_Year` year DEFAULT NULL,
  `Selling_Price` decimal(10,2) NOT NULL DEFAULT '10.00',
  `Category` varchar(50) NOT NULL,
  `StockQuantity` int NOT NULL DEFAULT '0',
  `Threshold` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`ISBN`),
  KEY `FK_PUBLISHER_TO_Books` (`PublisherID`),
  CONSTRAINT `FK_PUBLISHER_TO_Books` FOREIGN KEY (`PublisherID`) REFERENCES `PUBLISHER` (`PublisherID`) ON UPDATE CASCADE,
  CONSTRAINT `CHK_Books_Category` CHECK ((`Category` in (_latin1'Science',_latin1'Art',_latin1'Religion',_latin1'History',_latin1'Geography')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Books`
--

LOCK TABLES `Books` WRITE;
/*!40000 ALTER TABLE `Books` DISABLE KEYS */;
INSERT INTO `Books` VALUES (1000000001,'Introduction to Physics',1,2022,250.00,'Science',17,5),(1000000002,'The Art of Drawing',2,2021,180.00,'Art',15,4),(1000000003,'1984',3,1949,220.00,'History',20,8),(1000000004,'A Brief History of Time',1,1988,300.00,'Science',9,3),(1000000005,'Palace of Desire',2,1957,150.00,'Art',1,2),(1000000006,'Sapiens',3,2011,350.00,'History',25,5),(1000000007,'World Geography',1,2020,200.00,'Geography',15,4),(1000000008,'Understanding Religion',2,2019,175.00,'Religion',-4,3);
/*!40000 ALTER TABLE `Books` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `CART`
--

DROP TABLE IF EXISTS `CART`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `CART` (
  `CARTID` int NOT NULL AUTO_INCREMENT,
  PRIMARY KEY (`CARTID`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `CART`
--

LOCK TABLES `CART` WRITE;
/*!40000 ALTER TABLE `CART` DISABLE KEYS */;
INSERT INTO `CART` VALUES (1),(2),(3),(4),(5),(6),(7);
/*!40000 ALTER TABLE `CART` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `CREDENTIALS`
--

DROP TABLE IF EXISTS `CREDENTIALS`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `CREDENTIALS` (
  `CID` int NOT NULL AUTO_INCREMENT,
  `UserID` int NOT NULL,
  `UserName` varchar(100) NOT NULL,
  `HashedPassword` varchar(255) NOT NULL COMMENT 'HASHED',
  PRIMARY KEY (`CID`),
  UNIQUE KEY `UserName` (`UserName`),
  UNIQUE KEY `UserName_2` (`UserName`),
  KEY `FK_USER_TO_CREDENTIALS` (`UserID`),
  CONSTRAINT `FK_USER_TO_CREDENTIALS` FOREIGN KEY (`UserID`) REFERENCES `USER` (`UserID`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `CREDENTIALS`
--

LOCK TABLES `CREDENTIALS` WRITE;
/*!40000 ALTER TABLE `CREDENTIALS` DISABLE KEYS */;
INSERT INTO `CREDENTIALS` VALUES (1,1,'admin','scrypt:32768:8:1$uA0cu10BulaHyhZD$87ef97f8800734cb2aa9a64da554920350c62e74108ced10de71183ff1dc8df8796959a0cd62de769f548ccbb0986aab5d6e3b870c71fb9287fbbee6cc21838d'),(2,2,'omar','dummy_hash_omar'),(3,3,'sara','dummy_hash_sara'),(4,4,'youssef','dummy_hash_youssef'),(6,7,'abdelaziz','scrypt:32768:8:1$mAY1Uys2q8r49JIm$9b74e40d0465790f3088f78d324d421dc6446588cccee8d946c68d9e3fe755107fd6a9b07c6ec2520b15dcccfd0dc9a846580c7facb8f2f2ed70d9f0dbc87f10'),(7,8,'abdelaziz2','scrypt:32768:8:1$432HaiGKJTeGOdR1$fee5d16fbab5f6919e1d3e66e43b588335a5825fc6f7d2ef995d630e3585fdd61dbf31ebe5392c6c74bf8d9ec2c53f9d91730d926104eb358fb5ffff225ae10e');
/*!40000 ALTER TABLE `CREDENTIALS` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `CREDIT CARDS`
--

DROP TABLE IF EXISTS `CREDIT CARDS`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `CREDIT CARDS` (
  `HashedCNUM` varchar(255) NOT NULL COMMENT 'HASHED',
  `UserID` int NOT NULL,
  `ExpiryDate` varchar(5) NOT NULL COMMENT 'formatted as MM/YY',
  `CardHolderName` varchar(150) NOT NULL,
  `Last4Dig` varchar(4) NOT NULL,
  PRIMARY KEY (`HashedCNUM`),
  KEY `FK_USER_TO_CREDIT CARDS` (`UserID`),
  CONSTRAINT `FK_USER_TO_CREDIT CARDS` FOREIGN KEY (`UserID`) REFERENCES `USER` (`UserID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `CREDIT CARDS`
--

LOCK TABLES `CREDIT CARDS` WRITE;
/*!40000 ALTER TABLE `CREDIT CARDS` DISABLE KEYS */;
INSERT INTO `CREDIT CARDS` VALUES ('2f725bbd1f405a1ed0336abaf85ddfeb6902a9984a76fd877c3b5cc3b5085a82',7,'12/30','abdelaziz','4444'),('3a134ef77d4e2e4cdad2d2945ff1f76c1a23296c93c851f6244220a8cedea130',8,'02/40','abdelaziz2','0005'),('477bba133c182267fe5f086924abdc5db71f77bfc27f01f2843f2cdc69d89f05',7,'10/34','abdelaziz','4242');
/*!40000 ALTER TABLE `CREDIT CARDS` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `CartItems`
--

DROP TABLE IF EXISTS `CartItems`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `CartItems` (
  `CARTID` int NOT NULL,
  `ISBN` int NOT NULL,
  `Quantity` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`CARTID`,`ISBN`),
  KEY `FK_Books_TO_CartItems` (`ISBN`),
  CONSTRAINT `FK_Books_TO_CartItems` FOREIGN KEY (`ISBN`) REFERENCES `Books` (`ISBN`),
  CONSTRAINT `FK_CART_TO_CartItems` FOREIGN KEY (`CARTID`) REFERENCES `CART` (`CARTID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `CartItems`
--

LOCK TABLES `CartItems` WRITE;
/*!40000 ALTER TABLE `CartItems` DISABLE KEYS */;
INSERT INTO `CartItems` VALUES (2,1000000003,2),(2,1000000005,1),(3,1000000001,1),(4,1000000006,1);
/*!40000 ALTER TABLE `CartItems` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ORDERS`
--

DROP TABLE IF EXISTS `ORDERS`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ORDERS` (
  `OrderID` int NOT NULL AUTO_INCREMENT,
  `UserID` int NOT NULL,
  `Books_ISBN` int NOT NULL,
  `PublisherID` int NOT NULL,
  `Quantity` int NOT NULL DEFAULT '10',
  `Date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `state` binary(1) NOT NULL DEFAULT '0' COMMENT '1 : confirmed',
  PRIMARY KEY (`OrderID`),
  KEY `FK_Books_TO_ORDERS` (`Books_ISBN`),
  KEY `FK_PUBLISHER_TO_ORDERS` (`PublisherID`),
  KEY `FK_USER_TO_ORDERS` (`UserID`),
  CONSTRAINT `FK_Books_TO_ORDERS` FOREIGN KEY (`Books_ISBN`) REFERENCES `Books` (`ISBN`),
  CONSTRAINT `FK_PUBLISHER_TO_ORDERS` FOREIGN KEY (`PublisherID`) REFERENCES `PUBLISHER` (`PublisherID`),
  CONSTRAINT `FK_USER_TO_ORDERS` FOREIGN KEY (`UserID`) REFERENCES `USER` (`UserID`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ORDERS`
--

LOCK TABLES `ORDERS` WRITE;
/*!40000 ALTER TABLE `ORDERS` DISABLE KEYS */;
INSERT INTO `ORDERS` VALUES (1,1,1000000001,1,10,'2026-11-10 09:00:00',_binary '0'),(2,1,1000000004,1,15,'2026-11-15 11:00:00',_binary '1'),(3,1,1000000005,2,10,'2026-12-01 14:00:00',_binary '0'),(4,7,1000000008,2,10,'2026-12-25 23:08:51',_binary '0');
/*!40000 ALTER TABLE `ORDERS` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_orders_after_update_confirm` AFTER UPDATE ON `ORDERS` FOR EACH ROW BEGIN
  IF OLD.state <> _binary '1' AND NEW.state = _binary '1' THEN
    UPDATE Books
    SET StockQuantity = StockQuantity + NEW.Quantity
    WHERE ISBN = NEW.Books_ISBN;
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `PUBLISHER`
--

DROP TABLE IF EXISTS `PUBLISHER`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `PUBLISHER` (
  `PublisherID` int NOT NULL,
  `Name` varchar(150) NOT NULL,
  `Address` varchar(255) NOT NULL,
  `Telephone` char(13) NOT NULL,
  PRIMARY KEY (`PublisherID`),
  CONSTRAINT `CHK_PUBLISHER_Telephone` CHECK (regexp_like(`Telephone`,_latin1'^\\+20[0-9]{10}$'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `PUBLISHER`
--

LOCK TABLES `PUBLISHER` WRITE;
/*!40000 ALTER TABLE `PUBLISHER` DISABLE KEYS */;
INSERT INTO `PUBLISHER` VALUES (1,'Cairo Publishing House','Cairo, Egypt','+201001234567'),(2,'Alexandria Books','Alexandria, Egypt','+201102345678'),(3,'Knowledge Press','Giza, Egypt','+201203456789');
/*!40000 ALTER TABLE `PUBLISHER` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `SALES`
--

DROP TABLE IF EXISTS `SALES`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `SALES` (
  `SaleID` int NOT NULL AUTO_INCREMENT,
  `UserID` int NOT NULL,
  `TotalPrice` decimal(10,2) NOT NULL,
  `Date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`SaleID`),
  KEY `FK_USER_TO_SALES` (`UserID`),
  CONSTRAINT `FK_USER_TO_SALES` FOREIGN KEY (`UserID`) REFERENCES `USER` (`UserID`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `SALES`
--

LOCK TABLES `SALES` WRITE;
/*!40000 ALTER TABLE `SALES` DISABLE KEYS */;
INSERT INTO `SALES` VALUES (1,2,470.00,'2026-10-15 12:30:00'),(2,3,350.00,'2026-11-02 15:45:00'),(3,2,300.00,'2026-11-20 10:15:00'),(4,4,400.00,'2026-12-01 18:00:00'),(5,7,765.00,'2026-12-18 23:13:09'),(6,7,1145.00,'2026-12-18 23:30:42'),(7,7,970.00,'2026-12-18 23:30:53'),(8,7,1325.00,'2026-12-25 23:08:51'),(9,7,660.00,'2026-12-25 23:11:55'),(10,8,550.00,'2026-12-25 23:13:37');
/*!40000 ALTER TABLE `SALES` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `SALES_ITEMS`
--

DROP TABLE IF EXISTS `SALES_ITEMS`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `SALES_ITEMS` (
  `SaleID` int NOT NULL,
  `ISBN` int NOT NULL,
  `Quantity` int NOT NULL,
  `Price` decimal(10,2) NOT NULL,
  PRIMARY KEY (`SaleID`,`ISBN`),
  KEY `FK_Books_TO_SALES_ITEMS` (`ISBN`),
  CONSTRAINT `FK_Books_TO_SALES_ITEMS` FOREIGN KEY (`ISBN`) REFERENCES `Books` (`ISBN`),
  CONSTRAINT `FK_SALES_TO_SALES_ITEMS` FOREIGN KEY (`SaleID`) REFERENCES `SALES` (`SaleID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `SALES_ITEMS`
--

LOCK TABLES `SALES_ITEMS` WRITE;
/*!40000 ALTER TABLE `SALES_ITEMS` DISABLE KEYS */;
INSERT INTO `SALES_ITEMS` VALUES (1,1000000001,1,250.00),(1,1000000002,1,180.00),(2,1000000006,1,350.00),(3,1000000004,1,300.00),(4,1000000007,2,200.00),(5,1000000003,2,220.00),(5,1000000005,1,150.00),(5,1000000008,1,175.00),(6,1000000003,1,220.00),(6,1000000007,2,200.00),(6,1000000008,3,175.00),(7,1000000001,1,250.00),(7,1000000003,1,220.00),(7,1000000004,1,300.00),(7,1000000007,1,200.00),(8,1000000005,3,150.00),(8,1000000008,5,175.00),(9,1000000003,3,220.00),(10,1000000001,1,250.00),(10,1000000004,1,300.00);
/*!40000 ALTER TABLE `SALES_ITEMS` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_sales_items_before_insert` BEFORE INSERT ON `SALES_ITEMS` FOR EACH ROW BEGIN
  DECLARE v_stock INT;

  IF NEW.Quantity <= 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Quantity must be greater than zero';
  END IF;

  SELECT StockQuantity
    INTO v_stock
    FROM Books
   WHERE ISBN = NEW.ISBN;

  IF v_stock IS NULL THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Book ISBN does not exist';
  ELSEIF v_stock < NEW.Quantity THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Insufficient stock for sale';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_sales_items_after_insert` AFTER INSERT ON `SALES_ITEMS` FOR EACH ROW BEGIN
  DECLARE v_stock INT;
  DECLARE v_threshold INT;
  DECLARE v_pub_id INT;
  DECLARE v_user_id INT;
  DECLARE v_open_orders INT;

  UPDATE Books
  SET StockQuantity = StockQuantity - NEW.Quantity
  WHERE ISBN = NEW.ISBN;

  SELECT StockQuantity, Threshold, PublisherID
  INTO v_stock, v_threshold, v_pub_id
  FROM Books
  WHERE ISBN = NEW.ISBN;

  IF v_stock < v_threshold THEN
    SELECT UserID INTO v_user_id
    FROM SALES
    WHERE SaleID = NEW.SaleID;

    SELECT COUNT(*) INTO v_open_orders
    FROM ORDERS
    WHERE Books_ISBN = NEW.ISBN
      AND state = _binary '0';

    IF v_open_orders = 0 THEN
      INSERT INTO ORDERS (UserID, Books_ISBN, PublisherID, Quantity, state)
      VALUES (v_user_id, NEW.ISBN, v_pub_id, 10, _binary '0');
    END IF;
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `USER`
--

DROP TABLE IF EXISTS `USER`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `USER` (
  `UserID` int NOT NULL AUTO_INCREMENT,
  `FName` varchar(50) NOT NULL,
  `MName` varchar(50) DEFAULT NULL,
  `LName` varchar(50) NOT NULL,
  `Role` binary(1) DEFAULT NULL COMMENT '1 : Admin',
  `Phone` char(13) DEFAULT NULL,
  `Email` varchar(150) NOT NULL,
  `Address` varchar(255) NOT NULL,
  `CARTID` int NOT NULL,
  PRIMARY KEY (`UserID`),
  UNIQUE KEY `UQ_USER_CARTID` (`CARTID`),
  CONSTRAINT `FK_CART_TO_USER` FOREIGN KEY (`CARTID`) REFERENCES `CART` (`CARTID`),
  CONSTRAINT `CHK_USER_Phone` CHECK (((`Phone` is null) or regexp_like(`Phone`,_latin1'^\\+20[0-9]{10}$')))
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `USER`
--

LOCK TABLES `USER` WRITE;
/*!40000 ALTER TABLE `USER` DISABLE KEYS */;
INSERT INTO `USER` VALUES (1,'Ziad','Mohamed','Gabriel',_binary '1','+201111111111','admin@test.com','Alexandria',1),(2,'Omar','Ahmed','Ali',_binary '0','+201222222222','omar@test.com','Cairo',2),(3,'Sara','Mohamed','Hassan',_binary '0','+201333333333','sara@test.com','Giza',3),(4,'Youssef',NULL,'Ibrahim',_binary '0','+201444444444','youssef@test.com','Alexandria',4),(6,'Faris','Mohamed','Zanky',_binary '1','+201111112561','user2@test.com','Alexandria',5),(7,'Abdelaziz','test2','Galal',_binary '0','+201148266467','abdelaziz.islam.galal@gmail.com','.',6),(8,'test2','test2','test2',_binary '0','+200000000000','test@test.com','/',7);
/*!40000 ALTER TABLE `USER` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-25 23:14:28
