
from sqlalchemy import inspect, text
from src.db import get_source_engine


def explore_database():
    engine = get_source_engine()

    try:
        inspector = inspect(engine)

        # Discover tables in the source schema
        tables = inspector.get_table_names(schema="shop")

        print("\n" + "=" * 60)
        print("ONLINE RETAIL SOURCE DATABASE EXPLORATION")
        print("=" * 60)

        print(f"\nTotal tables discovered: {len(tables)}")
        print(f"Tables: {tables}")

        for table in tables:
            print("\n" + "-" * 60)
            print(f"TABLE: shop.{table}")
            print("-" * 60)

            # Safely quote table and schema identifiers
            preparer = engine.dialect.identifier_preparer
            schema_name = preparer.quote("shop")
            table_name = preparer.quote(table)

            # Count records
            with engine.connect() as connection:
                query = text(
                    f"SELECT COUNT(*) FROM {schema_name}.{table_name}"
                )
                row_count = connection.execute(query).scalar()

            print(f"Total records: {row_count}")

            # Get column information
            columns = inspector.get_columns(
                table,
                schema="shop"
            )

            print("\nCOLUMNS:")

            for column in columns:
                nullable = "YES" if column["nullable"] else "NO"

                print(
                    f"  {column['name']:<25}"
                    f"Type: {str(column['type']):<20}"
                    f"Nullable: {nullable}"
                )

            # Get primary key
            pk = inspector.get_pk_constraint(
                table,
                schema="shop"
            )

            print(f"\nPrimary key: {pk.get('constrained_columns')}")

        print("\n" + "=" * 60)
        print("DATABASE EXPLORATION COMPLETED")
        print("=" * 60)

    finally:
        engine.dispose()


if __name__ == "__main__":
    explore_database()
