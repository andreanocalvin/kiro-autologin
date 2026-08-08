

# Inicio de sesión automático de Kiro para 9router (CloakBrowser)

Herramienta automática para iniciar sesión en Kiro mediante Google SSO, capturar tokens y guardarlos en la base de datos SQLite de 9router.
Ingeniería inversa basada en 9router v0.4.71 + flujo de autenticación de Kiro.
Utiliza CloakBrowser: un Chromium sigiloso con parches a nivel de código fuente en C++ para la huella digital.

## Características

- **Sigilo de CloakBrowser** — Parches a nivel de código fuente en C++ (navigator.webdriver=false, plugins=5, UA real de Chrome, pasa Cloudflare/reCAPTCHA/FingerprintJS)
- **humanize=True** — Comportamiento de ratón, teclado y desplazamiento similar al humano
- Inicio de sesión automático con **Google SSO** (correo electrónico → contraseña → consentimiento, multilingüe)
- **Modo por lotes** — Iniciar sesión en varias cuentas a la vez desde un archivo
- **Procesamiento concurrente** — Varios navegadores ejecutándose simultáneamente (1-5)
- **Modo headless** — Navegador invisible para automatización rápida
- **Omitir existentes** — Omite automáticamente las cuentas que ya están en la BD de 9router
- **Gestor de consentimiento** — Maneja automáticamente todas las pantallas de consentimiento
- **Intercepción del protocolo kiro://** — Triple respaldo (inyección JS + escuchador de respuestas + sondeo de URL)
- **Bloqueo de red privada** — Bloquea el acceso a la red local (10.x, 192.168.x, etc.)
- **Modo interactivo** — Vista previa de cuentas + activar/desactivar headless + confirmar antes de ejecutar
- **Modo de prueba** — Simula sin guardar en la BD, imprime la carga útil JSON
- **PKCE + nonce** — Flujo de autenticación seguro (RFC 7636)

## Requisitos

| Requisito | Mínimo |
|-------------|---------|
| **Windows** | 10 / 11 |
| **Python** | 3.10+ |
| **9router** | v0.4.71+ (para guardar en la BD) |

## Inicio rápido

### 1. Instalación

```bash
# Clona o descarga este repositorio, luego:
cd kiro-autologin-cloak

# Instala dependencias automáticamente
setup.bat
```

O manual:

```bash
pip install -r requirements.txt
python -m cloakbrowser install
python -m playwright install-deps chromium
```

### 2. Uso

**Cuenta única:**
```bash
python kiro_autologin.py email@gmail.com:password123
```

**Por lotes desde archivo:**
```bash
python kiro_autologin.py --batch accounts.txt --headless
```

**Interactivo (doble clic en `run-batch.bat`):**

```
  ===================================================
     Kiro Auto-Login for 9router - Batch Mode
  ===================================================

  ---------------------------------------------------
    email1@gmail.com
    email2@gmail.com
    ...
  ---------------------------------------------------

  Headless mode? (browser invisible) [y/N]: y
  Concurrent browsers (1-5) [1]: 2

  +--------------------------------------+
  |  Accounts:   5
  |  Browser:    Headless
  |  Concurrent: 2
  |  Save to:    9router DB
  +--------------------------------------+

  Start login? [Y/n]:
```

## Estructura de archivos

```
kiro-autologin-cloak/
├── kiro_autologin.py       ← Script principal (CloakBrowser)
├── setup.bat               ← Instalador automático (binario CloakBrowser)
├── run-batch.bat           ← Lanzador interactivo por lotes (doble clic)
├── accounts.txt            ← Tus cuentas (¡no lo commitees!)
├── accounts.txt.example    ← Plantilla (seguro de commitear)
├── requirements.txt        ← Dependencias de Python
├── .gitignore
└── README.md
```

## Formato de accounts.txt

```
# Los comentarios comienzan con # (se omiten)
# Las líneas vacías también se omiten

email1@gmail.com:password1
email2@gmail.com:password2
email3@workspace.com:password3
```

## Opciones de CLI

