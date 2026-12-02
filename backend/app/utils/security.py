from functools import wraps

from flask import g, request

from ..errors import ApiError
from ..extensions import auth_service


def bearer_token():
    header = request.headers.get("Authorization", "")
    if header.lower().startswith("bearer "):
        return header[7:].strip()
    return None


def require_auth(view):
    """Exige 'Authorization: Bearer <token>' válido. Coloca o usuário em g.user."""

    @wraps(view)
    def wrapper(*args, **kwargs):
        token = bearer_token()
        user = auth_service().user_from_token(token)
        if user is None:
            raise ApiError("Sessão expirada. Faça login novamente.", 401)
        g.user = user
        g.token = token
        return view(*args, **kwargs)

    return wrapper
