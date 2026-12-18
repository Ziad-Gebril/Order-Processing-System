"""Shopping cart routes for customers: view, add, update quantity and remove items."""

from decimal import Decimal

import pymysql
from flask import Blueprint, flash, redirect, render_template, request, session, url_for

import db
from routes.utils import customer_required, redirect_next

cart_bp = Blueprint("cart", __name__)


def get_cart_items(cart_id):
    rows = db.query_all(
        """
        SELECT ci.CARTID, ci.ISBN, ci.Quantity, ci.Price,
               b.TITLE, b.Category, b.StockQuantity, b.Selling_Price
        FROM CartItems ci
        JOIN Books b ON b.ISBN = ci.ISBN
        WHERE ci.CARTID = %s
        ORDER BY b.TITLE ASC
        """,
        (cart_id,),
    )
    total = Decimal("0.00")
    for row in rows:
        row["LineTotal"] = Decimal(row["Price"]) * int(row["Quantity"])
        total += row["LineTotal"]
    return rows, total


def _parse_positive_int(value, field_name="Quantity"):
    try:
        number = int(value)
    except (TypeError, ValueError):
        raise ValueError(f"{field_name} must be a whole number.")
    if number <= 0:
        raise ValueError(f"{field_name} must be greater than zero.")
    return number


@cart_bp.route("/cart")
@customer_required
def view_cart():
    cart_id = int(session["cart_id"])
    items, total = get_cart_items(cart_id)
    return render_template("cart/cart.html", items=items, total=total)


@cart_bp.route("/cart/add", methods=["POST"])
@customer_required
def add_to_cart():
    cart_id = int(session["cart_id"])
    try:
        isbn = int(request.form.get("isbn", ""))
    except (TypeError, ValueError):
        flash("Invalid book ISBN.", "error")
        return redirect_next("catalog.search")

    try:
        quantity = _parse_positive_int(request.form.get("quantity") or "1")
    except ValueError as exc:
        flash(str(exc), "error")
        return redirect_next("catalog.search")

    try:
        with db.tx() as cursor:
            cursor.execute(
                "SELECT ISBN, TITLE, Selling_Price, StockQuantity FROM Books WHERE ISBN = %s FOR UPDATE",
                (isbn,),
            )
            book = cursor.fetchone()
            if not book:
                raise ValueError("Book not found.")

            cursor.execute(
                "SELECT Quantity FROM CartItems WHERE CARTID = %s AND ISBN = %s FOR UPDATE",
                (cart_id, isbn),
            )
            existing = cursor.fetchone()
            current_qty = int(existing["Quantity"]) if existing else 0
            new_qty = current_qty + quantity
            if new_qty > int(book["StockQuantity"]):
                raise ValueError(
                    f"Only {book['StockQuantity']} copy/copies of '{book['TITLE']}' are available in stock."
                )

            if existing:
                cursor.execute(
                    "UPDATE CartItems SET Quantity = %s WHERE CARTID = %s AND ISBN = %s",
                    (new_qty, cart_id, isbn),
                )
            else:
                cursor.execute(
                    """
                    INSERT INTO CartItems (CARTID, ISBN, Quantity, Price)
                    VALUES (%s, %s, %s, %s)
                    """,
                    (cart_id, isbn, quantity, book["Selling_Price"]),
                )
    except ValueError as exc:
        flash(str(exc), "error")
    except pymysql.MySQLError:
        flash("Could not add the book to your cart.", "error")
    else:
        flash(f"Added {quantity} copy/copies of '{book['TITLE']}' to your cart.", "success")

    return redirect_next("catalog.search")


@cart_bp.route("/cart/update", methods=["POST"])
@customer_required
def update_cart_item():
    cart_id = int(session["cart_id"])
    try:
        isbn = int(request.form.get("isbn", ""))
    except (TypeError, ValueError):
        flash("Invalid book ISBN.", "error")
        return redirect(url_for("cart.view_cart"))

    try:
        quantity = int(request.form.get("quantity", ""))
    except (TypeError, ValueError):
        flash("Quantity must be a whole number.", "error")
        return redirect(url_for("cart.view_cart"))

    if quantity <= 0:
        with db.tx() as cursor:
            cursor.execute(
                "DELETE FROM CartItems WHERE CARTID = %s AND ISBN = %s",
                (cart_id, isbn),
            )
        flash("Item removed from your cart.", "success")
        return redirect(url_for("cart.view_cart"))

    try:
        with db.tx() as cursor:
            cursor.execute(
                "SELECT TITLE, StockQuantity FROM Books WHERE ISBN = %s FOR UPDATE",
                (isbn,),
            )
            book = cursor.fetchone()
            if not book:
                raise ValueError("Book not found.")
            cursor.execute(
                "SELECT Quantity FROM CartItems WHERE CARTID = %s AND ISBN = %s FOR UPDATE",
                (cart_id, isbn),
            )
            if not cursor.fetchone():
                raise ValueError("This book is not in your cart.")
            if quantity > int(book["StockQuantity"]):
                raise ValueError(
                    f"Only {book['StockQuantity']} copy/copies of '{book['TITLE']}' are available in stock."
                )
            cursor.execute(
                "UPDATE CartItems SET Quantity = %s WHERE CARTID = %s AND ISBN = %s",
                (quantity, cart_id, isbn),
            )
    except ValueError as exc:
        flash(str(exc), "error")
    except pymysql.MySQLError:
        flash("Could not update your cart.", "error")
    else:
        flash("Cart updated.", "success")

    return redirect(url_for("cart.view_cart"))


@cart_bp.route("/cart/remove", methods=["POST"])
@cart_bp.route("/cart/remove/<int:isbn>", methods=["POST"])
@customer_required
def remove_from_cart(isbn=None):
    cart_id = int(session["cart_id"])
    if isbn is None:
        try:
            isbn = int(request.form.get("isbn", ""))
        except (TypeError, ValueError):
            flash("Invalid book ISBN.", "error")
            return redirect(url_for("cart.view_cart"))

    with db.tx() as cursor:
        cursor.execute(
            "DELETE FROM CartItems WHERE CARTID = %s AND ISBN = %s",
            (cart_id, isbn),
        )
        removed = cursor.rowcount
    if removed:
        flash("Item removed from your cart.", "success")
    else:
        flash("That book was not in your cart.", "info")
    return redirect(url_for("cart.view_cart"))