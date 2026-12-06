from flask import Flask, jsonify
from sqlalchemy import create_engine, text
import requests
import pandas as pd
import os

app = Flask(__name__)

DB_HOST = os.getenv("DB_HOST", "db")
DB_NAME = os.getenv("DB_NAME", "sbomdb2")
DB_USER = os.getenv("DB_USER", "admin")
DB_PASSWORD = os.getenv("DB_PASSWORD", "admin123")

DATABASE_URL = f"postgresql+psycopg2://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:5432/{DB_NAME}"
engine = create_engine(DATABASE_URL)

@app.route("/")
def home():
    return jsonify({
        "message": "SBOM Demo Application 2",
        "status": "running"
    })

@app.route("/database")
def database():
    with engine.connect() as connection:
        result = connection.execute(text("SELECT version()"))
        version = result.scalar()

    return jsonify({"database": version})

@app.route("/libraries")
def libraries():
    return jsonify({
        "pandas": pd.__version__,
        "requests": requests.__version__
    })

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
