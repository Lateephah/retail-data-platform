import pandas as pd
from sqlalchemy import text

TABLES = [
    "categories",
    "customers",
    "addresses",
    "products",
    "orders",
    "order_items",
    "payments",
]

def extract_table(source_engine, table_name, chunksize=1000):
    query = text(
        f'SELECT * FROM shop."{table_name}"'
    )

    with source_engine.connect() as connection:
        chunks = pd.read_sql_query(
            query,
            connection,
            chunksize=chunksize
        )

        for chunk in chunks:
            yield chunk
