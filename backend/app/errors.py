from flask import jsonify
from werkzeug.exceptions import HTTPException


class ApiError(Exception):
    """Erro com mensagem e status HTTP, devolvido como JSON {"error": ...}."""

    def __init__(self, message, status=500):
        super().__init__(message)
        self.message = message
        self.status = status


class VTError(ApiError):
    """Falhas na comunicação com o VirusTotal (502 por padrão)."""

    def __init__(self, message, status=502):
        super().__init__(message, status)


def register_error_handlers(app):
    @app.errorhandler(ApiError)
    def handle_api_error(e):
        return jsonify({"error": e.message}), e.status

    @app.errorhandler(HTTPException)
    def handle_http_error(e):
        # Sempre JSON (o Flutter espera {"error": ...}), inclusive 404/405/413.
        msg = "Arquivo grande demais." if e.code == 413 else e.description
        return jsonify({"error": msg}), e.code
