
import pandas as pd

from sqlalchemy import inspect, text
from src.db import get_source_engine, get_warehouse_engine


TABLE_PRIMARY_KEYS = {
    "categories": "category_id",
    "customers": "customer_id",
    "addresses": "address_id",
    "products": "product_id",
    "orders": "order_id",
    "order_items": "order_item_id",
    "payments": "payment_id",
}

CHUNK_SIZE = 1000


def create_watermark_table(connection):
    connection.execute(text("""
        CREATE TABLE IF NOT EXISTS staging.etl_watermarks (
            table_name VARCHAR(100) PRIMARY KEY,
            last_updated_at TIMESTAMP NULL,
            last_success_at TIMESTAMP NULL,
            rows_loaded BIGINT DEFAULT 0
        )
    """))


def ensure_primary_keys(engine):
    inspector = inspect(engine)

    with engine.begin() as connection:
        for table, primary_key in TABLE_PRIMARY_KEYS.items():

            existing = inspector.get_pk_constraint(
                table,
                schema="staging"
            )

            if existing.get("constrained_columns"):
                continue

            connection.execute(text(
                f'ALTER TABLE staging."{table}" '
                f'ADD PRIMARY KEY ("{primary_key}")'
            ))

            print(f"Primary key added: {table}.{primary_key}")


def get_watermark(connection, table):
    result = connection.execute(
        text("""
            SELECT last_updated_at
            FROM staging.etl_watermarks
            WHERE table_name = :table
        """),
        {"table": table}
    )

    return result.scalar_one_or_none()


def extract_incremental(source_connection, table, watermark):
    primary_key = TABLE_PRIMARY_KEYS[table]

    query = f'SELECT * FROM shop."{table}"'

    params = {}

    if watermark is not None:
        query += " WHERE updated_at >= :watermark"
        params["watermark"] = watermark

    query += f' ORDER BY updated_at, "{primary_key}"'

    return pd.read_sql_query(
        text(query),
        source_connection,
        params=params,
        chunksize=CHUNK_SIZE
    )


def upsert_chunk(connection, table, chunk):
    primary_key = TABLE_PRIMARY_KEYS[table]

    temp_table = f"tmp_{table}"

    quote = connection.dialect.identifier_preparer.quote

    quoted_table = quote(table)
    quoted_temp = quote(temp_table)
    quoted_pk = quote(primary_key)

    connection.execute(text(
        f"""
        CREATE TEMP TABLE {quoted_temp}
        (LIKE staging.{quoted_table} INCLUDING DEFAULTS)
        ON COMMIT DROP
        """
    ))

    chunk.to_sql(
        name=temp_table,
        con=connection,
        if_exists="append",
        index=False,
        chunksize=500
    )

    update_columns = [
        column for column in chunk.columns
        if column != primary_key
    ]

    assignments = ", ".join(
        f"{quote(column)} = EXCLUDED.{quote(column)}"
        for column in update_columns
    )

    connection.execute(text(
        f"""
        INSERT INTO staging.{quoted_table}
        SELECT * FROM pg_temp.{quoted_temp}
        ON CONFLICT ({quoted_pk})
        DO UPDATE SET {assignments}
        """
    ))


def process_table(source_engine, warehouse_engine, table):
    print(f"\nProcessing table: {table}")

    with warehouse_engine.connect() as connection:
        watermark = get_watermark(connection, table)

    if watermark:
        print(f"Previous watermark: {watermark}")
    else:
        print("No watermark found. Performing initial synchronization.")

    total_rows = 0
    latest_timestamp = watermark

    with source_engine.connect() as source_connection:

        chunks = extract_incremental(
            source_connection,
            table,
            watermark
        )

        for chunk in chunks:

            if chunk.empty:
                continue

            chunk_max = chunk["updated_at"].max()

            with warehouse_engine.begin() as connection:
                upsert_chunk(connection, table, chunk)

            if pd.notna(chunk_max):
                if (
                    latest_timestamp is None
                    or chunk_max > latest_timestamp
                ):
                    latest_timestamp = chunk_max

            total_rows += len(chunk)

            print(f"Processed {total_rows} records...")

    # Update watermark only after all chunks have loaded successfully.
    with warehouse_engine.begin() as connection:

        connection.execute(
            text("""
                INSERT INTO staging.etl_watermarks (
                    table_name,
                    last_updated_at,
                    last_success_at,
                    rows_loaded
                )
                VALUES (
                    :table,
                    :watermark,
                    CURRENT_TIMESTAMP,
                    :rows
                )
                ON CONFLICT (table_name)
                DO UPDATE SET
                    last_updated_at = EXCLUDED.last_updated_at,
                    last_success_at = EXCLUDED.last_success_at,
                    rows_loaded = EXCLUDED.rows_loaded
            """),
            {
                "table": table,
                "watermark": latest_timestamp,
                "rows": total_rows
            }
        )

    print(f"Successfully processed {total_rows} rows for {table}")


def main():
    source_engine = get_source_engine()
    warehouse_engine = get_warehouse_engine()

    try:
        with warehouse_engine.begin() as connection:
            create_watermark_table(connection)

        ensure_primary_keys(warehouse_engine)

        for table in TABLE_PRIMARY_KEYS:
            process_table(
                source_engine,
                warehouse_engine,
                table
            )

        print("\nINCREMENTAL PIPELINE COMPLETED!")

    finally:
        source_engine.dispose()
        warehouse_engine.dispose()


if __name__ == "__main__":
    main()
