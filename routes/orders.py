"""Customer past-order history routes."""

from flask import Blueprint, abort, render_template, session

import db
from routes.utils import customer_required

orders_bp = Blueprint("orders", __name__)


def _fetch_order_items(sale_ids):
    if not sale_ids:
        return {}
    placeholders = ", ".join(["%s"] * len(sale_ids))
    rows = db.query_all(
        f"""
        SELECT si.SaleID, si.ISBN, si.Quantity, si.Price,
               b.TITLE, (si.Quantity * si.Price) AS LineTotal
        FROM SALES_ITEMS si
        JOIN Books b ON b.ISBN = si.ISBN
        WHERE si.SaleID IN ({placeholders})
        ORDER BY si.SaleID ASC, si.ISBN ASC
        """,
        list(sale_ids),
    )
    grouped = {}
    for row in rows:
        grouped.setdefault(int(row["SaleID"]), []).append(row)
    return grouped


@orders_bp.route("/orders")
@customer_required
def past_orders():
    user_id = int(session["user_id"])
    sales = db.query_all(
        """
        SELECT SaleID, TotalPrice, Date
        FROM SALES
        WHERE UserID = %s
        ORDER BY Date DESC, SaleID DESC
        """,
        (user_id,),
    )
    grouped = _fetch_order_items([int(sale["SaleID"]) for sale in sales])
    orders = []
    for sale in sales:
        sale_id = int(sale["SaleID"])
        orders.append(
            {
                "SaleID": sale_id,
                "TotalPrice": sale["TotalPrice"],
                "Date": sale["Date"],
                "Items": grouped.get(sale_id, []),
            }
        )
    return render_template("orders/orders.html", orders=orders)


@orders_bp.route("/orders/<int:sale_id>")
@customer_required
def order_detail(sale_id):
    user_id = int(session["user_id"])
    sale = db.query_one(
        """
        SELECT SaleID, UserID, TotalPrice, Date
        FROM SALES
        WHERE SaleID = %s AND UserID = %s
        """,
        (sale_id, user_id),
    )
    if not sale:
        abort(404)
    items = _fetch_order_items([sale_id]).get(sale_id, [])
    return render_template("orders/order_detail.html", order=sale, items=items)
