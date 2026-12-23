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
(6, 'Yuval Noah Harari'),
(7, 'Carl Sagan'),
(8, 'Richard Feynman');


-- =========================================
-- 3. CARTS (1 Admin + 7 Customers)
-- =========================================

INSERT INTO CART (CARTID)
VALUES
(1), (2), (3), (4), (5), (6), (7), (8);


-- =========================================
-- 4. USERS (1 Admin + 7 Customers)
-- =========================================

INSERT INTO USER
(UserID, FName, MName, LName, Role, Phone, Email, Address, CARTID)
VALUES
(1, 'Ziad', 'Mohamed', 'Gabriel', '1', '+201111111111', 'admin@test.com', 'Alexandria', 1),
(2, 'Omar', 'Ahmed', 'Ali', '0', '+201222222222', 'omar@test.com', 'Cairo', 2),
(3, 'Sara', 'Mohamed', 'Hassan', '0', '+201333333333', 'sara@test.com', 'Giza', 3),
(4, 'Youssef', NULL, 'Ibrahim', '0', '+201444444444', 'youssef@test.com', 'Alexandria', 4),
(5, 'Mariam', 'Tarek', 'Nabil', '0', '+201555555555', 'mariam@test.com', 'Cairo', 5),
(6, 'Khaled', 'Samir', 'Fathy', '0', '+201666666666', 'khaled@test.com', 'Tanta', 6),
(7, 'Nour', 'Hany', 'Saeed', '0', '+201777777777', 'nour@test.com', 'Alexandria', 7),
(8, 'Karim', NULL, 'Adel', '0', '+201888888888', 'karim@test.com', 'Mansoura', 8);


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
(1000000008, 'Understanding Religion', 2, 2019, 175.00, 'Religion', 10, 3),
(1000000009, 'Cosmos', 1, 1980, 280.00, 'Science', 14, 4),
(1000000010, 'QED: Strange Theory of Light', 3, 1985, 210.00, 'Science', 16, 4);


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
(2, 1000000008),
(7, 1000000009),
(8, 1000000010);


-- =========================================
-- 7. CREDENTIALS
-- =========================================

INSERT INTO CREDENTIALS
(CID, UserID, UserName, HashedPassword)
VALUES
(1, 1, 'admin', 'dummy_hash_admin'),
(2, 2, 'omar', 'dummy_hash_omar'),
(3, 3, 'sara', 'dummy_hash_sara'),
(4, 4, 'youssef', 'dummy_hash_youssef'),
(5, 5, 'mariam', 'dummy_hash_mariam'),
(6, 6, 'khaled', 'dummy_hash_khaled'),
(7, 7, 'nour', 'dummy_hash_nour'),
(8, 8, 'karim', 'dummy_hash_karim');


-- =========================================
-- 8. CUSTOMER SALES
-- (Includes both recent sales within last 3 months
--  and older sales to verify Report II.6.b filtering)
-- =========================================

INSERT INTO SALES (SaleID, UserID, TotalPrice, Date)
VALUES
-- Recent Sales (Within last 3 months of Dec 2026)
(1, 2, 430.00,  '2026-10-15 12:30:00'), -- Fixed from 470.00 -> 430.00
(2, 3, 350.00,  '2026-11-02 15:45:00'),
(3, 2, 300.00,  '2026-11-20 10:15:00'),
(4, 4, 400.00,  '2026-12-01 18:00:00'),
(5, 5, 1120.00, '2026-11-25 14:20:00'),
(6, 6, 840.00,  '2026-12-05 11:00:00'),
(7, 7, 1000.00, '2026-12-10 16:30:00'),
(8, 8, 210.00,  '2026-12-12 09:45:00'),

-- Old Sales (Outside last 3 months — should NOT count in Top 5 Customers)
(9,  8, 1500.00, '2026-06-15 13:00:00'),
(10, 3, 600.00,  '2026-08-20 17:10:00');


-- =========================================
-- 9. SALES ITEMS
-- (Covers 4 Science books with distinct quantities
--  to verify Report II.6.c Top 3 & ordering)
-- =========================================

INSERT INTO SALES_ITEMS (SaleID, ISBN, Quantity, Price)
VALUES
-- Sale 1 (Omar): 250 + 180 = 430.00
(1, 1000000001, 1, 250.00), -- Science: Intro to Physics
(1, 1000000002, 1, 180.00), -- Art

-- Sale 2 (Sara): 350.00
(2, 1000000006, 1, 350.00), -- History

-- Sale 3 (Omar): 300.00
(3, 1000000004, 1, 300.00), -- Science: A Brief History of Time

-- Sale 4 (Youssef): 400.00
(4, 1000000007, 2, 200.00), -- Geography

-- Sale 5 (Mariam): 4 * 280 = 1120.00
(5, 1000000009, 4, 280.00), -- Science: Cosmos

-- Sale 6 (Khaled): 3 * 280 = 840.00
(6, 1000000010, 4, 210.00), -- Science: QED (840.00)

-- Sale 7 (Nour): 4 * 250 = 1000.00
(7, 1000000001, 4, 250.00), -- Science: Intro to Physics (total now 5)

-- Sale 8 (Karim): 210.00
(8, 1000000010, 1, 210.00), -- Science: QED (total now 5)

-- Sale 9 (Karim - OLD): 5 * 300 = 1500.00
(9, 1000000004, 5, 300.00), -- Science: A Brief History of Time (total now 6)

-- Sale 10 (Sara - OLD): 4 * 150 = 600.00
(10, 1000000005, 4, 150.00); -- Art
(1, 1000000001, 1),
(1, 1000000002, 1),

(2, 1000000006, 1),

(3, 1000000004, 1),

(4, 1000000007, 2,);


-- =========================================
-- 10. CART ITEMS
-- =========================================

INSERT INTO CartItems (CARTID, ISBN, Quantity, Price)
VALUES
(2, 1000000003, 2, 220.00),
(2, 1000000005, 1, 150.00),
(3, 1000000001, 1, 250.00),
(4, 1000000006, 1, 350.00);
(2, 1000000003, 2),
(2, 1000000005, 1),

(3, 1000000001, 1),

(4, 1000000006, 1);


-- =========================================
-- 11. PUBLISHER REPLENISHMENT ORDERS
-- (state: '0' = Pending, '1' = Confirmed)
-- (Repeated orders for 1000000001 & 1000000005
--  to test Report II.6.d & II.6.e)
-- =========================================

INSERT INTO ORDERS
(OrderID, UserID, Books_ISBN, PublisherID, Quantity, Date, state)
VALUES
(1, 1, 1000000001, 1, 10, '2026-10-05 09:00:00', '1'),
(2, 1, 1000000004, 1, 15, '2026-11-15 11:00:00', '1'),
(3, 1, 1000000005, 2, 10, '2026-11-20 14:00:00', '1'),
(4, 1, 1000000001, 1, 10, '2026-11-28 10:30:00', '1'),
(5, 1, 1000000001, 1, 10, '2026-12-10 09:15:00', '0'), -- Pending
(6, 1, 1000000005, 2, 10, '2026-12-12 16:00:00', '0'), -- Pending
(7, 1, 1000000009, 1, 12, '2026-12-14 13:45:00', '0'); -- Pending