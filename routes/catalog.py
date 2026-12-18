"""Book search and availability catalogue (available to both customers and admins)."""

from flask import Blueprint, render_template, request

import db

catalog_bp = Blueprint("catalog", __name__)

CATEGORIES = ["Science", "Art", "Religion", "History", "Geography"]


def search_books(filters):
    sql = [
        """
        SELECT b.ISBN, b.TITLE, b.PublisherID, b.Publication_Year, b.Selling_Price,
               b.Category, b.StockQuantity, b.Threshold,
               p.Name AS PublisherName,
               (SELECT GROUP_CONCAT(a.Name ORDER BY a.Name SEPARATOR ', ')
                  FROM BookAuthors ba
                  JOIN AUTHOR a ON a.AuthorID = ba.AuthorID
                 WHERE ba.ISBN = b.ISBN) AS Authors
        FROM Books b
        JOIN PUBLISHER p ON p.PublisherID = b.PublisherID
        WHERE 1 = 1
        """
    ]
    params = []

    if filters.get("isbn"):
        sql.append("AND CAST(b.ISBN AS CHAR) LIKE %s")
        params.append(f"%{filters['isbn']}%")
    if filters.get("title"):
        sql.append("AND b.TITLE LIKE %s")
        params.append(f"%{filters['title']}%")
    if filters.get("category"):
        sql.append("AND b.Category = %s")
        params.append(filters["category"])
    if filters.get("author"):
        sql.append(
            """
            AND EXISTS (
                SELECT 1
                FROM BookAuthors ba2
                JOIN AUTHOR a2 ON a2.AuthorID = ba2.AuthorID
                WHERE ba2.ISBN = b.ISBN AND a2.Name LIKE %s
            )
            """
        )
        params.append(f"%{filters['author']}%")
    if filters.get("publisher"):
        sql.append("AND p.Name LIKE %s")
        params.append(f"%{filters['publisher']}%")
    if filters.get("year"):
        sql.append("AND b.Publication_Year = %s")
        params.append(filters["year"])

    sql.append("ORDER BY b.TITLE ASC")
    return db.query_all(" ".join(sql), params)


@catalog_bp.route("/")
def home():
    return _render_search({})


@catalog_bp.route("/books")
def search():
    filters = {
        "isbn": (request.args.get("isbn") or "").strip(),
        "title": (request.args.get("title") or "").strip(),
        "category": (request.args.get("category") or "").strip(),
        "author": (request.args.get("author") or "").strip(),
        "publisher": (request.args.get("publisher") or "").strip(),
        "year": (request.args.get("year") or "").strip(),
    }
    if filters["category"] and filters["category"] not in CATEGORIES:
        filters["category"] = ""
    if filters["year"] and not (filters["year"].isascii() and filters["year"].isdigit()):
        filters["year"] = ""
    return _render_search(filters)


def _render_search(filters):
    books = search_books(filters)
    return render_template(
        "catalog/search.html",
        books=books,
        filters=filters,
        categories=CATEGORIES,
    )