<p align="center">
  <img src="https://raw.githubusercontent.com/YOLAbyYOLA/yola-web/main/yola-os/icon-1024.png" width="110" alt="YOLA"/>
  <br/>
  <sub><b>YOLA</b> â€” la entidad ya vive</sub>
</p>

---
# yola-releases

Repositorio pÃºblico central de distribuciÃ³n de binarios YOLA.

Los binarios del engine (yola-daemon) se compilan en repos privados y se publican aquÃ­ para que los frontends pÃºblicos (yola-desktop, yola-android, yola-server) los consuman automÃ¡ticamente.

## Binarios publicados

| Binario | Origen (privado) | Consumidores |
|---|---|---|
| `yola-daemon-win.exe` | yola-daemon CI | yola-desktop |
| `yola-daemon-linux` | yola-daemon CI | yola-server, yola-desktop |
| `yola-daemon-macos` | yola-daemon CI | yola-desktop |
| `yola-daemon-android-arm64` | yola-daemon CI | yola-android |

## Arquitectura

```
yola-daemon (PRIVADO) â†’ CI compila â†’ upload a yola-releases
                                          â†“
yola-desktop (PÃšBLICO) â†’ CI descarga â†’ empaqueta â†’ Release
yola-android (PÃšBLICO) â†’ CI descarga â†’ empaqueta â†’ APK
```

