-- 1 The total sales for books in a specific time period:
SELECT
    COALESCE(SUM(si.Quantity), 0) AS total_books_sold,
    COALESCE(SUM(si.Quantity * si.Price), 0.00) AS total_sales_price
FROM SALES s
JOIN SALES_ITEMS si ON s.SaleID = si.SaleID
WHERE s.Date BETWEEN %s AND %s;

-- 2   Top 5 Customers (For the Last 3 Months):
SELECT
    u.UserID,
    CONCAT(u.FName, ' ', u.LName) AS customer_name,
    u.Email,
    SUM(s.TotalPrice) AS total_purchase_amount
FROM SALES s
JOIN `USER` u ON s.UserID = u.UserID
WHERE s.Date >= DATE_SUB(CURDATE(), INTERVAL 3 MONTH)
GROUP BY u.UserID, u.FName, u.LName, u.Email
ORDER BY total_purchase_amount DESC
LIMIT 5;

--3 Top 3 Selling Books in specific Category
SELECT
    b.ISBN,
    b.TITLE,
    b.Category,
    SUM(si.Quantity) AS total_copies_sold
FROM Books b
JOIN SALES_ITEMS si ON b.ISBN = si.ISBN
WHERE b.Category = %s
GROUP BY b.ISBN, b.TITLE, b.Category
ORDER BY total_copies_sold DESC
LIMIT 3;

--4 Total Number of Times a Specific Book Has Been Ordered

SELECT
    b.ISBN,
    b.TITLE,
    COUNT(o.OrderID) AS times_ordered
FROM Books b
LEFT JOIN ORDERS o ON b.ISBN = o.Books_ISBN
WHERE b.ISBN = %s
GROUP BY b.ISBN, b.TITLE;

--5 Pending (Unconfirmed) Publisher Orders
SELECT
    o.OrderID,
    o.Books_ISBN,
    o.Quantity AS ordered_quantity,
    o.Date AS order_date
FROM ORDERS o
WHERE o.state = '0'
ORDER BY o.Date ASC;