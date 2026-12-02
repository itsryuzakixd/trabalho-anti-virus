import requests

from ..errors import VTError


class VirusTotalClient:
    """Wrapper fino sobre a API v3 do VirusTotal. Só conhece HTTP, não regras do app."""

    def __init__(self, api_key, base_url):
        self.api_key = api_key
        self.base_url = base_url

    def _request(self, method, path_or_url, timeout=30, **kwargs):
        if not self.api_key:
            raise VTError("VT_API_KEY não configurada no arquivo .env", 500)
        url = path_or_url if path_or_url.startswith("http") else self.base_url + path_or_url
        try:
            r = requests.request(method, url, headers={"x-apikey": self.api_key}, timeout=timeout, **kwargs)
        except requests.RequestException as exc:
            raise VTError(f"Falha de conexão com o VirusTotal: {exc}")
        if r.status_code == 429:
            raise VTError("Limite de requisições do VirusTotal atingido (plano gratuito: 4/min). Aguarde um pouco.", 429)
        if r.status_code in (401, 403):
            raise VTError("Chave de API inválida ou sem permissão.", 401)
        return r

    def get_file(self, sha256):
        """Devolve a resposta crua (200 = conhecido, 404 = desconhecido)."""
        return self._request("GET", f"/files/{sha256}")

    def get_upload_url(self):
        r = self._request("GET", "/files/upload_url")
        if r.status_code != 200:
            raise VTError("Não foi possível obter a URL de upload para arquivo grande.")
        return r.json()["data"]

    def upload_file(self, filename, fileobj, upload_url=None):
        url = upload_url or self.base_url + "/files"
        r = self._request("POST", url, files={"file": (filename, fileobj)}, timeout=300)
        if r.status_code != 200:
            raise VTError(f"Falha no upload ao VirusTotal ({r.status_code}).")
        return r.json()["data"]["id"]

    def get_analysis(self, analysis_id):
        r = self._request("GET", f"/analyses/{analysis_id}")
        if r.status_code != 200:
            raise VTError(f"VirusTotal respondeu {r.status_code}")
        return r.json()
