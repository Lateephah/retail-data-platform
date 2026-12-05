
def load_table(chunks, warehouse_engine, table_name):
    first_chunk = True
    total_rows = 0

    for chunk in chunks:
        chunk.to_sql(
            name=table_name,
            con=warehouse_engine,
            schema="staging",
            if_exists="replace" if first_chunk else "append",
            index=False,
            chunksize=500
        )

        total_rows += len(chunk)
        first_chunk = False

    print(f"{table_name}: {total_rows} rows loaded")
    return total_rows
