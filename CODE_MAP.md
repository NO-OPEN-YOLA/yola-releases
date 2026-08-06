# CODE_MAP — yola-releases

Repositorio público de distribución de binarios YOLA. Actúa como "CDN de binarios" para el ecosistema YOLA: recibe artifacts compilados desde repos privados y los publica como GitHub Releases.

---

## 1. Propósito

Centralizar la distribución de binarios del engine (`yola-daemon`) para que los frontends públicos (`yola-desktop`, `yola-android`, `yola-server`) los descarguen automáticamente en sus pipelines de CI/CD sin necesidad de acceso a los repos privados de compilación.

---

## 2. Archivos

```
yola-releases/
├── .github/
│   └── workflows/
│       └── release.yml         ← GitHub Actions: workflow_dispatch
├── .gitignore                  ← ignora dist/
├── README.md                   ← documentación de arquitectura
└── .git/
```

**Nota**: Este repo no contiene código fuente. Solo la CI de publicación y documentación. El directorio `dist/` está en `.gitignore` porque los binarios se descargan y publican en tiempo de CI, no se comitean.

---

## 3. CI: release.yml

### Trigger

```yaml
on:
  workflow_dispatch:
    inputs:
      version:        # obligatorio — tag de versión (ej: v0.1.0)
      daemon_win:     # opcional — URL del binario Windows
      daemon_linux:   # opcional — URL del binario Linux
      daemon_macos:   # opcional — URL del binario macOS
      daemon_android: # opcional — URL del binario Android ARM64
```

- **Tipo**: `workflow_dispatch` (manual o disparado vía API desde otro workflow).
- **Parámetros**: Un input por plataforma. Cada uno es una URL a un artifact de CI del repo privado `yola-daemon`. Solo `version` es obligatorio.
- **Flujo típico**: `yola-daemon` CI compila → obtiene URL de artifact → dispara este workflow vía GitHub API con las URLs.

### Jobs

Solo un job: `release` en `ubuntu-latest` con permiso `contents: write`.

### Steps

| Paso | Condición | Acción |
|---|---|---|
| `actions/checkout@v4` | Siempre | Clona el repo |
| Download Windows | `daemon_win != ''` | `curl -L <url> -o dist/yola-daemon-win.exe` |
| Download Linux | `daemon_linux != ''` | `curl -L <url> -o dist/yola-daemon-linux` |
| Download macOS | `daemon_macos != ''` | `curl -L <url> -o dist/yola-daemon-macos` |
| Download Android | `daemon_android != ''` | `curl -L <url> -o dist/yola-daemon-android-arm64` |
| UPX compress | Siempre (best-effort) | `upx --best --lzma` sobre cada binario en `dist/`. Si falla (binario no compatible), se ignora con `\|\| true`. |
| Create GitHub Release | Siempre | `softprops/action-gh-release@v2` |

### Release final

```yaml
- uses: softprops/action-gh-release@v2
  with:
    tag_name: ${{ inputs.version }}
    name: "YOLA ${{ inputs.version }}"
    body: "Binarios del daemon YOLA. Compilados desde repos privados."
    files: dist/*
    draft: false
    prerelease: false
```

| Campo | Valor |
|---|---|
| `tag_name` | `${{ inputs.version }}` (ej: `v0.1.0`) |
| `draft` | `false` — se publica inmediatamente |
| `prerelease` | `false` — es release estable |
| `files` | `dist/*` — todos los binarios descargados y comprimidos |

---

## 4. Binarios publicados

| Archivo | Plataforma | Arquitectura |
|---|---|---|
| `yola-daemon-win.exe` | Windows | x86_64 |
| `yola-daemon-linux` | Linux | x86_64 |
| `yola-daemon-macos` | macOS | x86_64 / ARM64 (universal) |
| `yola-daemon-android-arm64` | Android | ARM64 (aarch64) |

**Nota**: Los binarios se compilan con `--no-default-features --features client` (mismo perfil que yola-server: sin browser, sin TTS, sin voice, sin GUI).

---

## 5. Flujo de publicación

