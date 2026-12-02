from flask import Blueprint, g, jsonify, request

from ..db import get_db  # noqa: F401  (garante o registro do teardown)
from ..extensions import auth_service
from ..services.auth import public_user
from ..utils.security import require_auth

bp = Blueprint("auth", __name__, url_prefix="/auth")


def _json():
    return request.get_json(silent=True) or {}


@bp.post("/register")
def register():
    d = _json()
    return jsonify(auth_service().register(d.get("name"), d.get("email"), d.get("password"))), 201


@bp.post("/login")
def login():
    d = _json()
    return jsonify(auth_service().login(d.get("email"), d.get("password")))


@bp.post("/forgot-password")
def forgot_password():
    return jsonify(auth_service().request_reset(_json().get("email")))


@bp.post("/reset-password")
def reset_password():
    d = _json()
    return jsonify(auth_service().reset_password(d.get("email"), d.get("code"), d.get("password")))


@bp.get("/me")
@require_auth
def me():
    return jsonify({"user": public_user(g.user)})


@bp.post("/logout")
@require_auth
def logout():
    auth_service().logout(g.token)
    return jsonify({"ok": True})
