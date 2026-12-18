# Guía de instalación en español

wwenx ejecuta WWE All Stars de Xbox 360 de forma nativa en Nintendo Switch mediante recompilación estática. **No se incluyen archivos del juego:** necesitas tu propia copia legítima de WWE All Stars para Xbox 360 (ID de título `54510866`) y la actualización Title Update 2.

## 1. Requisitos

- Nintendo Switch con firmware personalizado, como **Atmosphère**.
- Tu propia copia legítima del disco de **WWE All Stars para Xbox 360**.
- **Title Update 2** de WWE All Stars (`tu00000005_00000000`).
- Aproximadamente **6 GB** de espacio libre en la tarjeta SD.
- Homebrew Menu ejecutándose en modo título.

El overclock es opcional: wwenx funciona a **60 FPS estables** con las frecuencias de fábrica, tanto en modo dock como en portátil.

## 2. Descargar el paquete

1. Abre la página de la versión [v0.1.0](https://github.com/kabba536/WWE-ALL-STAR-S-Native-Port-Nintendo-Switch/releases/tag/v0.1.0).
2. Descarga `wwenx_0.1.0.zip`. El archivo `Source code` es solo para desarrolladores.
3. Descomprime el ZIP en la raíz de la tarjeta SD. Los archivos deben quedar así:

   ```text
   sdmc:/switch/wwenx/wwenx.nro
   sdmc:/switch/wwenx/wwenx.toml
   sdmc:/switch/wwenx/LEIA-ME.txt
   sdmc:/switch/wwenx/CREDITOS.txt
   ```

## 3. Copiar el juego y la actualización

1. Extrae tu propio disco de WWE All Stars y copia los archivos del juego en:

   ```text
   sdmc:/switch/wwenx/game_root/
   ```

   Debe contener `default.xex` y las carpetas del disco (por ejemplo `Game/` y `Splash/`).

2. Copia el Title Update 2 en:

   ```text
   sdmc:/switch/wwenx/update/
   ```

   Debe contener `default.xexp`, `Engine.xxx`, `Game.xxx`, `UI_*.xxx`, `Coalesced.*` y `PatchTOC.txt`. También puedes dejar `default.xexp` junto a `default.xex` dentro de `game_root/`; el port lo aplica al arrancar.

## 4. Iniciar el juego

1. Cierra el juego que tengas abierto y abre cualquier juego instalado de Nintendo Switch manteniendo pulsado **R** para entrar en el Homebrew Menu en modo título.
2. Selecciona **WWE All Stars**.
3. La primera vez que arranques se crea `wwenx.toml` si no existe.

> [!WARNING]
> No inicies wwenx desde el **Álbum**. El modo applet no dispone de memoria suficiente para el juego.

## 5. Actualizar desde otra versión

Sustituye solo `wwenx.nro` y `wwenx.toml` por los de la nueva versión. Las carpetas `game_root/` y `update/` se quedan como están.

## 6. Menú de opciones

Pulsa **L + R + CRUZ ARRIBA (D-PAD UP)** para abrir el menú de wwenx, donde puedes cambiar el idioma, la resolución, la resolución dinámica, el MSAA, el antialiasing, el brillo, el filtro de escalado y el mapa de botones.

## 7. Problemas

Si algo falla, abre un issue en GitHub e incluye la carpeta de logs:

```text
sdmc:/switch/wwenx/logs/
```

No subas archivos del juego, imágenes de disco, actualizaciones ni datos personales.
