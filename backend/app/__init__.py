from flask import Flask
from flask_cors import CORS

from .config import Config
from .db import init_db
from .errors import register_error_handlers
from .routes import register_blueprints
from .services.auth import AuthService
from .services.scanner import ScanService
from .services.virustotal import VirusTotalClient


def create_app(config_object=Config):
    app = Flask(__name__)
    app.config.from_object(config_object)
    CORS(app)  # libera o Flutter web (outra porta) a chamar a API

    init_db(app)

    vt = VirusTotalClient(app.config["VT_API_KEY"], app.config["VT_BASE"])
    app.extensions["scan_service"] = ScanService(vt, app.config["SMALL_LIMIT"])
    app.extensions["auth_service"] = AuthService()

    register_error_handlers(app)
    register_blueprints(app)
    return app
