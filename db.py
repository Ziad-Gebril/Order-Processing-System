"""Database helpers: a small PyMySQL connection pool, DictCursor queries and a tx() context manager."""

from contextlib import contextmanager
from queue import Empty, LifoQueue

import pymysql
from pymysql.cursors import DictCursor

# current_app is a special Flask object that points to whichever Flask app is
# currently handling a request (or running inside a "with app.app_context():"" block).
# We only have access to current_app while Flask is actively running/handling code.
from flask import current_app


def _new_connection():
    """Reads current_app.config and opens a pymysql.connect(...)"""

    # Grab the configuration dictionary (database host, port, username, password, etc.)
    # from the currently active Flask application.
    cfg = current_app.config

    # Open a brand-new network connection to the MySQL/MariaDB database server.
    return pymysql.connect(
        host=cfg["DB_HOST"],
        port=int(cfg["DB_PORT"]),
        user=cfg["DB_USER"],
        password=cfg["DB_PASSWORD"],
        database=cfg["DB_NAME"],
        charset=cfg.get("DB_CHARSET", "utf8mb4"),
        cursorclass=DictCursor, # Makes fetchone()/fetchall() return dicts keyed by column name (e.g., row["current_id"]) instead of tuples.
        autocommit=False, # Changes are not persisted automatically; you must call conn.commit() (or exit tx() cleanly) to save writes, or conn.rollback() to discard them.
    )


def init_app(app):
    # Called once when setting up the Flask app.
    # Creates a thread-safe stack/queue (LifoQueue = Last-In, First-Out) to hold idle
    # database connections so different requests can share and reuse them safely.
    # app.extensions is Flask's standard dictionary for attaching extension data to app.
    app.extensions["db_pool"] = LifoQueue(maxsize=int(app.config.get("DB_POOL_SIZE", 10)))
    
    # Register _teardown_pool to run automatically at the end of every Flask app/request context.
    # this is a convention, in our case the _teardown_pool is empty because we handle closing in all cases
    app.teardown_appcontext(_teardown_pool)


def _teardown_pool(exc=None):
    # Connections are returned to the pool by each helper; nothing request-scoped to close here.
    return None


def _get_connection():
    # Look up the connection pool attached to the current Flask app.
    pool = current_app.extensions["db_pool"]
    try:
        # Try to grab an already-open, idle connection without waiting.
        # LIFO hands back the most recently used connection, which is usually still warm/alive.
        conn = pool.get_nowait()

        # Check that the database server hasn't closed this idle connection;
        # if it did, reconnect=True tells PyMySQL to re-establish it automatically.
        conn.ping(reconnect=True)
        return conn
    except Empty:
        # The pool had no idle connections available right now, so open a fresh one.
        return _new_connection()


def _release_connection(conn, broken=False):
    # If connection creation itself failed, conn might be None to clean up.
    if conn is None:
        return

    # If the connection had an error (broken=True) or is already closed (not conn.open),
    # close it and throw it away instead of putting a bad connection back into the pool.
    if broken or not conn.open:
        try:
            conn.close()
        except Exception:
            # Ignore errors while closing a broken socket so we don't hide the real error.
            pass
        return

    # Before reusing a healthy connection, roll back any open/uncommitted transaction state
    # so the next request starts with a completely clean slate.
    try:
        conn.rollback()
    except Exception:
        # If even rollback() fails, the connection is unhealthy—close it and do not pool it.
        try:
            conn.close()
        except Exception:
            pass
        return

    # Put the clean connection back into the pool so another request can reuse it.
    pool = current_app.extensions["db_pool"]
    try:
        pool.put_nowait(conn)
    except Exception:
        # If the pool is already full (for example, after a brief traffic spike created extra
        # connections beyond maxsize), close this extra connection instead of failing.
        conn.close()

# Query & Transaction Helpers

def query_all(sql, params=None):
    """runs sql, paramters may be passed in params for sql injection safe querying; returns all rows as a list of dicts"""
    conn = _get_connection()
    broken = False
    try:
        with conn.cursor() as cursor:
            cursor.execute(sql, params or ())
            return cursor.fetchall()
    except Exception:
        broken = True
        raise
    finally:
        _release_connection(conn, broken=broken)


def query_one(sql, params=None):
    """same as query_all but returns only the first row (or None if no rows)"""
    conn = _get_connection()
    broken = False
    try:
        with conn.cursor() as cursor:
            cursor.execute(sql, params or ())
            return cursor.fetchone()
    except Exception:
        broken = True
        raise
    finally:
        _release_connection(conn, broken=broken)


def execute(sql, params=None):
    """Execute a single write statement and commit it immediately."""
    conn = _get_connection()
    broken = False
    try:
        with conn.cursor() as cursor:
            cursor.execute(sql, params or ())
            rowcount = cursor.rowcount
            lastrowid = cursor.lastrowid
        conn.commit()
        return lastrowid, rowcount
    except Exception:
        try:
            conn.rollback()
        except Exception:
            broken = True
        raise
    finally:
        _release_connection(conn, broken=broken)


@contextmanager
def tx():
    """
    Lets multiple statements run in one atomic transaction on the same connection and cursor:
    
    with db.tx() as cur:
        new_id = db.next_id(cur, "orders", "order_id")
        cur.execute("INSERT INTO orders ...", ...)
        cur.execute("UPDATE inventory SET qty = qty - %s ...", ...)
    
    (Commits automatically here if no exception escaped; rolls back if an exception occurred.)
    """
    conn = _get_connection()
    cursor = conn.cursor()
    broken = False
    try:
        yield cursor
        conn.commit()
    except Exception:
        try:
            conn.rollback()
        except Exception:
            broken = True
        raise
    finally:
        try:
            cursor.close()
        except Exception:
            broken = True
        # A fresh rollback is harmless after commit and clears any open read transaction.
        _release_connection(conn, broken=broken)


# def next_id(cursor, table, column):
#     """Allocate the next integer primary key safely inside the current transaction.

#     Designed for tables without AUTO_INCREMENT, so the current highest key is read with
#     FOR UPDATE and incremented inside the transaction to prevent concurrent transactions
#     taking the same ID.
#     """
#     cursor.execute(
#         f"SELECT `{column}` AS current_id FROM `{table}` "
#         f"ORDER BY `{column}` DESC LIMIT 1 FOR UPDATE"
#     )
#     row = cursor.fetchone()
#     return (int(row["current_id"]) + 1) if row else 1
