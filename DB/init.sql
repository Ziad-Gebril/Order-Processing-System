CREATE DATABASE IF NOT EXISTS Order_Processing_system;
USE Order_Processing_system;

SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0;

CREATE TABLE IF NOT EXISTS PUBLISHER
(
  PublisherID INT          NOT NULL,
  Name        VARCHAR(150) NOT NULL,
  Address     VARCHAR(255) NOT NULL,
  Telephone   CHAR(13)     NOT NULL,
  PRIMARY KEY (PublisherID),
  CONSTRAINT CHK_PUBLISHER_Telephone
    CHECK (Telephone REGEXP '^\\+20[0-9]{10}$')
);

CREATE TABLE IF NOT EXISTS AUTHOR
(
  AuthorID INT          NOT NULL,
  Name     VARCHAR(150) NOT NULL,
  PRIMARY KEY (AuthorID)
);

CREATE TABLE IF NOT EXISTS CART (
  CARTID INT NOT NULL AUTO_INCREMENT,
  PRIMARY KEY (CARTID)
) ENGINE=InnoDB AUTO_INCREMENT = 1;

CREATE TABLE IF NOT EXISTS USER
(
  UserID  INT          NOT NULL AUTO_INCREMENT,
  FName   VARCHAR(50)  NOT NULL,
  MName   VARCHAR(50)  NULL,
  LName   VARCHAR(50)  NOT NULL,
  Role    BINARY       NULL COMMENT '1 : Admin',
  Phone   CHAR(13)     NULL,
  Email   VARCHAR(150) NOT NULL,
  Address VARCHAR(255) NOT NULL,
  CARTID  INT          NOT NULL,
  PRIMARY KEY (UserID),
  CONSTRAINT UQ_USER_CARTID
    UNIQUE (CARTID),
  CONSTRAINT FK_CART_TO_USER
    FOREIGN KEY (CARTID)
    REFERENCES CART (CARTID),
  CONSTRAINT CHK_USER_Phone
    CHECK (Phone IS NULL OR Phone REGEXP '^\\+20[0-9]{10}$')
);

CREATE TABLE IF NOT EXISTS Books
(
  ISBN             INT           NOT NULL,
  TITLE            VARCHAR(200)  NOT NULL,
  PublisherID      INT           NOT NULL,
  Publication_Year YEAR          NULL,
  Selling_Price    DECIMAL(10,2) NOT NULL DEFAULT 10.00,
  Category         VARCHAR(50)   NOT NULL,
  StockQuantity    INT           NOT NULL DEFAULT 0,
  Threshold        INT           NOT NULL DEFAULT 0,
  PRIMARY KEY (ISBN),
  CONSTRAINT FK_PUBLISHER_TO_Books
    FOREIGN KEY (PublisherID)
    REFERENCES PUBLISHER (PublisherID)
    ON UPDATE CASCADE,
  CONSTRAINT CHK_Books_Category
    CHECK (Category IN ('Science', 'Art', 'Religion', 'History', 'Geography'))
);

CREATE TABLE IF NOT EXISTS BookAuthors
(
  AuthorID INT NOT NULL,
  ISBN     INT NOT NULL,
  PRIMARY KEY (AuthorID, ISBN),
  CONSTRAINT FK_AUTHOR_TO_BookAuthors
    FOREIGN KEY (AuthorID)
    REFERENCES AUTHOR (AuthorID),
  CONSTRAINT FK_Books_TO_BookAuthors
    FOREIGN KEY (ISBN)
    REFERENCES Books (ISBN)
);

CREATE TABLE IF NOT EXISTS CartItems
(
  CARTID   INT           NOT NULL,
  ISBN     INT           NOT NULL,
  Quantity INT           NOT NULL DEFAULT 0,
  PRIMARY KEY (CARTID, ISBN),
  CONSTRAINT FK_CART_TO_CartItems
    FOREIGN KEY (CARTID)
    REFERENCES CART (CARTID),
  CONSTRAINT FK_Books_TO_CartItems
    FOREIGN KEY (ISBN)
    REFERENCES Books (ISBN)
);

CREATE TABLE IF NOT EXISTS CREDENTIALS
(
  CID            INT          NOT NULL AUTO_INCREMENT,
  UserID         INT          NOT NULL,
  UserName       VARCHAR(100) NOT NULL UNIQUE,
  HashedPassword VARCHAR(255) NOT NULL COMMENT 'HASHED',
  PRIMARY KEY (CID),
  CONSTRAINT FK_USER_TO_CREDENTIALS
    FOREIGN KEY (UserID)
    REFERENCES USER (UserID)
);

