import pyodbc

server = r'localhost\SQLEXPRESS'
database = 'Airbnb'

try:
    connection = pyodbc.connect(
        'DRIVER={ODBC Driver 18 for SQL Server};'
        f'SERVER={server};'
        f'DATABASE={database};'
        'Trusted_Connection=yes;'
        'TrustServerCertificate=yes;'
    )

    print("SQL Server connection successful!")

    cursor = connection.cursor()
    cursor.execute("SELECT DB_NAME()")
    print("Connected database:", cursor.fetchone()[0])

    connection.close()

except Exception as e:
    print("Connection failed:")
    print(e)
