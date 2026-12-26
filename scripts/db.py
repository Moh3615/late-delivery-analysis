"""Shared database connection. Set OLIST_DB_PASSWORD, or type it when asked."""
import getpass
import os
import sys

from sqlalchemy import URL, create_engine
from sqlalchemy.exc import OperationalError


def get_engine():
    password = os.environ.get("OLIST_DB_PASSWORD")
    if password is None:
        password = getpass.getpass("MySQL password: ")
    engine = create_engine(
        URL.create(
            "mysql+pymysql",
            username=os.environ.get("OLIST_DB_USER", "root"),
            password=password,
            host=os.environ.get("OLIST_DB_HOST", "localhost"),
            port=int(os.environ.get("OLIST_DB_PORT", "3306")),
            database="olist",
            query={"charset": "utf8mb4"},
        )
    )
    try:
        engine.connect().close()
    except OperationalError as error:
        sys.exit(
            f"Could not connect to MySQL: {error.orig}\n"
            "Check that MySQL is running, the password is right, "
            "and sql/01_schema.sql has been run."
        )
    return engine
