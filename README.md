# Scanner VirusTotal — Flask + SQLite + Flutter (web, Android e iOS)

Agora com **login, cadastro e recuperação de senha**. As contas ficam num banco **SQLite**
(`backend/instance/app.db`, criado sozinho na primeira execução). Todas as rotas de scan
exigem estar logado.

## Visual
Tema escuro em preto, branco e ciano/azul-escuro (`lib/core/theme.dart`). A logo (escudo com lupa e check)
é desenhada em código (`lib/views/widgets/app_logo.dart`); versões em arquivo estão em
`frontend/frontend_app/assets/` (`logo.svg` e `icon/*.png`). O `dart tool/setup_mobile.dart`
também aplica o ícone no Android/iOS.

## 1. Backend (Flask)

```bash
cd backend
python -m venv venv
# Windows: venv\Scripts\activate   |   Linux/Mac: source venv/bin/activate
pip install -r requirements.txt
python run.py            # http://0.0.0.0:5000
```

O `.env` já tem a sua `VT_API_KEY`. Opções (veja `.env.example`):

| Variável | Para quê |
|---|---|
| `HOST` | `0.0.0.0` deixa o celular acessar pelo Wi-Fi; `127.0.0.1` = só este PC |
| `DEV_SHOW_RESET_CODE` | `true` = o código de recuperação aparece na tela do app (**só para testes**) |
| `SMTP_*` | preencha para enviar o código por e-mail de verdade |

Sem SMTP, o código de recuperação também é impresso no terminal do Flask.

Teste: http://127.0.0.1:5000/api/health

### Rotas novas
`POST /api/auth/register` · `POST /api/auth/login` · `POST /api/auth/forgot-password` ·
`POST /api/auth/reset-password` · `GET /api/auth/me` · `POST /api/auth/logout`

Segurança: senhas com hash (werkzeug/scrypt), token de sessão guardado só como hash,
bloqueio de 10 min após 5 senhas erradas, código de recuperação de 6 dígitos que vale
15 min / 5 tentativas / uso único, e a recuperação nunca revela se um e-mail existe.

## 2. Frontend (Flutter)

### Web
```bash
cd frontend/frontend_app
flutter pub get
flutter run -d chrome
```

### Celular (Android / iOS)
O projeto só tinha a pasta `web`. Gere as pastas de celular **uma vez**:

```bash
cd frontend/frontend_app
dart tool/setup_mobile.dart      # flutter create + permissões de internet/HTTP + pub get
```

Depois:
```bash
flutter run -d <id-do-aparelho>  # veja os ids com: flutter devices
```

**Endereço do servidor no celular**
- Emulador Android: já funciona (usa `10.0.2.2:5000`).
- Celular de verdade: PC e celular no **mesmo Wi-Fi**, backend com `HOST=0.0.0.0`
  (liberar a porta 5000 no firewall do Windows se pedir), e na tela de login toque no
  ícone de rede (canto superior direito) e informe `IP-do-PC:5000`, ex.: `192.168.0.10:5000`.
- Alternativa fixa: `flutter run --dart-define=API_BASE=http://192.168.0.10:5000/api`

iOS só compila em Mac com Xcode.

## Observação
A lista "Downloads recentes" mostra a pasta Downloads do **computador onde o Flask roda**,
não a do celular. No celular, use "Escolher arquivo" para escanear arquivos do aparelho.
