"""Authentication and customer profile routes: signup, login, logout, edit personal info."""

import re
import traceback

import pymysql
from flask import Blueprint, flash, redirect, render_template, request, session, url_for
from werkzeug.security import check_password_hash, generate_password_hash

import db
from routes.utils import login_required, redirect_next, to_text

auth_bp = Blueprint("auth", __name__)

EMAIL_RE = re.compile(r"^[^@\s]+@[^@\s]+\.[^@\s]+$") # Matches a string with one or more non-whitespace, non-@ characters + @ + one or more non-whitespace, non-@ characters + a literal dot + one or more non-whitespace, non-@ characters at the end.
PHONE_RE = re.compile(r"^\+20[0-9]{10}$") # Matches an exact string starting with +20 followed by 10 digits from 0 to 9 (13 characters total).


def _verify_password(hashed, password):
    try:
        return check_password_hash(hashed, password)
    except (ValueError, TypeError):
        return False


def _login_session(user_row, username):
    session.clear()
    session["user_id"] = int(user_row["UserID"])
    session["cart_id"] = int(user_row["CARTID"])
    session["username"] = username
    session["role"] = to_text(user_row["Role"]).strip() # using text (1=admin/0=user) instead of binary incase of adding multiple users and changing conditions in the future
    full_name = f"{user_row['FName']} {user_row['LName']}".strip()
    session["name"] = full_name or username


@auth_bp.route("/signup", methods=["GET", "POST"])
def signup():
    if session.get("user_id"):
        return redirect(url_for("catalog.search")) # Redirects already-logged-in users to catalog.search

    form = {k: (request.form.get(k) or "").strip() for k in (
        "username", "first_name", "middle_name", "last_name", "email", "phone", "address"
    )}

    if request.method == "POST":
        username = form["username"]
        password = request.form.get("password") or ""
        confirm_password = request.form.get("confirm_password")

        if not username or not password or not form["first_name"] or not form["last_name"]:
            flash("Username, password, first name and last name are required.", "error")
        elif not form["email"] or not EMAIL_RE.match(form["email"]):
            flash("Please enter a valid e-mail address.", "error")
        elif not form["phone"] or not PHONE_RE.match(form["phone"]):
            flash("Phone number must be in the format +20 followed by 10 digits.", "error")
        elif not form["address"]:
            flash("Shipping address is required.", "error")
        elif len(password) < 6:
            flash("Password must be at least 6 characters long.", "error")
        elif confirm_password is not None and confirm_password != password:
            flash("Passwords do not match.", "error")
        else:
            try:
                with db.tx() as cursor:
                    cursor.execute(
                        "SELECT CID FROM CREDENTIALS WHERE UserName = %s LIMIT 1 FOR UPDATE",
                        (username,),
                    )
                    if cursor.fetchone():
                        raise ValueError("This username is already taken.")

                    cursor.execute("INSERT INTO CART () VALUES ()")
                    cart_id = cursor.lastrowid

                    cursor.execute(
                        """
                        INSERT INTO `USER`
                            (FName, MName, LName, Role, Phone, Email, Address, CARTID)
                        VALUES (%s, %s, %s, '0', %s, %s, %s, %s)
                        """,
                        (
                            form["first_name"],
                            form["middle_name"] or None,
                            form["last_name"],
                            form["phone"],
                            form["email"],
                            form["address"],
                            cart_id,
                        ),
                    )
                    user_id = cursor.lastrowid

                    cursor.execute(
                        """
                        INSERT INTO CREDENTIALS (UserID, UserName, HashedPassword)
                        VALUES (%s, %s, %s)
                        """,
                        (user_id, username, generate_password_hash(password)),
                    )
            except ValueError as exc:
                flash(str(exc), "error")
            except pymysql.err.IntegrityError:
                flash("Could not create the account because some information is invalid or duplicated.", "error")
            except pymysql.MySQLError as e:
                flash("Could not create the account. Please check that every field is valid and not too long.", "error")
                print("Exception class:", type(e).__name__)
                print("Args:", e.args)
                if len(e.args) >= 2:
                    print(f"MySQL error {e.args[0]}: {e.args[1]}")
            else:
                flash("Account created successfully. Please log in.", "success")
                return redirect(url_for("auth.login"))

    return render_template("auth/signup.html", form=form)


@auth_bp.route("/login", methods=["GET", "POST"])
def login():
    if session.get("user_id"):
        return redirect(url_for("catalog.search"))

    username = ""
    if request.method == "POST":
        username = (request.form.get("username") or "").strip()
        password = request.form.get("password") or ""
        if not username or not password:
            flash("Enter your username and password.", "error")
        else:
            row = db.query_one(
                """
                SELECT c.UserName, c.HashedPassword,
                       u.UserID, u.CARTID, u.Role, u.FName, u.LName
                FROM CREDENTIALS c
                JOIN `USER` u ON u.UserID = c.UserID
                WHERE c.UserName = %s
                LIMIT 1
                """,
                (username,),
            )
            if not row or not _verify_password(row["HashedPassword"], password):
                flash("Invalid username or password.", "error")
            else:
                _login_session(row, username)
                flash("Welcome back, %s!" % (row["FName"] or username), "success")
                return redirect_next()

    return render_template("auth/login.html", username=username, next=request.args.get("next", ""))


