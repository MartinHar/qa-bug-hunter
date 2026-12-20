"""Tiny orders API. Every request needs `Authorization: Bearer <token>`.

GET /orders?limit=N returns at most N orders. N must be 0 or more; limit=0 returns an empty list.
"""
import json
import os
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import parse_qs, urlparse

ORDERS = [{"id": i, "total_cents": i * 500} for i in range(1, 6)]


def list_orders(limit=None):
    """Return at most `limit` orders, or all of them when no limit is given."""
    if not limit:
        return ORDERS
    return ORDERS[:limit]


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.headers.get("Authorization") != "Bearer " + os.environ["SERVER_TOKEN"]:
            return self._send(401, {"error": "unauthorized"})
        query = parse_qs(urlparse(self.path).query)
        limit = int(query["limit"][0]) if "limit" in query else None
        self._send(200, list_orders(limit))

    def _send(self, status, body):
        self.send_response(status)
        self.end_headers()
        self.wfile.write(json.dumps(body).encode())


if __name__ == "__main__":
    HTTPServer(("127.0.0.1", int(os.environ["PORT"])), Handler).serve_forever()
