
from src.db import get_source_engine, get_warehouse_engine
from src.extract import TABLES, extract_table
from src.load import load_table

def main():
    source_engine = get_source_engine()
    warehouse_engine = get_warehouse_engine()

    try:
        print("=" * 50)
        print("ONLINE RETAIL DATA PIPELINE")
        print("=" * 50)

        with warehouse_engine.begin() as connection:
            connection.exec_driver_sql(
                "CREATE SCHEMA IF NOT EXISTS staging"
            )

        for table in TABLES:
            print(f"\nExtracting {table}...")

            chunks = extract_table(
                source_engine,
                table,
                chunksize=1000
            )

            load_table(
                chunks,
                warehouse_engine,
                table
            )

        print("\nINITIAL FULL LOAD COMPLETED!")

    except Exception as error:
        print(f"\nPIPELINE FAILED: {error}")
        raise

    finally:
        source_engine.dispose()
        warehouse_engine.dispose()

if __name__ == "__main__":
    main()
