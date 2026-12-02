from flask import current_app


def scan_service():
    return current_app.extensions["scan_service"]


def auth_service():
    return current_app.extensions["auth_service"]
