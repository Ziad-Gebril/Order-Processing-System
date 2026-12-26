"""Shared route helpers: auth decorators, binary flag normalization and safe redirects."""

from functools import wraps
from urllib.parse import urlsplit

from flask import abort, flash, redirect, request, session, url_for


def to_text(value):
    """Normalize MySQL BINARY/VARBINARY values returned by PyMySQL into a plain string."""
    if value is None:
        return ""
    if isinstance(value, (bytes, bytearray)):
        return value.decode("utf-8", errors="ignore")
    return str(value)


def is_admin():
    return session.get("role") == "1"


def login_required(view):
    """Decorator (y3ni ben3melaha @ 2bl 2l functions) to ensure the user is logged in before accessing a route."""
    @wraps(view)
    def wrapped(*args, **kwargs):
        if not session.get("user_id"):
            flash("Please log in to continue.", "error")
            return redirect(url_for("auth.login", next=request.path))
        return view(*args, **kwargs)

    return wrapped


def customer_required(view):
    """Decorator to ensure the user is logged in and has a customer role (not admin) before accessing a route."""
    @wraps(view)
    def wrapped(*args, **kwargs):
        if not session.get("user_id"):
            flash("Please log in to continue.", "error")
            return redirect(url_for("auth.login", next=request.path))
        if session.get("role") != "0":
            abort(403)
        return view(*args, **kwargs)

    return wrapped


def _is_safe_redirect(target):
    """
    Check if the target URL is a safe relative URL for redirection.
    any URL that is external will be rejected
    """
    if not target:
        return False
    parsed = urlsplit(target)
    return not parsed.scheme and not parsed.netloc and target.startswith("/") and not target.startswith("//")


def redirect_next(fallback_endpoint="catalog.search"):
    """
    Redirect to the next URL if it's safe, otherwise redirect to a fallback endpoint.
    the next html is named in html using a block called next (e.g. <input type="hidden" name="next" value="/cart">) or use the next query parameter (e.g. /login?next=/cart) -> defined by url_for
    """
    target = request.form.get("next") or request.args.get("next")
    if _is_safe_redirect(target) and target is not None:
        return redirect(target)
    return redirect(url_for(fallback_endpoint)) # if the target is not safe, redirect to a fallback endpoint (default is catalog.search)
