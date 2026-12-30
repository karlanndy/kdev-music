import 'package:flutter/material.dart';
import '../../models/media_item.dart';
import '../../models/playlist_model.dart';
import '../../services/library_controller.dart';
import '../../services/player_service.dart';
import '../../themes/kdev_theme.dart';

enum _LibraryTab { biblioteca, favoritos, videos, playlists }

class LibrarySection extends StatefulWidget {
  const LibrarySection({
    super.key,
    required this.onOpenDownloader,
  });

  final VoidCallback onOpenDownloader;

  @override
  State<LibrarySection> createState() => _LibrarySectionState();
}

class _LibrarySectionState extends State<LibrarySection> {
  _LibraryTab _tab = _LibraryTab.biblioteca;
  String _search = '';
  String _sort = 'Nombre';
  PlaylistModel? _selectedPlaylist;

  List<MediaItem> _filtered(LibraryController lib) {
    final base = switch (_tab) {
      _LibraryTab.biblioteca => lib.items,
      _LibraryTab.favoritos => lib.favorites,
      _LibraryTab.videos => lib.videos,
      _LibraryTab.playlists => _selectedPlaylist != null
          ? lib.itemsForPlaylist(_selectedPlaylist!)
          : const <MediaItem>[],
    };

    final query = _search.trim().toLowerCase();
    final list = query.isEmpty
        ? List<MediaItem>.from(base)
        : base
            .where((e) =>
                e.title.toLowerCase().contains(query) ||
                e.format.toLowerCase().contains(query))
            .toList();

    list.sort((a, b) => switch (_sort) {
          'Recientes' => b.addedAtMs.compareTo(a.addedAtMs),
          'Duración' => b.durationMs.compareTo(a.durationMs),
          _ => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        });
    return list;
  }

