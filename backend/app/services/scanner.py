from ..errors import VTError
from .virustotal import VirusTotalClient


def report_link(sha256):
    return f"https://www.virustotal.com/gui/file/{sha256}"


class ScanService:
    """Regras de negócio: consulta pelo hash e, se desconhecido, envia para análise."""

    def __init__(self, vt: VirusTotalClient, small_limit: int):
        self.vt = vt
        self.small_limit = small_limit

    def lookup_or_submit(self, sha256, filename, open_fn, size):
        r = self.vt.get_file(sha256)
        if r.status_code == 200:
            attrs = r.json()["data"]["attributes"]
            return {
                "status": "done",
                "sha256": sha256,
                "stats": attrs.get("last_analysis_stats", {}),
                "link": report_link(sha256),
                "submitted": False,
            }
        if r.status_code != 404:
            raise VTError(f"VirusTotal respondeu {r.status_code}")

        # Arquivo desconhecido -> upload
        upload_url = self.vt.get_upload_url() if size > self.small_limit else None
        with open_fn() as f:
            analysis_id = self.vt.upload_file(filename, f, upload_url)
        return {
            "status": "queued",
            "sha256": sha256,
            "analysis_id": analysis_id,
            "link": report_link(sha256),
            "submitted": True,
        }

    def analysis_status(self, analysis_id):
        body = self.vt.get_analysis(analysis_id)
        attrs = body["data"]["attributes"]
        sha = body.get("meta", {}).get("file_info", {}).get("sha256")
        out = {"status": "done" if attrs.get("status") == "completed" else "queued"}
        if out["status"] == "done":
            out["stats"] = attrs.get("stats", {})
            out["sha256"] = sha
            out["link"] = report_link(sha) if sha else None
        return out
