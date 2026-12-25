from flask import Blueprint, jsonify, request, session
import db

books_bp = Blueprint("books", __name__, url_prefix="/api/books")


@books_bp.route("/add", methods=["POST"])
def add_book():


    role = session.get("role")

    if role not in ("1", b"1", 1):
        return jsonify({"error": "Admin access required"}), 403

    data = request.get_json()

    if not data:
        return jsonify({"error": "Book data is required"}), 400

    isbn = data.get("ISBN")

    title = data.get("TITLE")

    if not isinstance(title, str):
        return jsonify({"error": "Title must be text"}), 400

    title = title.strip()


    publisher_id = data.get("PublisherID")
    publication_year = data.get("Publication_Year")
    selling_price = data.get("Selling_Price", 10.00)
    category = data.get("Category")
    stock = data.get("StockQuantity", 0)
    threshold = data.get("Threshold", 0)

    if isbn is None or not title or publisher_id is None or not category:
        return jsonify({"error": "ISBN, title, publisher_id and category are required"}), 400

    try:
        isbn = int(isbn)
        publisher_id = int(publisher_id)
        selling_price = float(selling_price)
        stock = int(stock)
        threshold = int(threshold)
    except (ValueError, TypeError):
        return jsonify({"error": "Invalid numeric values"}), 400

    if publication_year is not None:
        try:
            publication_year = int(publication_year)
        except (ValueError, TypeError):
            return jsonify({"error": "Invalid publication year"}), 400

        if publication_year < 1901 or publication_year > 2155:
            return jsonify({"error": "Invalid publication year"}), 400

    if isbn <= 0 or publisher_id <= 0:
        return jsonify({"error": "ISBN and PublisherID must be positive"}), 400

    if selling_price <= 0 or stock < 0 or threshold < 0:
        return jsonify({"error": "Invalid price, stock or threshold"}), 400

    allowed_categories = ["Science", "Art", "Religion", "History", "Geography"]

    if category not in allowed_categories:
        return jsonify({"error": "Invalid category"}), 400

    publisher = db.query_one(
        "SELECT PublisherID FROM PUBLISHER WHERE PublisherID = %s",(publisher_id,))

    if publisher is None:
        return jsonify({"error": "Publisher not found"}), 404
    
    existing_book = db.query_one(
        "SELECT ISBN FROM Books WHERE ISBN = %s", (isbn,))

    if existing_book:
        return jsonify({"error": "Book already exists"}), 409

    sql = """
        INSERT INTO Books
        (ISBN, TITLE, PublisherID, Publication_Year, Selling_Price,
        Category, StockQuantity, Threshold)
        VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
    """

    db.execute(sql, (isbn, title, publisher_id, publication_year,selling_price, category, stock, threshold))

    return jsonify({"message": "Book added successfully"}), 201


@books_bp.route("/modify/<int:isbn>", methods=["PUT"])
def modify_book(isbn):

    role = session.get("role")

    if role not in ("1", b"1", 1):
        return jsonify({"error": "Admin access required"}), 403

    existing_book = db.query_one("SELECT ISBN FROM Books WHERE ISBN = %s", (isbn,))

    if existing_book is None:
        return jsonify({"error": "Book not found"}), 404

    data = request.get_json()

    if not data:
        return jsonify({"error": "Updated book data is required"}), 400
    
    title = data.get("TITLE")
    publisher_id = data.get("PublisherID")
    publication_year = data.get("Publication_Year")
    selling_price = data.get("Selling_Price")
    category = data.get("Category")
    stock = data.get("StockQuantity")
    threshold = data.get("Threshold")

    if title is not None:
            if not isinstance(title, str):
                return jsonify({"error": "Title must be text"}), 400

            title = title.strip()

            if not title:
                return jsonify({"error": "Title cannot be empty"}), 400

    try:
        if publisher_id is not None:
            publisher_id = int(publisher_id)

        if selling_price is not None:
            selling_price = float(selling_price)

        if stock is not None:
            stock = int(stock)

        if threshold is not None:
            threshold = int(threshold)

        if publication_year is not None:
            publication_year = int(publication_year)

    except (ValueError, TypeError):
        return jsonify({"error": "Invalid numeric values"}), 400

    if publisher_id is not None and publisher_id <= 0:
        return jsonify({"error": "Invalid PublisherID"}), 400

    if selling_price is not None and selling_price <= 0:
        return jsonify({"error": "Price must be positive"}), 400

    if stock is not None and stock < 0:
        return jsonify({"error": "Stock cannot be negative"}), 400

    if threshold is not None and threshold < 0:
        return jsonify({"error": "Threshold cannot be negative"}), 400

    if publication_year is not None and not (1901 <= publication_year <= 2155):
        return jsonify({"error": "Invalid publication year"}), 400

    allowed_categories = ["Science", "Art", "Religion", "History", "Geography"]

    if category is not None and category not in allowed_categories:
        return jsonify({"error": "Invalid category"}), 400


    if publisher_id is not None:
        publisher = db.query_one("SELECT PublisherID FROM PUBLISHER WHERE PublisherID = %s",(publisher_id,))

        if publisher is None:
            return jsonify({"error": "Publisher not found"}), 404

    if all(value is None for value in [title, publisher_id, publication_year,selling_price, category, stock, threshold]):
        return jsonify({"error": "No fields provided for update"}), 400

    updates = []
    values = []

    if title is not None:
        updates.append("TITLE = %s")
        values.append(title)

    if publisher_id is not None:
        updates.append("PublisherID = %s")
        values.append(publisher_id)

    if publication_year is not None:
        updates.append("Publication_Year = %s")
        values.append(publication_year)

    if selling_price is not None:
        updates.append("Selling_Price = %s")
        values.append(selling_price)

    if category is not None:
        updates.append("Category = %s")
        values.append(category)

    if stock is not None:
        updates.append("StockQuantity = %s")
        values.append(stock)

    if threshold is not None:
        updates.append("Threshold = %s")
        values.append(threshold)

    values.append(isbn)

    sql = "UPDATE Books SET " + ", ".join(updates) + " WHERE ISBN = %s"

    db.execute(sql, tuple(values))

    return jsonify({"message": "Book updated successfully"}), 200