  Future<void> _promptCreatePlaylist() async {
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nueva playlist'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nombre de la playlist'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Crear'),
          ),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      await LibraryController.instance.createPlaylist(name);
    }
  }

  Future<void> _promptRenamePlaylist(PlaylistModel pl) async {
    final ctrl = TextEditingController(text: pl.name);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Renombrar playlist'),
        content: TextField(controller: ctrl, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      await LibraryController.instance.renamePlaylist(pl.id, name);
    }
  }

  Future<void> _showAddToPlaylistDialog(MediaItem item) async {
    final playlists = LibraryController.instance.playlists;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Añadir a playlist'),
        content: playlists.isEmpty
            ? const Text('Aún no tienes playlists. Crea una en la pestaña Playlists.')
            : SizedBox(
                width: 320,
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final pl in playlists)
                      ListTile(
                        leading: const Icon(Icons.playlist_add_rounded),
                        title: Text(pl.name),
                        onTap: () async {
                          await LibraryController.instance
                              .addToPlaylist(pl.id, item.id);
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                      ),
                  ],
                ),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lib = LibraryController.instance;
    final player = PlayerService.instance;
    final tokens = KDevThemeTokens.of(context);

    return AnimatedBuilder(
      animation: Listenable.merge([lib, player]),
      builder: (context, _) {
        final tracks = _filtered(lib);
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: tokens.surfaceDecoration(radius: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Tu música',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Spacer(),
                  PopupMenuButton<String>(
                    tooltip: 'Ordenar por',
                    onSelected: (v) => setState(() => _sort = v),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'Nombre', child: Text('Nombre')),
                      PopupMenuItem(value: 'Recientes', child: Text('Recientes')),
                      PopupMenuItem(value: 'Duración', child: Text('Duración')),
                    ],
                    child: Chip(
                      avatar: const Icon(Icons.sort_rounded, size: 16),
                      label: Text(_sort),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Buscador en tiempo real
              TextField(
                onChanged: (v) => setState(() => _search = v),
                decoration: InputDecoration(
                  hintText: 'Buscar canciones, videos o formatos...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: tokens.background.withValues(alpha: 0.45),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: tokens.cardBorder),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
              const SizedBox(height: 12),

              // Pestañas de filtro con contador
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterTab(
                      label: 'Biblioteca (${lib.items.length})',
                      selected: _tab == _LibraryTab.biblioteca,
                      onTap: () => setState(() {
                        _tab = _LibraryTab.biblioteca;
                        _selectedPlaylist = null;
                      }),
                    ),
                    const SizedBox(width: 8),
                    _FilterTab(
                      label: 'Favoritos (${lib.favorites.length})',
                      selected: _tab == _LibraryTab.favoritos,
                      onTap: () => setState(() {
                        _tab = _LibraryTab.favoritos;
                        _selectedPlaylist = null;
                      }),
                    ),
                    const SizedBox(width: 8),
                    _FilterTab(
                      label: 'Videos (${lib.videos.length})',
                      selected: _tab == _LibraryTab.videos,
                      onTap: () => setState(() {
                        _tab = _LibraryTab.videos;
                        _selectedPlaylist = null;
                      }),
                    ),
                    const SizedBox(width: 8),
                    _FilterTab(
                      label: 'Playlists (${lib.playlists.length})',
                      selected: _tab == _LibraryTab.playlists,
                      onTap: () => setState(() => _tab = _LibraryTab.playlists),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Botón grande de importación
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final count = await lib.importFromDevice();
                    if (context.mounted && count > 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Se importaron $count archivo(s).'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.folder_open_rounded),
                  label: const Text(
                    'Importar audio o video (MP3, MP4, M4A, FLAC, MKV, etc.)',
                    overflow: TextOverflow.ellipsis,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tokens.accent,
                    foregroundColor: tokens.onAccent,
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Vista de Playlists o Lista de pistas
              if (_tab == _LibraryTab.playlists && _selectedPlaylist == null)
                Column(
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: _promptCreatePlaylist,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Crear playlist'),
                      ),
                    ),
                    if (lib.playlists.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Text(
                          'Crea tu primera playlist para organizar tu música y videos.',
                          style: TextStyle(color: tokens.textMuted),
                        ),
                      )
                    else
                      for (final pl in lib.playlists)
                        ListTile(
                          leading: Icon(Icons.queue_music_rounded,
                              color: tokens.accent),
                          title: Text(pl.name),
                          subtitle: Text('${pl.itemIds.length} elementos'),
                          onTap: () => setState(() => _selectedPlaylist = pl),
                          trailing: PopupMenuButton<String>(
                            onSelected: (action) {
                              if (action == 'rename') {
                                _promptRenamePlaylist(pl);
                              } else if (action == 'delete') {
                                lib.deletePlaylist(pl.id);
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                  value: 'rename', child: Text('Renombrar')),
                              PopupMenuItem(
                                  value: 'delete', child: Text('Eliminar')),
                            ],
                          ),
                        ),
                  ],
                )
              else ...[
                if (_tab == _LibraryTab.playlists && _selectedPlaylist != null)
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_rounded),
                        onPressed: () =>
                            setState(() => _selectedPlaylist = null),
                      ),
                      Text(
                        _selectedPlaylist!.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                if (tracks.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Center(
                      child: Text(
                        'No hay pistas en esta sección todavía.',
                        style: TextStyle(color: tokens.textMuted),
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: tracks.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      color: tokens.cardBorder.withValues(alpha: 0.35),
                    ),
                    itemBuilder: (context, index) {
                      final item = tracks[index];
                      final isPlayingItem = player.currentItem?.id == item.id;
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                        leading: CircleAvatar(
                          backgroundColor: isPlayingItem
                              ? tokens.accent
                              : tokens.background.withValues(alpha: 0.7),
                          child: Icon(
                            isPlayingItem
                                ? Icons.graphic_eq_rounded
                                : item.isVideo
                                    ? Icons.movie_rounded
                                    : Icons.music_note_rounded,
                            color: isPlayingItem
                                ? tokens.onAccent
                                : tokens.textPrimary,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: isPlayingItem
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: isPlayingItem
                                ? tokens.accent
                                : tokens.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          item.subtitle,
                          style: TextStyle(
                            fontSize: 12,
                            color: tokens.textMuted,
                          ),
                        ),
                        onTap: () => player.playItem(item, queue: tracks),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Favorito',
                              icon: Icon(
                                item.isFavorite
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                color: item.isFavorite
                                    ? tokens.accent
                                    : tokens.textMuted,
                                size: 20,
                              ),
                              onPressed: () => lib.toggleFavorite(item),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (action) {
                                if (action == 'queue') {
                                  player.addToQueue(item);
                                } else if (action == 'playlist') {
                                  _showAddToPlaylistDialog(item);
                                } else if (action == 'remove_pl' &&
                                    _selectedPlaylist != null) {
                                  lib.removeFromPlaylist(
                                      _selectedPlaylist!.id, item.id);
                                } else if (action == 'delete') {
                                  lib.deleteMedia(item.id);
                                }
                              },
                              itemBuilder: (_) => [
                                const PopupMenuItem(
                                  value: 'queue',
                                  child: Text('Añadir a la cola'),
                                ),
                                const PopupMenuItem(
                                  value: 'playlist',
                                  child: Text('Añadir a playlist'),
                                ),
                                if (_selectedPlaylist != null)
                                  const PopupMenuItem(
                                    value: 'remove_pl',
                                    child: Text('Quitar de esta playlist'),
                                  ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Eliminar de la biblioteca'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],

              const SizedBox(height: 12),
              Center(
                child: TextButton.icon(
                  onPressed: widget.onOpenDownloader,
                  icon: const Icon(Icons.link_rounded),
                  label: const Text('Pegar URL → MP3 / MP4'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterTab extends StatelessWidget {
  const _FilterTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = KDevThemeTokens.of(context);
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: tokens.accent.withValues(alpha: 0.28),
      onSelected: (_) => onTap(),
    );
  }
}
