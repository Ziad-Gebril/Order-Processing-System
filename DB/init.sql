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

-- removing any old trigger definitions before creating the current
DROP TRIGGER IF EXISTS trg_orders_after_update_confirm;
DROP TRIGGER IF EXISTS trg_orders_confirm_restock;
DROP TRIGGER IF EXISTS trg_books_auto_reorder;
DROP TRIGGER IF EXISTS trg_sales_items_after_insert;
DROP TRIGGER IF EXISTS trg_sales_items_before_insert;
DROP TRIGGER IF EXISTS trg_books_stock_nonnegative;

-- book's stock >= 0
DELIMITER //
CREATE TRIGGER trg_books_stock_nonnegative
BEFORE UPDATE ON Books
FOR EACH ROW
BEGIN
  IF NEW.StockQuantity < 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'StockQuantity cannot be negative';
  END IF;
END //
DELIMITER ;

-- automatically place a fixed-quantity replenishment order when stock
-- drops from above its threshold to at or below the threshold
DELIMITER //
CREATE TRIGGER trg_books_auto_reorder
AFTER UPDATE ON Books
FOR EACH ROW
BEGIN
  DECLARE v_user_id INT DEFAULT NULL;
  DECLARE v_reorder_qty INT DEFAULT 10;

  IF OLD.StockQuantity > OLD.Threshold
     AND NEW.StockQuantity <= NEW.Threshold
     AND NEW.StockQuantity < OLD.StockQuantity THEN
    SET v_user_id = COALESCE(
      @current_user_id,
      (SELECT UserID FROM `USER` WHERE Role = _binary '1' ORDER BY UserID LIMIT 1),
      (SELECT UserID FROM `USER` ORDER BY UserID LIMIT 1)
    );

    IF v_user_id IS NOT NULL THEN
      INSERT INTO ORDERS (UserID, Books_ISBN, PublisherID, Quantity, Date, state)
      VALUES (v_user_id, NEW.ISBN, NEW.PublisherID, v_reorder_qty, NOW(), _binary '0');
    END IF;
  END IF;
END //
DELIMITER ;

-- confirming an order adds its quantity to the book's stock exactly once
DELIMITER //
CREATE TRIGGER trg_orders_confirm_restock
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

SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS;