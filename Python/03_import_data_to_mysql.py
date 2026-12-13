import pandas as pd
import pymysql
from pathlib import Path
from getpass import getpass

print("\n========== SUPERSTORE MYSQL DATA IMPORT ==========\n")

# STEP 1: Locate the dataset
project_folder = Path(__file__).resolve().parent.parent

file_path = (
    project_folder
    / "Dataset"
    / "Cleaned"
    / "superstore_sales_cleaned.csv"
)

# STEP 2: Check whether the file exists
if not file_path.exists():
    raise FileNotFoundError(
        f"Dataset not found at: {file_path}"
    )

# STEP 3: Read the CSV dataset
df = pd.read_csv(file_path, encoding="cp1252")

print("Dataset loaded successfully!")
print("Total Rows:", len(df))
print("Total Columns:", len(df.columns))

print("\nColumn Names:")
print(df.columns.tolist())

# STEP 4: Get MySQL password
password = getpass("\nEnter your MySQL root password: ")

connection = None
cursor = None

try:

    # STEP 5: Connect to MySQL
    connection = pymysql.connect(
        host="localhost",
        user="root",
        password=password,
        database="superstore_db",
        charset="utf8mb4"
    )

    print("\nMySQL connection successful!")

    cursor = connection.cursor()

    # STEP 6: Define MySQL data types
    def get_mysql_type(dtype):

        if pd.api.types.is_integer_dtype(dtype):
            return "BIGINT"

        elif pd.api.types.is_float_dtype(dtype):
            return "DOUBLE"

        elif pd.api.types.is_bool_dtype(dtype):
            return "BOOLEAN"

        else:
            return "TEXT"

    # STEP 7: Prepare table columns
    columns = []

    for column, dtype in zip(df.columns, df.dtypes):

        column_name = str(column).replace("`", "``")

        sql_type = get_mysql_type(dtype)

        columns.append(
            f"`{column_name}` {sql_type}"
        )

    # STEP 8: Create destination table
    # Existing table will be replaced to prevent duplicate imports.

    cursor.execute(
        "DROP TABLE IF EXISTS superstore_sales"
    )

    create_table_query = f"""
    CREATE TABLE superstore_sales (
        {', '.join(columns)}
    )
    """

    cursor.execute(create_table_query)

    print("\nTable created successfully!")

    # STEP 9: Prepare insert query
    column_names = ", ".join(
        f"`{str(column).replace('`', '``')}`"
        for column in df.columns
    )

    placeholders = ", ".join(
        ["%s"] * len(df.columns)
    )

    insert_query = f"""
    INSERT INTO superstore_sales ({column_names})
    VALUES ({placeholders})
    """

    # STEP 10: Handle missing values
    data = df.astype(object).where(
        pd.notna(df),
        None
    )

    records = data.values.tolist()

    # STEP 11: Insert records in batches
    batch_size = 500

    for start in range(0, len(records), batch_size):

        batch = records[start:start + batch_size]

        cursor.executemany(
            insert_query,
            batch
        )

        connection.commit()

        imported = min(
            start + batch_size,
            len(records)
        )

        print(
            f"Imported {imported} / {len(records)} records"
        )

    # STEP 12: Verify imported records
    cursor.execute(
        "SELECT COUNT(*) FROM superstore_sales"
    )

    total_records = cursor.fetchone()[0]

    print("\n========== IMPORT SUMMARY ==========")

    print("Database: superstore_db")
    print("Table: superstore_sales")
    print("Total records imported:", total_records)
    print("Total columns:", len(df.columns))

    if total_records == len(df):

        print("\nSUCCESS: All records imported successfully!")

    else:

        print("\nWARNING: Imported record count does not match dataset!")

except Exception as error:

    if connection:
        connection.rollback()

    print("\nIMPORT FAILED!")
    print("Error:", error)

finally:

    if cursor:
        cursor.close()

    if connection:
        connection.close()

    print("\nMySQL connection closed.")