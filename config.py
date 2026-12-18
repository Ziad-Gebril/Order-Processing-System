import os
from pathlib import Path
from dotenv import load_dotenv

# path relative to this file so it works regardless of working directory
BASE_DIR = Path(__file__).resolve().parent
load_dotenv(BASE_DIR / ".env")


class Config:
    """Application configuration loaded from environment variables (or loaded .env file) with local-dev defaults."""

    # Flask secret key for session management and CSRF protection,
    # We are using a default value for local development
    SECRET_KEY = os.environ.get("SECRET_KEY", "dev-secret-key-change-in-production")

    DB_HOST = os.environ.get("DB_HOST", "127.0.0.1")
    DB_PORT = int(os.environ.get("DB_PORT", "3306"))
    DB_USER = os.environ.get("DB_USER", "root")
    DB_PASSWORD = os.environ.get("DB_PASSWORD", "root")
    DB_NAME = os.environ.get("DB_NAME", "Order_Processing_system")
    DB_CHARSET = "utf8mb4" # Full 4-byte Unicode support (emojis, extended scripts, supplementary characters)
    DB_POOL_SIZE = int(os.environ.get("DB_POOL_SIZE", "10"))

    ADMIN_USER_ID = os.environ.get("ADMIN_USER_ID", "")