@auth_bp.route("/logout", methods=["GET", "POST"])
@login_required
def logout():
    cart_id = session.get("cart_id")
    if cart_id is not None:
        try:
            with db.tx() as cursor:
                cursor.execute(
                    "DELETE FROM CartItems WHERE CARTID = %s",
                    (int(cart_id),),
                )
        except pymysql.MySQLError:
            flash("Could not clear your cart items while logging out.", "error")
    session.clear()
    flash("You have been logged out.", "success")
    return redirect(url_for("auth.login"))


def _load_profile(user_id):
    return db.query_one(
        """
        SELECT u.UserID, u.FName, u.MName, u.LName, u.Email, u.Phone, u.Address,
               u.CARTID, c.CID, c.UserName
        FROM `USER` u
        JOIN CREDENTIALS c ON c.UserID = u.UserID
        WHERE u.UserID = %s
        """,
        (user_id,),
    )


@auth_bp.route("/profile", methods=["GET", "POST"])
@login_required
def profile():
    user_id = int(session["user_id"])

    if request.method == "POST":
        first_name = (request.form.get("first_name") or request.form.get("fname") or "").strip()
        middle_name = (request.form.get("middle_name") or request.form.get("mname") or "").strip()
        last_name = (request.form.get("last_name") or request.form.get("lname") or "").strip()
        email = (request.form.get("email") or "").strip()
        phone = (request.form.get("phone") or "").strip()
        address = (request.form.get("address") or "").strip()
        username = (request.form.get("username") or "").strip()
        current_password = request.form.get("current_password") or ""
        new_password = request.form.get("new_password") or ""
        confirm_password = request.form.get("confirm_password")

        error = None
        if not first_name or not last_name:
            error = "First name and last name are required."
        elif not email or not EMAIL_RE.match(email):
            error = "Please enter a valid e-mail address."
        elif not phone or not PHONE_RE.match(phone):
            error = "Phone number must be in the format +20 followed by 10 digits."
        elif not address:
            error = "Shipping address is required."
        elif new_password and len(new_password) < 6:
            error = "New password must be at least 6 characters long."
        elif new_password and confirm_password is not None and new_password != confirm_password:
            error = "New passwords do not match."

        if error:
            flash(error, "error")
            return render_template("auth/profile.html", profile=_load_profile(user_id) or {})

        try:
            with db.tx() as cursor:
                cursor.execute(
                    """
                    SELECT c.CID, c.UserName, c.HashedPassword
                    FROM CREDENTIALS c
                    WHERE c.UserID = %s
                    LIMIT 1
                    FOR UPDATE
                    """,
                    (user_id,),
                )
                cred = cursor.fetchone()
                if not cred:
                    raise ValueError("Account credentials were not found.")

                final_username = username or cred["UserName"]
                if final_username != cred["UserName"]:
                    cursor.execute(
                        "SELECT CID FROM CREDENTIALS WHERE UserName = %s AND CID <> %s LIMIT 1",
                        (final_username, cred["CID"]),
                    )
                    if cursor.fetchone():
                        raise ValueError("This username is already taken.")

                update_password = False
                if new_password:
                    if not current_password or not _verify_password(cred["HashedPassword"], current_password):
                        raise ValueError("Current password is incorrect.")
                    update_password = True

                cursor.execute(
                    """
                    UPDATE `USER`
                    SET FName = %s, MName = %s, LName = %s, Email = %s, Phone = %s, Address = %s
                    WHERE UserID = %s
                    """,
                    (
                        first_name,
                        middle_name or None,
                        last_name,
                        email,
                        phone or None,
                        address,
                        user_id,
                    ),
                )

                if update_password:
                    cursor.execute(
                        "UPDATE CREDENTIALS SET UserName = %s, HashedPassword = %s WHERE CID = %s",
                        (final_username, generate_password_hash(new_password), cred["CID"]),
                    )
                else:
                    cursor.execute(
                        "UPDATE CREDENTIALS SET UserName = %s WHERE CID = %s",
                        (final_username, cred["CID"]),
                    )
        except ValueError as exc:
            flash(str(exc), "error")
            return render_template("auth/profile.html", profile=_load_profile(user_id) or {})
        except pymysql.MySQLError:
            flash("Could not update your information. Please check that every field is valid and not too long.", "error")
            return render_template("auth/profile.html", profile=_load_profile(user_id) or {})
        else:
            session["username"] = final_username
            session["name"] = f"{first_name} {last_name}".strip()
            flash("Personal information updated successfully.", "success")
            return redirect(url_for("auth.profile"))

    profile_row = _load_profile(user_id)
    if not profile_row:
        session.clear()
        flash("Your account could not be found. Please log in again.", "error")
        return redirect(url_for("auth.login"))
    return render_template("auth/profile.html", profile=profile_row)