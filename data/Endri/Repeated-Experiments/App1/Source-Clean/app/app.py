import os
import psycopg2
from flask import Flask, jsonify

app = Flask(__name__)

@app.route("/")
def home():
    try:
        connection = psycopg2.connect(
            host=os.getenv("DB_HOST", "db"),
            database=os.getenv("DB_NAME", "sbomdb"),
            user=os.getenv("DB_USER", "admin"),
            password=os.getenv("DB_PASSWORD", "admin123")
        )

        cursor = connection.cursor()
        cursor.execute("SELECT version();")
        result = cursor.fetchone()

        cursor.close()
        connection.close()

        return jsonify({
            "application": "SBOM Demo Application",
            "database": "Connected",
            "postgresql_version": result[0]
        })

    except Exception as error:
        return jsonify({"error": str(error)}), 500

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
