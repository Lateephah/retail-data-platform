from sqlalchemy import text
from src.db import (
    get_source_engine,
    get_warehouse_engine
)


def main():
    print("Testing database connections...\n")

    # Test source database
    try:
        source_engine = get_source_engine()

        with source_engine.connect() as connection:
            result = connection.execute(
                text("SELECT COUNT(*) FROM shop.customers")
            )
            customer_count = result.scalar()

        print("SOURCE DATABASE: Connected successfully!")
        print(f"Customers available: {customer_count}")

        source_engine.dispose()

    except Exception as error:
        print("SOURCE DATABASE: Connection failed!")
        print(error)

    # Test warehouse database
    try:
        warehouse_engine = get_warehouse_engine()

        with warehouse_engine.connect() as connection:
            connection.execute(text("SELECT 1"))

        print("\nWAREHOUSE DATABASE: Connected successfully!")

        warehouse_engine.dispose()

    except Exception as error:
        print("\nWAREHOUSE DATABASE: Connection failed!")
        print(error)


if __name__ == "__main__":
    main()