@books_bp.route("/confirm/<int:order_id>", methods=["POST"])
def confirm_order(order_id):


    role = session.get("role")

    if role not in ("1", b"1", 1):
        return jsonify({"error": "Admin access required"}), 403

   
    order = db.query_one(
        "SELECT OrderID, state FROM ORDERS WHERE OrderID = %s",
        (order_id,)
    )

    if order is None:
        return jsonify({"error": "Order not found"}), 404

  
    if order["state"] not in ("0", b"0", 0):
        return jsonify({"error": "Order is already confirmed"}), 409

   
    _, affected_rows = db.execute("UPDATE ORDERS SET state = _binary '1' ""WHERE OrderID = %s AND state = _binary '0'",(order_id,))

    if affected_rows == 0:
        return jsonify({"error": "Order is already confirmed"}), 409

    return jsonify({"message": "Order confirmed successfully"}), 200



@books_bp.route("/search", methods=["GET"])
def search_books():

    isbn = request.args.get("isbn")
    title = request.args.get("title")
    category = request.args.get("category")
    author = request.args.get("author")
    publisher = request.args.get("publisher")

    sql = """
        SELECT DISTINCT
            Books.ISBN,
            Books.TITLE,
            Books.PublisherID,
            PUBLISHER.Name AS Publisher,
            Books.Publication_Year,
            Books.Selling_Price,
            Books.Category,
            Books.StockQuantity,
            Books.Threshold,
            CASE
                WHEN Books.StockQuantity > 0 THEN 'Available'
                ELSE 'Out of stock'
            END AS Availability
        FROM Books
        JOIN PUBLISHER
            ON Books.PublisherID = PUBLISHER.PublisherID
        LEFT JOIN BookAuthors
            ON Books.ISBN = BookAuthors.ISBN
        LEFT JOIN AUTHOR
            ON BookAuthors.AuthorID = AUTHOR.AuthorID
    """
    conditions = []
    values = []

    if isbn:
        try:
            isbn = int(isbn)
        except ValueError:
            return jsonify({"error": "ISBN must be a number"}), 400

        if isbn <= 0:
            return jsonify({"error": "ISBN must be positive"}), 400

        conditions.append("Books.ISBN = %s")
        values.append(isbn)

    if title:
        conditions.append("Books.TITLE LIKE %s")
        values.append("%" + title + "%")

    if category:
        conditions.append("Books.Category = %s")
        values.append(category)

    if author:
        conditions.append("AUTHOR.Name LIKE %s")
        values.append("%" + author + "%")

    if publisher:
        conditions.append("PUBLISHER.Name LIKE %s")
        values.append("%" + publisher + "%")

    if conditions:
        sql += " WHERE " + " AND ".join(conditions)

    sql += " ORDER BY Books.TITLE"

    books = db.query_all(sql, tuple(values))

    return jsonify({"count": len(books),"books": books}), 200