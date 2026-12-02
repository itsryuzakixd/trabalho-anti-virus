from . import analysis, auth, downloads, health, scan


def register_blueprints(app):
    for module in (health, auth, downloads, scan, analysis):
        app.register_blueprint(module.bp, url_prefix="/api" + (module.bp.url_prefix or ""))
