# yola-releases

Repositorio público central de distribución de binarios YOLA.

Los binarios del engine (yola-daemon) se compilan en repos privados y se publican aquí para que los frontends públicos (yola-desktop, yola-android, yola-server) los consuman automáticamente.

## Binarios publicados

| Binario | Origen (privado) | Consumidores |
|---|---|---|
| `yola-daemon-win.exe` | yola-daemon CI | yola-desktop |
| `yola-daemon-linux` | yola-daemon CI | yola-server, yola-desktop |
| `yola-daemon-macos` | yola-daemon CI | yola-desktop |
| `yola-daemon-android-arm64` | yola-daemon CI | yola-android |

## Arquitectura

```
yola-daemon (PRIVADO) → CI compila → upload a yola-releases
                                          ↓
yola-desktop (PÚBLICO) → CI descarga → empaqueta → Release
yola-android (PÚBLICO) → CI descarga → empaqueta → APK
```
