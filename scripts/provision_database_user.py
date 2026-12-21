import json
import secrets
import socket
from pathlib import Path

import boto3
import pymysql


REGION = "eu-west-2"
CLUSTER_ID = "cloudshop-tf-aurora"
APP_SECRET_ID = "cloudshop-tf-app-database-credentials"

DATABASE = "cloudshop"
APP_USERNAME = "cloudshop_app"

LOCAL_HOST = "127.0.0.1"
LOCAL_PORT = 13306

CA_CERT = Path.home() / ".ssh" / "rds-global-bundle.pem"


rds = boto3.client("rds", region_name=REGION)
secrets_manager = boto3.client(
    "secretsmanager",
    region_name=REGION
)


def connect_database(db_host, username, password):
    connection = pymysql.connect(
        host=db_host,
        user=username,
        password=password,
        database=DATABASE,
        ssl_ca=str(CA_CERT),
        ssl_verify_cert=True,
        ssl_verify_identity=True,
        connect_timeout=30,
        read_timeout=30,
        write_timeout=30,
        autocommit=True,
        defer_connect=True
    )

    tunnel_socket = socket.create_connection(
        (LOCAL_HOST, LOCAL_PORT),
        timeout=30
    )

    try:
        connection.connect(sock=tunnel_socket)
        return connection
    except Exception:
        tunnel_socket.close()
        raise


def main():
    admin_connection = None
    app_connection = None

    try:
        cluster = rds.describe_db_clusters(
            DBClusterIdentifier=CLUSTER_ID
        )["DBClusters"][0]

        db_host = cluster["Endpoint"]

        master_secret_arn = cluster[
            "MasterUserSecret"
        ]["SecretArn"]

        secret_response = secrets_manager.get_secret_value(
            SecretId=master_secret_arn
        )

        master_credentials = json.loads(
            secret_response["SecretString"]
        )

        print("Master credentials retrieved securely.")

        # Prevent accidental replacement of existing credentials.
        versions = secrets_manager.list_secret_version_ids(
            SecretId=APP_SECRET_ID
        )["Versions"]

        if versions:
            raise RuntimeError(
                "Application secret already has a version. "
                "Inspect existing provisioning before retrying."
            )

        admin_connection = connect_database(
            db_host,
            master_credentials["username"],
            master_credentials["password"]
        )

        print("Secure administrative database connection established.")

        with admin_connection.cursor() as cursor:
            cursor.execute("""
                SELECT id, amount, description, created_at
                FROM cloudshop.transactions
                LIMIT 0
            """)

            print("Transactions table verified.")

            cursor.execute("""
                SELECT User, Host
                FROM mysql.user
                WHERE User = %s
            """, (APP_USERNAME,))

            if cursor.fetchone():
                raise RuntimeError(
                    "Application database user already exists. "
                    "Inspect existing provisioning before retrying."
                )

            app_password = secrets.token_hex(32)

            cursor.execute("""
    CREATE USER 'cloudshop_app'@'%%'
    IDENTIFIED BY %s
    REQUIRE SSL
""", (app_password,))

            print("Dedicated application user created.")

            cursor.execute("""
                GRANT SELECT, INSERT, DELETE
                ON cloudshop.transactions
                TO 'cloudshop_app'@'%'
            """)

            print("Restricted database privileges granted.")

            cursor.execute("""
                SHOW GRANTS FOR 'cloudshop_app'@'%'
            """)

            print("\nAssigned privileges:")

            for grant in cursor.fetchall():
                print(grant[0])

        app_connection = connect_database(
            db_host,
            APP_USERNAME,
            app_password
        )

        with app_connection.cursor() as cursor:
            cursor.execute("SELECT CURRENT_USER()")
            print("\nAuthenticated as:", cursor.fetchone()[0])

            cursor.execute("""
                SHOW SESSION STATUS LIKE 'Ssl_cipher'
            """)

            tls_status = cursor.fetchone()

            if not tls_status or not tls_status[1]:
                raise RuntimeError("TLS encryption not verified.")

            print("TLS encryption verified.")

            cursor.execute("""
                SELECT id, amount, description, created_at
                FROM cloudshop.transactions
                LIMIT 0
            """)

            print("SELECT permission verified.")

            try:
                cursor.execute("""
                    UPDATE cloudshop.transactions
                    SET amount = amount
                    WHERE 1 = 0
                """)
            except pymysql.err.OperationalError as error:
                if error.args[0] != 1142:
                    raise

                print("UPDATE permission correctly denied.")
            else:
                raise RuntimeError(
                    "Unexpected UPDATE permission detected."
                )

        application_credentials = {
            "username": APP_USERNAME,
            "password": app_password,
            "engine": "mysql",
            "host": db_host,
            "port": 3306,
            "dbname": DATABASE
        }

        secrets_manager.put_secret_value(
            SecretId=APP_SECRET_ID,
            SecretString=json.dumps(application_credentials)
        )

        print("\nApplication credentials stored securely.")
        print("Database provisioning completed successfully.")

    except Exception as error:
        print(
            "Provisioning stopped. Error type:",
            type(error).__name__
        )

        if isinstance(error, pymysql.MySQLError):
            print("MySQL error code:", error.args[0])

        print(
            "Do not rerun blindly. "
            "Database user creation and secret storage "
            "may have completed partially."
        )

        raise SystemExit(1) from None

    finally:
        if app_connection is not None:
            app_connection.close()

        if admin_connection is not None:
            admin_connection.close()


if __name__ == "__main__":
    main()