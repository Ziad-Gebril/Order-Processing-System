"""Checkout route: validate a credit card and place an atomic order."""
import hashlib
import re
from datetime import date
from decimal import Decimal
import pymysql
from flask import Blueprint, flash, redirect, render_template, request, session, url_for
import db
from routes.cart import get_cart_items, stock_problems
from routes.utils import customer_required

checkout_bp = Blueprint("checkout", __name__)

EXPIRY_RE = re.compile(r"^(0[1-9]|1[0-2])/(\d{2})$")

def luhn_valid(card_number):
    """Return True when the digit string passes the Luhn checksum."""
    if not card_number.isdigit() or not (13 <= len(card_number) <= 19):
        return False
    total = 0
    parity = len(card_number) % 2
    for index, char in enumerate(card_number):
        digit = int(char)
        if index % 2 == parity:
            digit *= 2
            if digit > 9:
                digit -= 9
        total += digit
    return total % 10 == 0

def expiry_valid(expiry):
    """Validate MM/YY format and ensure the card has not expired."""
    match = EXPIRY_RE.match(expiry or "")
    if not match:
        return False
    month = int(match.group(1))
    year = 2000 + int(match.group(2))
    today = date.today()
    return (year, month) >= (today.year, today.month)

def _render_checkout(items, total, form=None, saved_cards=None):
    return render_template(
        "checkout/checkout.html",
        items=items,
        total=total,
        form=form or {},
        saved_cards=saved_cards or [],
    )