```
usage: kiro_autologin.py [-h] [--batch FILE] [--headless]
                          [--concurrent N] [--test] [--debug]
                          [--interactive] [--no-skip-existing]
                          [accounts ...]

positional arguments:
  accounts              email:password pairs

options:
  -b, --batch FILE      Read accounts from file
  --headless            Run browser in headless mode
  -c, --concurrent N    Concurrent browser sessions (1-5, default: 1)
  -t, --test            Test mode (don't save to DB, print JSON)
  -d, --debug           Debug output
  -i, --interactive     Interactive prompts before running
  --no-skip-existing    Re-login even if account exists in 9router
```

## Características de seguridad

### Omitir cuentas existentes
De forma predeterminada, las cuentas que ya están en la BD de 9router **se omiten automáticamente**.
Use `--no-skip-existing` para forzar el reinicio de sesión (por ejemplo, si el token ha expirado).

### Modo de prueba
Bandera `--test`: ejecuta el inicio de sesión sin guardar en la BD. Imprime la carga útil JSON que se guardaría.
Útil para probar nuevas cuentas o verificar el formato de los datos.

### Bloqueo de red privada
Bloquea todas las solicitudes a IPs de red local/privada (10.x, 172.16-31.x, 192.168.x, localhost).
Previene los cuadros de diálogo de "acceso a red local" del navegador que bloquean la automatización.

## Cómo funciona

```
1. PKCE         → Generate code_verifier + code_challenge
2. Navigate     → Kiro social login URL (Google SSO)
3. Google SSO   → Auto-fill email + password + handle consent
4. Redirect     → Intercept kiro:// redirect (triple fallback)
5. Token        → Exchange auth code → accessToken + refreshToken
6. Save         → Upsert ke 9router SQLite DB
```

### Endpoints de autenticación de Kiro

| Endpoint | URL |
|----------|-----|
| **Login** | `https://prod.us-east-1.auth.desktop.kiro.dev/login` |
| **Token Exchange** | `POST .../oauth/token` |
| **Token Refresh** | `POST .../refreshToken` |
| **Redirect** | `kiro://kiro.kiroAgent/authenticate-success` |

### Esquema de la BD de 9router

Se guarda en la tabla `providerConnections`:
- `provider`: `kiro`
- `authType`: `oauth`
- `data` (JSON): accessToken, refreshToken, expiresAt, expiresIn, profileArn, authMethod

## CloakBrowser

Utiliza CloakBrowser (https://github.com/CloakHQ/cloakbrowser) como alternativa a Playwright:
- 58-59 parches de huella digital a nivel de código fuente en C++
- Pasa Cloudflare Turnstile, reCAPTCHA v3 (puntuación 0.9), FingerprintJS, BrowserScan
- humanize=True para ratón, teclado y desplazamiento similares a los humanos
- Binario almacenado en caché en `~/.cloakbrowser/`

## Solución de problemas

**Navegador bloqueado / tiempo de espera agotado:**
- Pruebe `--concurrent 1` (evitar límites de tasa)
- Asegúrese de que la conexión a Internet sea estable

**Google CAPTCHA / 2FA:**
- Use el navegador visible (sin `--headless`) para poder gestionarlo manualmente
- O desactive temporalmente el 2FA en la cuenta de Google

**Pantalla de consentimiento bloqueada:**
- El script gestiona automáticamente la mayoría de las pantallas de consentimiento
- Si aparece una nueva, envíe un informe de error con una captura de pantalla (usando la bandera `--debug`)

**El token no llega:**
- Asegúrese de que 9router esté ejecutándose (para guardar en la BD)
- Verifique el modo `--test` para validar la captura del token
- Asegúrese de que la versión de 9router sea >= 0.4.71

**Cuadro de diálogo del protocolo kiro://:**
- Ya se maneja automáticamente mediante inyección JS + banderas de Chrome
- Si aún aparece, asegúrese de que el binario de CloakBrowser esté actualizado

**El binario de CloakBrowser no se descargó:**
- Ejecute: `python -m cloakbrowser install`
- O se descargará automáticamente en la primera ejecución
- Verifique: `python -m cloakbrowser info`

## Licencia

MIT — úselo como desees.

## Descargo de responsabilidad

Esta herramienta es para uso personal. Utilícelo de manera responsable.
El autor no se hace responsable del mal uso de esta herramienta.
