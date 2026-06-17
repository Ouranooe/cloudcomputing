import os

from flask import Flask, jsonify, request
import redis
import requests

app = Flask(__name__)

REDIS_HOST = os.getenv("REDIS_HOST", "redis")
REDIS_PORT = int(os.getenv("REDIS_PORT", "6379"))
REDIS_PASSWORD = os.getenv("REDIS_PASSWORD") or None


def get_redis_client() -> redis.Redis:
    return redis.Redis(
        host=REDIS_HOST,
        port=REDIS_PORT,
        password=REDIS_PASSWORD,
        decode_responses=True,
    )


@app.get("/")
def index():
    return jsonify(
        {
            "message": "Cloud computing course design backend is running",
            "endpoints": ["/api/ping", "/api/redis/set", "/api/redis/get"],
        }
    )


@app.get("/api/ping")
def ping():
    return jsonify({"status": "ok"})


@app.get("/api/redis/set")
def set_redis_value():
    key = request.args.get("key", "testkey")
    value = request.args.get("value", "hello")

    client = get_redis_client()
    client.set(key, value)

    return jsonify({"key": key, "value": value})


@app.get("/api/redis/get")
def get_redis_value():
    key = request.args.get("key", "testkey")

    client = get_redis_client()
    value = client.get(key)

    return jsonify({"key": key, "value": value})


@app.get("/api/dependency-check")
def dependency_check():
    return jsonify(
        {
            "status": "ok",
            "requests_version": requests.__version__,
        }
    )


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
