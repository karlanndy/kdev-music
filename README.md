# K-DEV Music

Reproductor multimedia multiplataforma (**Android, iOS y Windows**) con arquitectura modular en **Flutter + `media_kit`** y servicio local de descargas **Node.js + `yt-dlp` + `ffmpeg`**.

## Características principales
- **Soporte universal de audio y video (`media_kit` / libmpv):** MP3, M4A, AAC, WAV, FLAC, OGG, OPUS, WMA, MP4, MKV, WEBM, MOV, AVI.
- **Estudio de Temas (3 temas oficiales persistentes, inspirados en K-DEV Studio):**
  1. **Perla Lunar (Claro):** Fondo lavanda/perla (`#F3F1FA`), cristal translúcido, ondas iridiscentes pastel, acento `#CFC4F7`.
  2. **Perla Lunar Oscura (Oscuro):** Fondo lila/noche profundo (`#161321`), tarjetas morado carbón (`#211C33`), destellos estelares y acento `#C4B5FD`.
  3. **Obsidiana Plateada (Negro con Plateado):** Fondo obsidiana puro (`#0B0B0D`), grafito metálico (`#16161A`), bordes y ondas plateadas (`#C0C4CC` / `#E5E7EB`).
- **Reproductor completo:** Vinilo giratorio con ondas animadas en modo Audio, cambio automático a reproductor de video integrado (con opción de alternar Audio/Video), Shuffle, Repeat (Off/Todo/Uno), Ecualizador de 5 bandas con presets, Velocidad (`0.75x`–`2x`), Temporizador de apagado automático, Cola y Detener.
- **Tu música (SQLite local):** Buscador en tiempo real, ordenamiento (Nombre, Recientes, Duración), filtros con contador (Biblioteca, Favoritos, Videos, Playlists con crear/renombrar/eliminar/añadir/quitar) e importación nativa de archivos.
- **Descargador de YouTube:** Vista previa real (miniatura, título y duración), conversión a MP3 (`128 / 192 / 320 kbps`), descarga de video MP4 (`720p / 480p / 360p`), progreso en tiempo real y guardado directo en Biblioteca y Playlist.

---

## Estructura del proyecto

```text
kdev_music/
├── backend/
│   ├── package.json        # API Express (puerto 4789)
│   └── server.js           # Endpoints /api/info, /api/download, /api/progress, /api/file
├── lib/
│   ├── main.dart
│   ├── models/             # media_item.dart, playlist_model.dart, equalizer_model.dart
│   ├── services/           # database_service.dart, player_service.dart, library_controller.dart, youtube_service.dart
│   ├── themes/             # kdev_theme.dart, lunar_painter.dart, theme_controller.dart
│   └── ui/
│       ├── screens/        # home_screen.dart, themes_studio_screen.dart
│       └── widgets/        # player_card.dart, vinyl_disc_widget.dart, library_section.dart, equalizer_sheet.dart, queue_sheet.dart, youtube_downloader_modal.dart
└── pubspec.yaml
```

---

## 1. Ejecutar el Backend Local de Descargas (`yt-dlp` + `ffmpeg`)

### Requisitos previos
1. **Node.js** 18+
2. **`yt-dlp`** instalado y en el `PATH`:
   - Windows (winget): `winget install yt-dlp.yt-dlp`
   - macOS (Homebrew): `brew install yt-dlp`
3. **`ffmpeg`** instalado y en el `PATH`:
   - Windows (winget): `winget install Gyan.FFmpeg`
   - macOS (Homebrew): `brew install ffmpeg`

### Iniciar el servidor
```bash
cd backend
npm install
npm start
```
El servidor quedará escuchando en `http://127.0.0.1:4789`.
> **Nota para Android/iOS en red local:** Si pruebas desde un teléfono físico, cambia `baseUrl` en `lib/services/youtube_service.dart` por la IP local de tu PC (ej. `http://192.168.1.50:4789`).

---

## 2. Configurar y compilar la app Flutter (Windows, Android e iOS)

Desde la raíz del proyecto (`kdev_music`):

```bash
# Generar carpetas nativas (android, ios, windows) si aún no existen
flutter create . --platforms=android,ios,windows

# Instalar dependencias
flutter pub get

# Generar iconos nativos (Android adaptive #0B0B0D, iOS AppIcon y Windows app.ico)
dart run flutter_launcher_icons
```

### Ejecutar / Compilar en Windows
```bash
flutter run -d windows
# Build de producción:
flutter build windows --release
```

### Ejecutar / Compilar en Android
```bash
flutter run -d android
# APK de producción:
flutter build apk --release
```

### Ejecutar / Compilar en iOS (requiere macOS + Xcode)
```bash
cd ios && pod install && cd ..
flutter run -d ios
# IPA de producción:
flutter build ipa --release
```
