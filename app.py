"""Flask application factory for the Order Processing System."""

from flask import Flask, flash, redirect, render_template, request, session, url_for

from config import Config
import db

import os



def create_app(config_object=None):
    app = Flask(__name__)
    app.config.from_object(Config)
    if config_object is not None:
        if isinstance(config_object, dict):
            app.config.update(config_object)
        else:
            app.config.from_object(config_object)

    db.init_app(app)

    # implemented by person 2:
    from routes.auth import auth_bp
    from routes.cart import cart_bp
    from routes.catalog import catalog_bp
    from routes.checkout import checkout_bp
    from routes.orders import orders_bp

    app.register_blueprint(auth_bp)
    app.register_blueprint(catalog_bp)
    app.register_blueprint(cart_bp)
    app.register_blueprint(checkout_bp)
    app.register_blueprint(orders_bp)

    from routes.books import books_bp
    app.register_blueprint(books_bp)

    from routes.reports import reports_bp
    app.register_blueprint(reports_bp)

    @app.context_processor
    def inject_globals():
        return {
            "current_user": {
                "user_id": session.get("user_id"),
                "cart_id": session.get("cart_id"),
                "username": session.get("username"),
                "name": session.get("name"),
                "role": session.get("role"),
            }
        }

    @app.errorhandler(403)
    def forbidden(error):
        return render_template("error.html", code=403, title="Forbidden",
                               message="You do not have permission to access this page."), 403

    @app.errorhandler(404)
    def not_found(error):
        return render_template("error.html", code=404, title="Page not found",
                               message="The page or record you requested could not be found."), 404

    @app.errorhandler(500)
    def server_error(error):
        return render_template("error.html", code=500, title="Server error",
                               message="An unexpected error occurred. Please check that the database is running and try again."), 500

    @app.route("/reports")
    def reports_page():
        if "user_id" not in session:
            flash("Please log in as an administrator to view reports.", "error")
            return redirect(url_for("auth.login"))
        if session.get("role") != "1":
            return render_template(
                "error.html",
                code=403,
                title="Forbidden",
                message="You do not have permission to access this page."
            ), 403
        return render_template("reports.html")
    return app


app = create_app()

if __name__ == "__main__":
    host = os.getenv("FLASK_RUN_HOST", "0.0.0.0")
    port = int(os.getenv("PORT", "5000"))
    app.run(host=host, port=port, debug=True)

    
    with db.tx() as cursor:
        cursor.execute("USE `Order_Processing_system`")


