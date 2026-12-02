import io

from flask import Blueprint, current_app, jsonify, request

from ..errors import ApiError
from ..extensions import scan_service
from ..services import downloads as downloads_service
from ..utils.hashing import sha256_of_bytes, sha256_of_file
from ..utils.security import require_auth

bp = Blueprint("scan", __name__, url_prefix="/scan")


@bp.post("/download")
@require_auth
def scan_download():
    """Escaneia um arquivo da pasta de downloads, pelo nome."""
    cfg = current_app.config
    filename = (request.get_json(silent=True) or {}).get("filename", "")
    target = downloads_service.resolve_safe(cfg["DOWNLOADS_DIR"], filename)
    size = target.stat().st_size
    if size > cfg["MAX_UPLOAD"]:
        raise ApiError("Arquivo grande demais para este app (limite 100 MB).", 413)
    sha = sha256_of_file(target)
    return jsonify(scan_service().lookup_or_submit(sha, target.name, lambda: target.open("rb"), size))


@bp.post("/upload")
@require_auth
def scan_upload():
    """Escaneia um arquivo enviado pelo navegador."""
    f = request.files.get("file")
    if not f:
        raise ApiError("Nenhum arquivo enviado.", 400)
    data = f.read()
    sha = sha256_of_bytes(data)
    return jsonify(scan_service().lookup_or_submit(sha, f.filename or "arquivo", lambda: io.BytesIO(data), len(data)))
