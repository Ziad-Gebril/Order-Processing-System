from flask import Blueprint, jsonify, request, session
import db

reports_bp = Blueprint("reports", __name__, url_prefix="/api/reports")


@reports_bp.before_request
def require_admin():
    if "user_id" not in session:
        return jsonify({"error": "Authentication required"}), 401
    if session.get("role") != "1":
        return jsonify({"error": "Admin access required"}), 403

# (a) Total Sales in Time Period
@reports_bp.route("/sales", methods=["GET"])
def total_sales():
    start_date = request.args.get("start_date")  # e.g. '2026-10-01 00:00:00'
    end_date = request.args.get("end_date")      # e.g. '2026-12-31 23:59:59'

    if not start_date or not end_date:
        return jsonify({"error": "start_date and end_date are required"}), 400

    sql = """
        SELECT
            COALESCE(SUM(si.Quantity), 0) AS total_books_sold,
            COALESCE(SUM(si.Quantity * si.Price), 0.00) AS total_sales_price
        FROM SALES s
        JOIN SALES_ITEMS si ON s.SaleID = si.SaleID
        WHERE s.Date BETWEEN %s AND %s
    """
    row = db.query_one(sql, (start_date, end_date))
    return jsonify(row)


# (b) Top 5 Customers (Last 3 Months)
@reports_bp.route("/top-customers", methods=["GET"])
def top_customers():
    sql = """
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
        LIMIT 5
    """
    rows = db.query_all(sql)
    return jsonify(rows)


# (c) Top 3 Selling Books in Category
@reports_bp.route("/top-books", methods=["GET"])
def top_books():
    category = request.args.get("category")  # e.g. 'Science'

    if not category:
        return jsonify({"error": "category is required"}), 400

    sql = """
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
        LIMIT 3
    """
    rows = db.query_all(sql, (category,))
    return jsonify(rows)


# (d) Replenishment Order Count per Book
@reports_bp.route("/replenishment-count", methods=["GET"])
def replenishment_count():
    isbn = request.args.get("isbn")  # e.g. 1000000001

    if not isbn:
        return jsonify({"error": "isbn is required"}), 400

    sql = """
        SELECT
            b.ISBN,
            b.TITLE,
            COUNT(o.OrderID) AS times_ordered
        FROM Books b
        LEFT JOIN ORDERS o ON b.ISBN = o.Books_ISBN
        WHERE b.ISBN = %s
        GROUP BY b.ISBN, b.TITLE
    """
    row = db.query_one(sql, (isbn,))
    if row is None:
        return jsonify({"error": "Book not found"}), 404
    return jsonify(row)


# (e) Pending Publisher Orders
@reports_bp.route("/pending-orders", methods=["GET"])
def pending_orders():
    sql = """
        SELECT
            o.OrderID,
            o.Books_ISBN,
            o.Quantity AS ordered_quantity,
            o.Date AS order_date
        FROM ORDERS o
        WHERE o.state = '0'
        ORDER BY o.Date ASC
    """
    rows = db.query_all(sql)
    return jsonify(rows)