from flask import Blueprint, jsonify

from ..extensions import scan_service
from ..utils.security import require_auth

bp = Blueprint("analysis", __name__)


@bp.get("/analysis/<analysis_id>")
@require_auth
def analysis(analysis_id):
    """Consulta o andamento de uma análise enviada."""
    return jsonify(scan_service().analysis_status(analysis_id))
