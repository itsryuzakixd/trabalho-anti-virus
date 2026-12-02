import time
from pathlib import Path

from ..errors import ApiError


def list_recent(downloads_dir: Path, minutes: int, ignored_ext: set, limit: int = 50):
    """Arquivos modificados recentemente na pasta de downloads."""
    if not downloads_dir.is_dir():
        raise ApiError(f"Pasta de downloads não encontrada: {downloads_dir}", 404)
    cutoff = time.time() - minutes * 60
    items = []
    for p in downloads_dir.iterdir():
        if not p.is_file() or p.suffix.lower() in ignored_ext or p.name.startswith("."):
            continue
        st = p.stat()
        if st.st_mtime >= cutoff:
            items.append({"name": p.name, "size": st.st_size, "modified": st.st_mtime})
    items.sort(key=lambda i: i["modified"], reverse=True)
    return items[:limit]


def resolve_safe(downloads_dir: Path, filename: str) -> Path:
    """Resolve o nome dentro da pasta de downloads, impedindo path traversal (../../algo)."""
    target = (downloads_dir / filename).resolve()
    if target.parent != downloads_dir or not target.is_file():
        raise ApiError("Arquivo não encontrado na pasta de downloads.", 404)
    return target
