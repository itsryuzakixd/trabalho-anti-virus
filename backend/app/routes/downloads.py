from flask import Blueprint, current_app, jsonify, request

from ..services import downloads as downloads_service
from ..utils.security import require_auth

bp = Blueprint("downloads", __name__)


@bp.get("/downloads")
@require_auth
def list_downloads():
    minutes = request.args.get("minutes", default=60, type=int)
    cfg = current_app.config
    return jsonify(downloads_service.list_recent(cfg["DOWNLOADS_DIR"], minutes, cfg["IGNORED_EXT"]))
