
from sqlalchemy import create_engine, URL, text
from src.config import SOURCE_DB, WAREHOUSE_DB


def get_engine(config, require_ssl=False):
    url = URL.create(
        drivername="postgresql+psycopg2",
        username=config["user"],
        password=config["password"],
        host=config["host"],
        port=int(config["port"]),
        database=config["database"],
    )

    connect_args = (
        {"sslmode": "require"}
        if require_ssl
        else {"sslmode": "disable"}
    )

    return create_engine(
        url,
        pool_pre_ping=True,
        connect_args=connect_args
    )


def get_source_engine():
    return get_engine(SOURCE_DB, require_ssl=True)


def get_warehouse_engine():
    return get_engine(WAREHOUSE_DB)


def test_connection(engine):
    with engine.connect() as connection:
        result = connection.execute(text("SELECT 1"))
        return result.scalar() == 1
