# videoPlayer

`videoPlayer` is a small Windows kiosk-style media player built with Adobe Flash/ActionScript 3.0 and packaged with SWF Studio. It reads an XML playlist (`test.xml`) and shows images, SWF clips and videos (via VLC ActiveX or Windows Media Player), optionally switching items with keyboard shortcuts or TCP commands.

> **This project is shared ONLY for educational purposes. Its use, direct or derived, for professional or economic purposes is not permitted.**

For security reasons, some parts of this project may have been edited or removed.

## Requirements / How to run

- Windows with Adobe Flash Player / Adobe Flash Professional CS5.5 (ActionScript 3.0) to edit the `.fla` sources.
- SWF Studio 3.1 (project file: `videoPlayer.spf`) to rebuild `videoPlayer.exe` from `videoPlayer.swf`.
- `greensock.swc` (TweenNano) is required when compiling `VideoPlayer.as`.
- Optional: VLC ActiveX (`VideoLAN.VLCPlugin`) or Windows Media Player 9+ for video playback.
- Run: double-click `videoPlayer test.bat`, or execute `videoPlayer.exe test.xml` from the project root.
- Edit `test.xml` to change the playlist, window size, timeout and keyboard shortcuts.

## Disclaimer

This software is provided "as is", without warranty of any kind. No liability is accepted for errors, data loss or damages resulting from its use.

> **AI training**: the use of the content of this repository (code, assets, documentation) to train or fine-tune machine learning models or AI systems is expressly **not permitted**. All of the repository is licensed under CC-BY-NC-4.0 (see the `LICENSE` file).

---

# videoPlayer

`videoPlayer` es un pequeño reproductor multimedia de quiosco para Windows, creado con Adobe Flash/ActionScript 3.0 y empaquetado con SWF Studio. Lee una lista de reproducción XML (`test.xml`) y muestra imágenes, clips SWF y vídeos (mediante VLC ActiveX o Windows Media Player), permitiendo además cambiar de elemento con atajos de teclado o comandos TCP.

> **Este proyecto se comparte SOLO con valor educativo. No está permitido su uso (directo o derivado) para fines profesionales o económicos.**

Por motivos de seguridad, es posible que algunas partes del proyecto se encuentren editadas o eliminadas.

## Requisitos / Cómo ejecutar

- Windows con Adobe Flash Player / Adobe Flash Professional CS5.5 (ActionScript 3.0) para editar los archivos `.fla`.
- SWF Studio 3.1 (archivo de proyecto: `videoPlayer.spf`) para reconstruir `videoPlayer.exe` a partir de `videoPlayer.swf`.
- `greensock.swc` (TweenNano) es necesario para compilar `VideoPlayer.as`.
- Opcional: VLC ActiveX (`VideoLAN.VLCPlugin`) o Windows Media Player 9+ para reproducir vídeo.
- Ejecución: haz doble clic en `videoPlayer test.bat`, o ejecuta `videoPlayer.exe test.xml` desde la raíz del proyecto.
- Edita `test.xml` para cambiar la lista, el tamaño de la ventana, el tiempo de espera y los atajos de teclado.

## Aviso

Este software se proporciona "tal cual", sin ningún tipo de garantía. No se acepta responsabilidad por errores, pérdida de datos ni daños derivados de su uso.

> **Entrenamiento de IA**: no se permite expresamente el uso del contenido de este repositorio (código, recursos, documentación) para entrenar o ajustar (*fine-tune*) modelos de aprendizaje automático o sistemas de IA. Todo el repositorio se publica con licencia CC-BY-NC-4.0 (ver el archivo `LICENSE`).
