
import os
from dotenv import load_dotenv

load_dotenv()


def get_database_config(prefix):
    config = {
        "host": os.getenv(f"{prefix}_DB_HOST"),
        "port": os.getenv(f"{prefix}_DB_PORT", "5432"),
        "database": os.getenv(f"{prefix}_DB_NAME"),
        "user": os.getenv(f"{prefix}_DB_USER"),
        "password": os.getenv(f"{prefix}_DB_PASSWORD"),
    }

    missing = [
        key for key, value in config.items()
        if not value
    ]

    if missing:
        raise ValueError(
            f"Missing {prefix} database settings: {missing}"
        )

    return config


SOURCE_DB = get_database_config("SOURCE")
WAREHOUSE_DB = get_database_config("WAREHOUSE")