@checkout_bp.route("/checkout", methods=["GET", "POST"])
@customer_required
def checkout():
    cart_id = int(session["cart_id"])
    user_id = int(session["user_id"])
    items, total = get_cart_items(cart_id)
    
    # Fetch previously saved cards for this user
    saved_cards = db.query_all(
        "SELECT HashedCNUM, Last4Dig, ExpiryDate, CardHolderName FROM `CREDIT CARDS` WHERE UserID = %s",
        (user_id,)
    )
    for c in saved_cards:
        c["Expired"] = not expiry_valid(c["ExpiryDate"])
    
    if request.method == "GET":
        for message in stock_problems(items):
            flash(message + " Please update your cart before paying.", "error")
        return _render_checkout(items, total, saved_cards=saved_cards)
        
    if not items:
        flash("Your cart is empty. Add books before checking out.", "error")
        return redirect(url_for("cart.view_cart"))
        
    # Check if the user selected a saved card via a form field named 'saved_card_hash'
    saved_card_hash = request.form.get("saved_card_hash")
    is_new_card = not saved_card_hash
    
    if saved_card_hash:
        # user selected a saved card, find it in the saved_cards list
        card_row = next((c for c in saved_cards if c["HashedCNUM"] == saved_card_hash), None)
        
        if not card_row:
            flash("Invalid saved card selection.", "error")
            return _render_checkout(items, total, form={}, saved_cards=saved_cards)
            
        if not expiry_valid(card_row["ExpiryDate"]):
            flash("The selected card has expired. Please choose another or enter a new one.", "error")
            return _render_checkout(items, total, form={}, saved_cards=saved_cards)
            
        # Use the stored details directly
        card_hash = card_row["HashedCNUM"]
        last4 = card_row["Last4Dig"]
        expiry = card_row["ExpiryDate"]
        cardholder = card_row["CardHolderName"]
        form = {"cardholder_name": cardholder, "expiry_date": expiry}
        
    else:
        # --- USER IS ENTERING A NEW CARD ---
        raw_card = request.form.get("card_number") or request.form.get("cardnumber") or ""
        expiry = (request.form.get("expiry_date") or request.form.get("expiry") or "").strip()
        cardholder = (
            request.form.get("cardholder_name")
            or request.form.get("card_holder_name")
            or request.form.get("cardholder")
            or ""
        ).strip()
        
        form = {"cardholder_name": cardholder, "expiry_date": expiry}
        card_number = re.sub(r"[\s-]", "", raw_card)
        
        if not card_number.isdigit() or not (13 <= len(card_number) <= 19):
            flash("Please enter a valid credit card number (13-19 digits).", "error")
            return _render_checkout(items, total, form, saved_cards)
            
        if not luhn_valid(card_number):
            flash("The credit card number is invalid (failed checksum validation).", "error")
            return _render_checkout(items, total, form, saved_cards)
            
        if not expiry_valid(expiry):
            flash("Please enter a valid, unexpired expiry date in MM/YY format.", "error")
            return _render_checkout(items, total, form, saved_cards)
            
        if not cardholder:
            flash("Card holder name is required.", "error")
            return _render_checkout(items, total, form, saved_cards)
            
        card_hash = hashlib.sha256(card_number.encode("utf-8")).hexdigest()
        last4 = card_number[-4:]  # Kept as string to match VARCHAR(4)
        
    try:
        with db.tx() as cursor:
            # Re-read and lock the cart rows inside the transaction.
            cursor.execute(
                """
                SELECT CARTID, ISBN, Quantity
                FROM CartItems
                WHERE CARTID = %s
                FOR UPDATE
                """,
                (cart_id,),
            )
            cart_rows = cursor.fetchall()
            if not cart_rows:
                raise ValueError("Your cart is empty. Add books before checking out.")
                
            isbns = sorted({int(row["ISBN"]) for row in cart_rows})
            placeholders = ", ".join(["%s"] * len(isbns))
            cursor.execute(
                f"""
                SELECT ISBN, TITLE, StockQuantity, Selling_Price
                FROM Books
                WHERE ISBN IN ({placeholders})
                FOR UPDATE
                """,
                isbns,
            )
            books = {int(row["ISBN"]): row for row in cursor.fetchall()}
            
            total_price = Decimal("0.00")
            line_items = []
            for row in cart_rows:
                isbn = int(row["ISBN"])
                qty = int(row["Quantity"])
                book = books.get(isbn)
                if not book:
                    raise ValueError(f"Book {isbn} no longer exists.")
                if qty > int(book["StockQuantity"]):
                    raise ValueError(
                        f"Insufficient stock for '{book['TITLE']}': "
                        f"requested {qty}, available {book['StockQuantity']}."
                    )
                unit_price = Decimal(book["Selling_Price"])
                total_price += unit_price * qty
                line_items.append((isbn, qty, unit_price))
                
            cursor.execute(
                """
                INSERT INTO SALES (UserID, TotalPrice, Date)
                VALUES (%s, %s, NOW())
                """,
                (user_id, total_price),
            )
            sale_id = cursor.lastrowid

            for isbn, qty, unit_price in line_items:
                cursor.execute(
                    """
                    INSERT INTO SALES_ITEMS (SaleID, ISBN, Quantity, Price)
                    VALUES (%s, %s, %s, %s)
                    """,
                    (sale_id, isbn, qty, unit_price),
                )
                cursor.execute(
                    """
                    UPDATE Books
                    SET StockQuantity = StockQuantity - %s
                    WHERE ISBN = %s
                    """,
                    (qty, isbn),
                )
                
            # Only save to the database if it's a newly entered card
            if is_new_card:
                cursor.execute(
                    """
                    INSERT INTO `CREDIT CARDS`
                        (HashedCNUM, UserID, ExpiryDate, CardHolderName, Last4Dig)
                    VALUES (%s, %s, %s, %s, %s) AS incoming
                    ON DUPLICATE KEY UPDATE
                        UserID = incoming.UserID,
                        ExpiryDate = incoming.ExpiryDate,
                        CardHolderName = incoming.CardHolderName,
                        Last4Dig = incoming.Last4Dig
                    """,
                    (card_hash, user_id, expiry, cardholder, last4),
                )
                
            cursor.execute("DELETE FROM CartItems WHERE CARTID = %s", (cart_id,))
            
    except ValueError as exc:
        flash(str(exc), "error")
        items, total = get_cart_items(cart_id)
        return _render_checkout(items, total, form, saved_cards)
    except pymysql.MySQLError as exc:
        message = exc.args[-1] if exc.args else str(exc)
        flash(f"Checkout could not be completed: {message}", "error")
        items, total = get_cart_items(cart_id)
        return _render_checkout(items, total, form, saved_cards)
        
    flash("Payment validated and order placed successfully.", "success")
    return redirect(url_for("orders.order_detail", sale_id=sale_id))