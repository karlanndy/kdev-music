import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/library_controller.dart';
import '../../services/player_service.dart';
import '../../services/youtube_service.dart';
import '../../themes/kdev_theme.dart';

class YouTubeDownloaderModal extends StatefulWidget {
  const YouTubeDownloaderModal({super.key});

  @override
  State<YouTubeDownloaderModal> createState() => _YouTubeDownloaderModalState();
}

class _YouTubeDownloaderModalState extends State<YouTubeDownloaderModal> {
  static const _serverPrefKey = 'kdev_music_yt_server_url';

  final _urlController = TextEditingController();
  final _serverController = TextEditingController(text: 'http://127.0.0.1:4789');
  final _service = YouTubeService();
  bool _showServerConfig = false;

  YouTubeVideoInfo? _info;
  bool _analyzing = false;
  bool _downloading = false;
  double _progress = 0;
  String _stage = '';
  String? _error;

  String _mp3Bitrate = '192';
  String _mp4Resolution = '720';
  String? _selectedPlaylistId;

  @override
  void initState() {
    super.initState();
    _loadServerUrl();
  }

  Future<void> _loadServerUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_serverPrefKey);
    if (saved != null && saved.trim().isNotEmpty && mounted) {
      setState(() {
        _serverController.text = saved.trim();
        _service.baseUrl = saved.trim();
      });
    }
  }

  Future<void> _saveServerUrl(String value) async {
    final clean = value.trim().replaceAll(RegExp(r'/+$'), '');
    if (clean.isEmpty) return;
    _service.baseUrl = clean;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_serverPrefKey, clean);
  }

  @override
  void dispose() {
    _urlController.dispose();
    _serverController.dispose();
    super.dispose();
  }

  String _formatSeconds(int sec) {
    final m = sec ~/ 60;
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null && data!.text!.trim().isNotEmpty) {
      _urlController.text = data.text!.trim();
      await _analyze();
    }
  }

  Future<void> _analyze() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;
    setState(() {
      _analyzing = true;
      _error = null;
      _info = null;
    });
    try {
      final info = await _service.fetchInfo(url);
      if (mounted) setState(() => _info = info);
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _analyzing = false);
    }
  }

  Future<void> _startDownload({required String format, required String quality}) async {
    final info = _info;
    if (info == null || _downloading) return;
    setState(() {
      _downloading = true;
      _progress = 0;
      _stage = 'Iniciando...';
      _error = null;
    });

    await for (final update in _service.download(
      info: info,
      format: format,
      quality: quality,
    )) {
      if (!mounted) return;
      setState(() {
        _progress = update.progress;
        _stage = update.stage;
        if (update.status == 'error') {
          _error = update.error;
          _downloading = false;
        }
      });

      if (update.status == 'completed' && update.localPath != null) {
        final item = await LibraryController.instance.addDownloadedMedia(
          title: info.title,
          path: update.localPath!,
          format: format.toUpperCase(),
          isVideo: format == 'mp4',
          sourceLabel: format == 'mp4' ? '${quality}p · YouTube' : '${quality}kbps · YouTube',
          durationMs: info.durationSeconds * 1000,
          thumbnailUrl: info.thumbnail,
          playlistId: _selectedPlaylistId,
        );
        if (!mounted) return;
        setState(() => _downloading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Guardado en tu biblioteca: ${item.title}'),
            action: SnackBarAction(
              label: 'Reproducir',
              onPressed: () => PlayerService.instance.playItem(item),
            ),
          ),
        );
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = KDevThemeTokens.of(context);
    final playlists = LibraryController.instance.playlists;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          6,
          20,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.download_for_offline_rounded, color: tokens.accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Pegar URL → MP3 / MP4',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Configurar IP del servidor PC (Wi-Fi)',
                    icon: Icon(
                      Icons.settings_ethernet_rounded,
                      color: _showServerConfig ? tokens.accent : tokens.textMuted,
                    ),
                    onPressed: () =>
                        setState(() => _showServerConfig = !_showServerConfig),
                  ),
                ],
              ),
              if (_showServerConfig) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: _serverController,
                  decoration: InputDecoration(
                    labelText: 'Servidor PC (ej. http://192.168.1.50:4789)',
                    prefixIcon: const Icon(Icons.wifi_rounded),
                    filled: true,
                    fillColor: tokens.background.withValues(alpha: 0.5),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onChanged: _saveServerUrl,
                ),
              ],
              const SizedBox(height: 14),

              // Campo de URL + Botón Pegar + Analizar
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _urlController,
                      decoration: InputDecoration(
                        hintText: 'https://www.youtube.com/watch?v=...',
                        filled: true,
                        fillColor: tokens.background.withValues(alpha: 0.5),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: tokens.cardBorder),
                        ),
                      ),
                      onSubmitted: (_) => _analyze(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: _downloading ? null : _pasteFromClipboard,
                    icon: const Icon(Icons.content_paste_rounded, size: 18),
                    label: const Text('Pegar'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: (_analyzing || _downloading) ? null : _analyze,
                  icon: _analyzing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.search_rounded),
                  label: Text(_analyzing ? 'Analizando enlace...' : 'Analizar / Descargar'),
                ),
              ),

              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: Colors.redAccent.withValues(alpha: 0.14),
                    border: Border.all(color: Colors.redAccent.withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(fontSize: 12.5),
                  ),
                ),
              ],

              // Tarjeta de vista previa real (miniatura, título, duración)
              if (_info != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: tokens.surfaceDecoration(radius: 20),
                  child: Row(
                    children: [
                      if (_info!.thumbnail.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            _info!.thumbnail,
                            width: 96,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const SizedBox(
                              width: 96,
                              height: 60,
                              child: Icon(Icons.ondemand_video_rounded),
                            ),
                          ),
                        ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _info!.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_info!.uploader} · ${_formatSeconds(_info!.durationSeconds)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: tokens.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Selector opcional de Playlist destino
                if (playlists.isNotEmpty) ...[
                  DropdownButtonFormField<String?>(
                    initialValue: _selectedPlaylistId,
                    decoration: InputDecoration(
                      labelText: 'Guardar también en playlist (opcional)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Solo en Biblioteca'),
                      ),
                      for (final pl in playlists)
                        DropdownMenuItem<String?>(
                          value: pl.id,
                          child: Text(pl.name),
                        ),
                    ],
                    onChanged: _downloading
                        ? null
                        : (v) => setState(() => _selectedPlaylistId = v),
                  ),
                  const SizedBox(height: 14),
                ],

                // Modo 1: Convertir a MP3 (128 / 192 / 320 kbps)
                Row(
                  children: [
                    DropdownButton<String>(
                      value: _mp3Bitrate,
                      items: const [
                        DropdownMenuItem(value: '128', child: Text('128 kbps')),
                        DropdownMenuItem(value: '192', child: Text('192 kbps')),
                        DropdownMenuItem(value: '320', child: Text('320 kbps')),
                      ],
                      onChanged: _downloading
                          ? null
                          : (v) => setState(() => _mp3Bitrate = v ?? '192'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _downloading
                            ? null
                            : () => _startDownload(
                                  format: 'mp3',
                                  quality: _mp3Bitrate,
                                ),
                        icon: const Icon(Icons.audiotrack_rounded),
                        label: const Text('Convertir a MP3'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF16A34A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Modo 2: Descargar Video MP4 (720p / 480p / 360p)
                Row(
                  children: [
                    DropdownButton<String>(
                      value: _mp4Resolution,
                      items: const [
                        DropdownMenuItem(value: '720', child: Text('MP4 720p')),
                        DropdownMenuItem(value: '480', child: Text('MP4 480p')),
                        DropdownMenuItem(value: '360', child: Text('MP4 360p')),
                      ],
                      onChanged: _downloading
                          ? null
                          : (v) => setState(() => _mp4Resolution = v ?? '720'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _downloading
                            ? null
                            : () => _startDownload(
                                  format: 'mp4',
                                  quality: _mp4Resolution,
                                ),
                        icon: const Icon(Icons.videocam_rounded),
                        label: const Text('Descargar Video MP4'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: tokens.accent,
                          foregroundColor: tokens.onAccent,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              // Progreso en tiempo real
              if (_downloading) ...[
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: (_progress / 100).clamp(0.0, 1.0),
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(height: 6),
                Text(
                  '$_stage (${_progress.toStringAsFixed(0)}%)',
                  style: TextStyle(fontSize: 12.5, color: tokens.textMuted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
