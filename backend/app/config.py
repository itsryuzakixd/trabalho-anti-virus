import os
from pathlib import Path

from dotenv import load_dotenv

BASE_DIR = Path(__file__).resolve().parent.parent
load_dotenv(BASE_DIR / ".env")


def _flag(name: str, default: bool = False) -> bool:
    return os.getenv(name, str(default)).strip().lower() in {"1", "true", "yes", "on"}


class Config:
    # --- VirusTotal ---
    VT_API_KEY = os.getenv("VT_API_KEY")
    VT_BASE = "https://www.virustotal.com/api/v3"
    DOWNLOADS_DIR = Path(os.getenv("DOWNLOADS_DIR", Path.home() / "Downloads")).resolve()
    IGNORED_EXT = {".crdownload", ".part", ".tmp", ".download", ".partial"}
    SMALL_LIMIT = 32 * 1024 * 1024   # acima disso o VT exige upload_url especial
    MAX_UPLOAD = 100 * 1024 * 1024   # limite escolhido para este app
    MAX_CONTENT_LENGTH = MAX_UPLOAD

    # --- Servidor ---
    HOST = os.getenv("HOST", "127.0.0.1")   # use 0.0.0.0 para o celular acessar pela rede local
    PORT = int(os.getenv("PORT", "5000"))

    # --- Banco de dados (SQLite) ---
    DATABASE = Path(os.getenv("DATABASE", BASE_DIR / "instance" / "app.db"))

    # --- Autenticação ---
    SESSION_DAYS = int(os.getenv("SESSION_DAYS", "30"))
    MIN_PASSWORD_LENGTH = 8
    MAX_FAILED_LOGINS = 5            # tentativas erradas antes de bloquear
    LOCKOUT_MINUTES = 10
    RESET_CODE_MINUTES = 15          # validade do código de recuperação
    RESET_MAX_ATTEMPTS = 5           # tentativas de digitar o código

    # --- Recuperação de senha ---
    # Sem SMTP configurado, o código aparece no terminal do Flask.
    # DEV_SHOW_RESET_CODE=true também devolve o código na resposta da API (SÓ PARA TESTES).
    DEV_SHOW_RESET_CODE = _flag("DEV_SHOW_RESET_CODE", False)
    SMTP_HOST = os.getenv("SMTP_HOST")
    SMTP_PORT = int(os.getenv("SMTP_PORT", "587"))
    SMTP_USER = os.getenv("SMTP_USER")
    SMTP_PASSWORD = os.getenv("SMTP_PASSWORD")
    SMTP_FROM = os.getenv("SMTP_FROM") or os.getenv("SMTP_USER")
