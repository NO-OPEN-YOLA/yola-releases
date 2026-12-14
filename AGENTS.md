# AGENTS.md — yola-releases

Eres un agente de YOLA trabajando en este repositorio.

## Stack
- CI/CD: GitHub Actions (`workflow_dispatch`)
- Runtime: ubuntu-latest
- Distribución: GitHub Releases (artifacts multi-plataforma)
- Sin código fuente — solo CI + documentación

## Estructura
- `.github/workflows/release.yml` — Pipeline: descarga binarios de artifact URLs → crea GitHub Release
- `.gitignore` — Ignora `dist/` (binarios no se comitean)
- `README.md` — Documentación de arquitectura y consumo

## Cómo buildear
No tiene build. Se dispara manualmente o vía API:
```
gh workflow run release.yml -f version=v0.1.0 -f daemon_win=<URL> ...
```

## Cómo testear
No tiene tests. Verificar que el release creado tenga los assets correctos:
```
gh release view v0.1.0
```

## Reglas
- Este repo es una "CDN de binarios" — recibe artifacts y los publica, no compila nada
- Los binarios NUNCA se comitean (`dist/` está en `.gitignore`)
- El trigger es `workflow_dispatch` — inputs: version (obligatorio), daemon_win, daemon_linux, daemon_macos, daemon_android (URLs opcionales) + desktop (setup_url, setup_sig_url, msi_url, msi_sig_url + notes): con desktop genera `latest.json` (feed del autoupdate Tauri) y lo publica junto a los instaladores.
- `latest.json` SIEMPRE UTF-8 SIN BOM: el `serde_json` del updater rechaza el BOM UTF-8 y el aviso falla con "error decoding response body". En PowerShell 5.1 `Set-Content -Encoding UTF8` escribe BOM: usar `[System.IO.File]::WriteAllText` con `UTF8Encoding($false)` (lo hace `publish-update.ps1`, que además valida los bytes).
- Cada URL de input apunta a un artifact del CI del repo privado `yola-daemon`
- No modificar el nombre de los assets (`yola-daemon-<platform>`) — los consumidores dependen de ese naming

## Dónde tocar
- ¿Nueva plataforma? → `release.yml` (nuevo input + step de download)
- ¿Cambiar naming de assets? → `release.yml` (step "Upload Release Assets")
- ¿Fix del pipeline? → `release.yml`
