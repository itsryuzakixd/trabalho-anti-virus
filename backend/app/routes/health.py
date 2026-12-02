from flask import Blueprint, current_app, jsonify

bp = Blueprint("health", __name__)


@bp.get("/health")
def health():
    cfg = current_app.config
    return jsonify({"ok": True, "key_configured": bool(cfg["VT_API_KEY"]), "downloads_dir": str(cfg["DOWNLOADS_DIR"])})
