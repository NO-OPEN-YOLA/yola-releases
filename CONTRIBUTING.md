# Contribuyendo a YOLA

¡Gracias por contribuir! YOLA es un ecosistema de agentes de IA. Cada repo es una capa independiente.

## Cómo contribuir

1. **Fork** el repo
2. **Creá un branch** (`git checkout -b feat/mi-cambio`)
3. **Hacé tus cambios** (leé AGENTS.md para guía específica del repo)
4. **Probá** el workflow de CI localmente si aplica
5. **Commit** con mensaje claro (`feat:`, `fix:`, `docs:`)
6. **Push** y abrí un Pull Request

## Reglas

- Este repo NO contiene código fuente — es un "CDN de binarios" con CI de publicación.
- El workflow `release.yml` se dispara vía `workflow_dispatch` desde CI de repos privados.
- Los binarios NO se comitean — `dist/` está en `.gitignore`.
- Solo se publican artifacts de plataformas verificadas: Windows, Linux, macOS, Android ARM64.
- Mantené los cambios quirúrgicos. Un propósito por PR.

## Reportar bugs

Abrí un [issue](https://github.com/ROSALDEV-SAC/yola-releases/issues) con:
- Descripción del bug
- Plataforma y versión del binario afectado
- Link al release con problema

## Código de conducta

Sé respetuoso. YOLA es construida por una comunidad global.

> YOLA by Sayri · Lima, Perú