CREATE TABLE IF NOT EXISTS `CREDIT CARDS`
(
  HashedCNUM     VARCHAR(255) NOT NULL COMMENT 'HASHED',
  UserID         INT          NOT NULL,
  ExpiryDate     VARCHAR(5)   NOT NULL COMMENT 'formatted as MM/YY',
  CardHolderName VARCHAR(150) NOT NULL,
  Last4Dig       VARCHAR(4)   NOT NULL,
  PRIMARY KEY (HashedCNUM),
  CONSTRAINT `FK_USER_TO_CREDIT CARDS`
    FOREIGN KEY (UserID)
    REFERENCES USER (UserID)
);

CREATE TABLE IF NOT EXISTS ORDERS
(
  OrderID     INT      NOT NULL AUTO_INCREMENT,
  UserID      INT      NOT NULL,
  Books_ISBN  INT      NOT NULL,
  PublisherID INT      NOT NULL,
  Quantity    INT      NOT NULL DEFAULT 10,
  Date        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  state       BINARY   NOT NULL DEFAULT 0 COMMENT '1 : confirmed',
  PRIMARY KEY (OrderID),
  CONSTRAINT FK_Books_TO_ORDERS
    FOREIGN KEY (Books_ISBN)
    REFERENCES Books (ISBN),
  CONSTRAINT FK_PUBLISHER_TO_ORDERS
    FOREIGN KEY (PublisherID)
    REFERENCES PUBLISHER (PublisherID),
  CONSTRAINT FK_USER_TO_ORDERS
    FOREIGN KEY (UserID)
    REFERENCES USER (UserID)
);

CREATE TABLE IF NOT EXISTS SALES
(
  SaleID     INT           NOT NULL AUTO_INCREMENT,
  UserID     INT           NOT NULL,
  TotalPrice DECIMAL(10,2) NOT NULL,
  Date       DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (SaleID),
  CONSTRAINT FK_USER_TO_SALES
    FOREIGN KEY (UserID)
    REFERENCES USER (UserID)
);

CREATE TABLE IF NOT EXISTS SALES_ITEMS
(
  SaleID   INT           NOT NULL,
  ISBN     INT           NOT NULL,
  Quantity INT           NOT NULL,
  Price    DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (SaleID, ISBN),
  CONSTRAINT FK_SALES_TO_SALES_ITEMS
    FOREIGN KEY (SaleID)
    REFERENCES SALES (SaleID),
  CONSTRAINT FK_Books_TO_SALES_ITEMS
    FOREIGN KEY (ISBN)
    REFERENCES Books (ISBN)
);



-- Triggers

DROP TRIGGER IF EXISTS trg_orders_after_update_confirm;
DELIMITER //
CREATE TRIGGER trg_orders_after_update_confirm
AFTER UPDATE ON ORDERS
FOR EACH ROW
BEGIN
  IF OLD.state <> _binary '1' AND NEW.state = _binary '1' THEN
    UPDATE Books
    SET StockQuantity = StockQuantity + NEW.Quantity
    WHERE ISBN = NEW.Books_ISBN;
  END IF;
END //
DELIMITER ;

DROP TRIGGER IF EXISTS trg_sales_items_after_insert;
-- DELIMITER //
-- CREATE TRIGGER trg_sales_items_after_insert
-- AFTER INSERT ON SALES_ITEMS
-- FOR EACH ROW
-- BEGIN
--   DECLARE v_stock INT;
--   DECLARE v_threshold INT;
--   DECLARE v_pub_id INT;
--   DECLARE v_user_id INT;
--   DECLARE v_open_orders INT;

--   UPDATE Books
--   SET StockQuantity = StockQuantity - NEW.Quantity
--   WHERE ISBN = NEW.ISBN;

--   SELECT StockQuantity, Threshold, PublisherID
--   INTO v_stock, v_threshold, v_pub_id
--   FROM Books
--   WHERE ISBN = NEW.ISBN;

--   IF v_stock < v_threshold THEN
--     SELECT UserID INTO v_user_id
--     FROM SALES
--     WHERE SaleID = NEW.SaleID;

--     SELECT COUNT(*) INTO v_open_orders
--     FROM ORDERS
--     WHERE Books_ISBN = NEW.ISBN
--       AND state = _binary '0';

--     IF v_open_orders = 0 THEN
--       INSERT INTO ORDERS (UserID, Books_ISBN, PublisherID, Quantity, state)
--       VALUES (v_user_id, NEW.ISBN, v_pub_id, 10, _binary '0');
--     END IF;
--   END IF;
-- END //
-- DELIMITER ;

DROP TRIGGER IF EXISTS trg_sales_items_before_insert;
DELIMITER //
CREATE TRIGGER trg_sales_items_before_insert
BEFORE INSERT ON SALES_ITEMS
FOR EACH ROW
BEGIN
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
END //
DELIMITER ;

SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS;