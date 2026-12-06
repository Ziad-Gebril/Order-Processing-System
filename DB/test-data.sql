USE Order_Processing_system;

-- =========================================
-- 1. PUBLISHERS
-- =========================================

INSERT INTO PUBLISHER (PublisherID, Name, Address, Telephone)
VALUES
(1, 'Cairo Publishing House', 'Cairo, Egypt', '+201001234567'),
(2, 'Alexandria Books', 'Alexandria, Egypt', '+201102345678'),
(3, 'Knowledge Press', 'Giza, Egypt', '+201203456789');


-- =========================================
-- 2. AUTHORS
-- =========================================

INSERT INTO AUTHOR (AuthorID, Name)
VALUES
(1, 'Ahmed Khaled'),
(2, 'Mona Hassan'),
(3, 'George Orwell'),
(4, 'Stephen Hawking'),
(5, 'Naguib Mahfouz'),
(6, 'Yuval Noah Harari');


-- =========================================
-- 3. CARTS
-- =========================================

INSERT INTO CART (CARTID)
VALUES
(1), (2), (3), (4);


-- =========================================
-- 4. USERS
-- =========================================

INSERT INTO USER
(UserID, FName, MName, LName, Role, Phone, Email, Address, CARTID)
VALUES
(1, 'Ziad', 'Mohamed', 'Gabriel', '1',
 '+201111111111', 'admin@test.com', 'Alexandria', 1),

(2, 'Omar', 'Ahmed', 'Ali', '0',
 '+201222222222', 'omar@test.com', 'Cairo', 2),

(3, 'Sara', 'Mohamed', 'Hassan', '0',
 '+201333333333', 'sara@test.com', 'Giza', 3),

(4, 'Youssef', NULL, 'Ibrahim', '0',
 '+201444444444', 'youssef@test.com', 'Alexandria', 4);


-- =========================================
-- 5. BOOKS
-- =========================================

INSERT INTO Books
(ISBN, TITLE, PublisherID, Publication_Year,
 Selling_Price, Category, StockQuantity, Threshold)
VALUES
(1000000001, 'Introduction to Physics', 1, 2022, 250.00, 'Science', 20, 5),
(1000000002, 'The Art of Drawing', 2, 2021, 180.00, 'Art', 15, 4),
(1000000003, '1984', 3, 1949, 220.00, 'History', 30, 8),
(1000000004, 'A Brief History of Time', 1, 1988, 300.00, 'Science', 12, 3),
(1000000005, 'Palace of Desire', 2, 1957, 150.00, 'Art', 8, 2),
(1000000006, 'Sapiens', 3, 2011, 350.00, 'History', 25, 5),
(1000000007, 'World Geography', 1, 2020, 200.00, 'Geography', 18, 4),
(1000000008, 'Understanding Religion', 2, 2019, 175.00, 'Religion', 10, 3);


-- =========================================
-- 6. BOOK AUTHORS
-- =========================================

INSERT INTO BookAuthors (AuthorID, ISBN)
VALUES
(1, 1000000001),
(2, 1000000002),
(3, 1000000003),
(4, 1000000004),
(5, 1000000005),
(6, 1000000006),
(1, 1000000007),
(2, 1000000008);


-- =========================================
-- 7. CREDENTIALS
-- =========================================

INSERT INTO CREDENTIALS
(CID, UserID, UserName, HashedPassword)
VALUES
(1, 1, 'admin', 'dummy_hash_admin'),
(2, 2, 'omar', 'dummy_hash_omar'),
(3, 3, 'sara', 'dummy_hash_sara'),
(4, 4, 'youssef', 'dummy_hash_youssef');


-- =========================================
-- 8. CUSTOMER SALES
-- =========================================

INSERT INTO SALES (SaleID, UserID, TotalPrice, Date)
VALUES
(1, 2, 470.00, '2026-10-15 12:30:00'),
(2, 3, 350.00, '2026-11-02 15:45:00'),
(3, 2, 300.00, '2026-11-20 10:15:00'),
(4, 4, 400.00, '2026-12-01 18:00:00');


-- =========================================
-- 9. SALES ITEMS
-- =========================================

INSERT INTO SALES_ITEMS (SaleID, ISBN, Quantity, Price)
VALUES
(1, 1000000001, 1, 250.00),
(1, 1000000002, 1, 180.00),

(2, 1000000006, 1, 350.00),

(3, 1000000004, 1, 300.00),

(4, 1000000007, 2, 200.00);


-- =========================================
-- 10. CART ITEMS
-- =========================================

INSERT INTO CartItems (CARTID, ISBN, Quantity, Price)
VALUES
(2, 1000000003, 2, 220.00),
(2, 1000000005, 1, 150.00),

(3, 1000000001, 1, 250.00),

(4, 1000000006, 1, 350.00);


-- =========================================
-- 11. PUBLISHER REPLENISHMENT ORDERS
-- =========================================

INSERT INTO ORDERS
(OrderID, UserID, Books_ISBN, PublisherID, Quantity, Date, state)
VALUES
(1, 1, 1000000001, 1, 10, '2026-11-10 09:00:00', '0'),

(2, 1, 1000000004, 1, 15, '2026-11-15 11:00:00', '1'),

(3, 1, 1000000005, 2, 10, '2026-12-01 14:00:00', '0');