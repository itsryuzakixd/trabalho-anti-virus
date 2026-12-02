import re
import secrets
import smtplib
from datetime import datetime, timedelta, timezone
from email.message import EmailMessage
import hashlib

from flask import current_app
from werkzeug.security import check_password_hash, generate_password_hash

from ..db import get_db
from ..errors import ApiError

EMAIL_RE = re.compile(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")
ISO = "%Y-%m-%dT%H:%M:%SZ"

# Hash falso usado para gastar o mesmo tempo quando o e-mail não existe (evita enumerar usuários).
_DUMMY_HASH = generate_password_hash("senha-falsa-para-igualar-tempo")


def _now() -> datetime:
    return datetime.now(timezone.utc)


def _fmt(dt: datetime) -> str:
    return dt.strftime(ISO)


def _parse(s: str) -> datetime:
    return datetime.strptime(s, ISO).replace(tzinfo=timezone.utc)


def _sha(value: str) -> str:
    return hashlib.sha256(value.encode()).hexdigest()


def normalize_email(email) -> str:
    email = (email or "").strip().lower()
    if not EMAIL_RE.match(email) or len(email) > 254:
        raise ApiError("Informe um e-mail válido.", 400)
    return email


def validate_password(password) -> str:
    min_len = current_app.config["MIN_PASSWORD_LENGTH"]
    if not isinstance(password, str) or len(password) < min_len:
        raise ApiError(f"A senha deve ter pelo menos {min_len} caracteres.", 400)
    if len(password) > 128:
        raise ApiError("A senha é longa demais (máximo 128 caracteres).", 400)
    return password


def public_user(row) -> dict:
    return {"id": row["id"], "name": row["name"], "email": row["email"]}


class AuthService:
    # ---------- cadastro / login ----------
    def register(self, name, email, password):
        name = (name or "").strip()
        if len(name) < 2 or len(name) > 80:
            raise ApiError("Informe seu nome (2 a 80 caracteres).", 400)
        email = normalize_email(email)
        validate_password(password)

        db = get_db()
        if db.execute("SELECT 1 FROM users WHERE email = ?", (email,)).fetchone():
            raise ApiError("Já existe uma conta com este e-mail.", 409)
        cur = db.execute(
            "INSERT INTO users (name, email, password_hash) VALUES (?, ?, ?)",
            (name, email, generate_password_hash(password)),
        )
        db.commit()
        user = db.execute("SELECT * FROM users WHERE id = ?", (cur.lastrowid,)).fetchone()
        return {"token": self._create_session(user["id"]), "user": public_user(user)}

    def login(self, email, password):
        cfg = current_app.config
        email = normalize_email(email)
        db = get_db()
        user = db.execute("SELECT * FROM users WHERE email = ?", (email,)).fetchone()

        if user is None:
            check_password_hash(_DUMMY_HASH, password or "")
            raise ApiError("E-mail ou senha incorretos.", 401)

        if user["locked_until"] and _parse(user["locked_until"]) > _now():
            raise ApiError("Muitas tentativas incorretas. Tente novamente em alguns minutos.", 429)

        if not check_password_hash(user["password_hash"], password or ""):
            attempts = user["failed_attempts"] + 1
            locked_until = None
            if attempts >= cfg["MAX_FAILED_LOGINS"]:
                locked_until = _fmt(_now() + timedelta(minutes=cfg["LOCKOUT_MINUTES"]))
                attempts = 0
            db.execute(
                "UPDATE users SET failed_attempts = ?, locked_until = ? WHERE id = ?",
                (attempts, locked_until, user["id"]),
            )
            db.commit()
            raise ApiError("E-mail ou senha incorretos.", 401)

        db.execute("UPDATE users SET failed_attempts = 0, locked_until = NULL WHERE id = ?", (user["id"],))
        db.commit()
        return {"token": self._create_session(user["id"]), "user": public_user(user)}

    # ---------- sessão ----------
    def _create_session(self, user_id: int) -> str:
        token = secrets.token_urlsafe(32)
        expires = _now() + timedelta(days=current_app.config["SESSION_DAYS"])
        db = get_db()
        db.execute(
            "INSERT INTO sessions (user_id, token_hash, expires_at) VALUES (?, ?, ?)",
            (user_id, _sha(token), _fmt(expires)),
        )
        db.execute("DELETE FROM sessions WHERE expires_at < ?", (_fmt(_now()),))
        db.commit()
        return token

    def user_from_token(self, token):
        if not token:
            return None
        db = get_db()
        row = db.execute(
            """SELECT u.* FROM sessions s JOIN users u ON u.id = s.user_id
               WHERE s.token_hash = ? AND s.expires_at > ?""",
            (_sha(token), _fmt(_now())),
        ).fetchone()
        return row

    def logout(self, token):
        db = get_db()
        db.execute("DELETE FROM sessions WHERE token_hash = ?", (_sha(token),))
        db.commit()

    # ---------- recuperação de senha ----------
    def request_reset(self, email):
        """Sempre responde igual, exista o e-mail ou não (não revela quem tem conta)."""
        cfg = current_app.config
        email = normalize_email(email)
        db = get_db()
        user = db.execute("SELECT * FROM users WHERE email = ?", (email,)).fetchone()
        result = {"message": "Se o e-mail estiver cadastrado, enviamos um código de recuperação."}
        if user is None:
            return result

        code = f"{secrets.randbelow(1_000_000):06d}"
        db.execute("UPDATE password_resets SET used = 1 WHERE user_id = ? AND used = 0", (user["id"],))
        db.execute(
            "INSERT INTO password_resets (user_id, code_hash, expires_at) VALUES (?, ?, ?)",
            (user["id"], _sha(f"{user['id']}:{code}"), _fmt(_now() + timedelta(minutes=cfg["RESET_CODE_MINUTES"]))),
        )
        db.commit()

        self._deliver_code(user["email"], user["name"], code)
        if cfg["DEV_SHOW_RESET_CODE"]:
            result["dev_code"] = code   # APENAS para testes locais
        return result

    def reset_password(self, email, code, new_password):
        cfg = current_app.config
        email = normalize_email(email)
        validate_password(new_password)
        code = (code or "").strip()
        invalid = ApiError("Código inválido ou expirado.", 400)

        db = get_db()
        user = db.execute("SELECT * FROM users WHERE email = ?", (email,)).fetchone()
        if user is None:
            raise invalid
        reset = db.execute(
            "SELECT * FROM password_resets WHERE user_id = ? AND used = 0 ORDER BY id DESC LIMIT 1",
            (user["id"],),
        ).fetchone()
        if reset is None or _parse(reset["expires_at"]) < _now() or reset["attempts"] >= cfg["RESET_MAX_ATTEMPTS"]:
            raise invalid

        if not secrets.compare_digest(reset["code_hash"], _sha(f"{user['id']}:{code}")):
            db.execute("UPDATE password_resets SET attempts = attempts + 1 WHERE id = ?", (reset["id"],))
            db.commit()
            raise invalid

        db.execute("UPDATE password_resets SET used = 1 WHERE id = ?", (reset["id"],))
        db.execute(
            "UPDATE users SET password_hash = ?, failed_attempts = 0, locked_until = NULL WHERE id = ?",
            (generate_password_hash(new_password), user["id"]),
        )
        db.execute("DELETE FROM sessions WHERE user_id = ?", (user["id"],))  # derruba sessões antigas
        db.commit()
        return {"message": "Senha alterada com sucesso. Faça login com a nova senha."}

    def _deliver_code(self, to_email, name, code):
        cfg = current_app.config
        minutes = cfg["RESET_CODE_MINUTES"]
        if not cfg["SMTP_HOST"]:
            # Modo desenvolvimento: sem servidor de e-mail, mostra no terminal do Flask.
            print(f"\n[RECUPERAÇÃO DE SENHA] {to_email} -> código {code} (vale {minutes} min)\n", flush=True)
            return
        msg = EmailMessage()
        msg["Subject"] = "Código de recuperação de senha"
        msg["From"] = cfg["SMTP_FROM"]
        msg["To"] = to_email
        msg.set_content(
            f"Olá, {name}!\n\nSeu código de recuperação é: {code}\n"
            f"Ele vale por {minutes} minutos. Se não foi você, ignore este e-mail.\n"
        )
        try:
            with smtplib.SMTP(cfg["SMTP_HOST"], cfg["SMTP_PORT"], timeout=15) as smtp:
                smtp.starttls()
                if cfg["SMTP_USER"]:
                    smtp.login(cfg["SMTP_USER"], cfg["SMTP_PASSWORD"])
                smtp.send_message(msg)
        except (smtplib.SMTPException, OSError) as exc:
            current_app.logger.error("Falha ao enviar e-mail de recuperação: %s", exc)
            raise ApiError("Não foi possível enviar o e-mail agora. Tente novamente.", 502)