```
┌──────────────────────────────────────────────────────────────┐
│  REPO PRIVADO: yola-daemon                                   │
│                                                              │
│  CI (push a main / tag):                                     │
│    1. cargo build --release para win/linux/macos/android     │
│    2. Upload artifacts (GitHub Actions artifacts)            │
│    3. Obtener URLs de descarga de artifacts                  │
│    4. Disparar workflow_dispatch en yola-releases:           │
│       POST /repos/SayriKey/yola-releases/actions/workflows/  │
│            release.yml/dispatches                            │
│       body: {                                                │
│         "ref": "main",                                       │
│         "inputs": {                                          │
│           "version": "v0.2.1",                               │
│           "daemon_win": "https://...",                       │
│           "daemon_linux": "https://...",                     │
│           "daemon_macos": "https://...",                     │
│           "daemon_android": "https://..."                    │
│         }                                                    │
│       }                                                      │
│                                                              │
│  ↓                                                           │
│                                                              │
│  REPO PÚBLICO: yola-releases                                 │
│                                                              │
│  CI (workflow_dispatch):                                     │
│    1. Descarga binarios de las URLs (curl)                   │
│    2. Comprime con UPX (--best --lzma)                       │
│    3. Crea GitHub Release con tag = version                  │
│    4. Adjunta binarios como assets de la release             │
│                                                              │
│  ↓                                                           │
│                                                              │
│  CONSUMIDORES PÚBLICOS:                                      │
│                                                              │
│  yola-desktop CI:                                            │
│    curl -L https://github.com/SayriKey/yola-releases/        │
│         releases/download/v0.2.1/yola-daemon-win.exe         │
│    → empaqueta en el instalable de escritorio                │
│                                                              │
│  yola-android CI:                                            │
│    curl -L https://github.com/SayriKey/yola-releases/        │
│         releases/download/v0.2.1/yola-daemon-android-arm64   │
│    → empaqueta en el APK                                     │
│                                                              │
│  yola-server (manual deploy):                                │
│    curl -L https://github.com/SayriKey/yola-releases/        │
│         releases/download/v0.2.1/yola-daemon-linux           │
│    → despliega en NAS/RPi/VPS                                │
└──────────────────────────────────────────────────────────────┘
```

---

## 6. UPX Compression

- **Herramienta**: [UPX](https://upx.github.io/) — Ultimate Packer for eXecutables.
- **Flags**: `--best --lzma` (máxima compresión, algoritmo LZMA).
- **Best-effort**: `|| true` — si UPX no puede comprimir un binario (ej: formato no soportado, ya comprimido), no falla el workflow.
- **Beneficio**: Reduce el tamaño de los binarios Rust (~30-50% típicamente), acelerando descargas en CI de consumidores.

---

## 7. Relación con otros repos

| Repo | Relación |
|---|---|
| `yola-daemon` (privado) | **Origen**: compila y envía binarios |
| `yola-releases` (público) | **Este repo**: recibe, comprime, publica |
| `yola-desktop` (público) | **Consumidor**: descarga binarios para empaquetar |
| `yola-android` (público) | **Consumidor**: descarga binario Android ARM64 |
| `yola-server` (público) | **Consumidor**: documenta uso del binario Linux (aunque yola-server buildea desde fuente con Docker, puede usar binario precompilado) |
| `yola-ios` (público) | **No aplica**: iOS no ejecuta daemon local, no consume binarios |

---

## 8. Limitaciones y notas

| Ítem | Detalle |
|---|---|
| **Sin compilación propia** | Este repo no compila nada. Solo recibe, comprime y publica. La compilación ocurre en `yola-daemon`. |
| **workflow_dispatch** | No hay triggers automáticos (push, tag, schedule). Depende de que el CI de `yola-daemon` dispare el workflow vía API. |
| **Sin checksums** | No se generan SHA256 checksums de los binarios. Sería recomendable añadirlos para verificación de integridad. |
| **Sin versionado de releases** | No hay lógica de "latest" o canales (stable/beta/nightly). Cada release es un tag independiente. |
| **GitHub Release como CDN** | Las releases de GitHub tienen rate limits. Para consumo masivo, considerar un CDN o S3. |
| **dist/ en gitignore** | Los binarios nunca se comitean al repo. Solo existen durante la ejecución del workflow. |
