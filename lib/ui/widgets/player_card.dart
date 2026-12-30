import 'package:flutter/material.dart';
import 'package:media_kit_video/media_kit_video.dart';
import '../../services/player_service.dart';
import '../../themes/kdev_theme.dart';
import '../screens/themes_studio_screen.dart';
import 'equalizer_sheet.dart';
import 'queue_sheet.dart';
import 'vinyl_disc_widget.dart';

class PlayerCard extends StatefulWidget {
  const PlayerCard({super.key});

  @override
  State<PlayerCard> createState() => _PlayerCardState();
}

class _PlayerCardState extends State<PlayerCard> {
  double? _dragValueMs;

  String _formatDuration(Duration d) {
    final totalSec = d.inSeconds;
    final m = totalSec ~/ 60;
    final s = (totalSec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String _formatSpeed(double speed) {
    if (speed == speed.roundToDouble()) return '${speed.toInt()}x';
    return '${speed.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '')}x';
  }

  @override
  Widget build(BuildContext context) {
    final player = PlayerService.instance;
    final tokens = KDevThemeTokens.of(context);
    final screen = MediaQuery.sizeOf(context);
    final isCompactPhone = screen.height < 700 || screen.width < 390;

    return AnimatedBuilder(
      animation: player,
      builder: (context, _) {
        final item = player.currentItem;
        final maxMs = player.duration.inMilliseconds > 0
            ? player.duration.inMilliseconds.toDouble()
            : 1.0;
        final currentMs = (_dragValueMs ??
                player.position.inMilliseconds.toDouble())
            .clamp(0.0, maxMs);

        return Container(
          padding: EdgeInsets.all(isCompactPhone ? 14 : 20),
          decoration: tokens.surfaceDecoration(radius: isCompactPhone ? 24 : 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Área visual: Modo Audio (Vinilo) o Modo Video (Reproductor integrado)
              if (player.showVideoSurface)
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Video(controller: player.videoController),
                  ),
                )
              else
                VinylDiscWidget(
                  isPlaying: player.isPlaying,
                  size: isCompactPhone ? 148 : 180,
                  positionMs: player.position.inMilliseconds,
                  speed: player.speed,
                ),

              if (item != null && item.isVideo) ...[
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: player.toggleAudioVideoMode,
                    icon: Icon(
                      player.showVideoSurface
                          ? Icons.headphones_rounded
                          : Icons.ondemand_video_rounded,
                      size: 18,
                    ),
                    label: Text(
                      player.showVideoSurface
                          ? 'Cambiar a modo Audio'
                          : 'Ver Video',
                    ),
                  ),
                ),
              ] else
                const SizedBox(height: 14),

              // Título, formato y origen
              Text(
                item?.title ?? 'Sin reproducción activa',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: tokens.textPrimary,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                item?.subtitle ?? 'Importa audio/video o pega una URL de YouTube',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: tokens.textMuted,
                ),
              ),
              if (player.lastError != null) ...[
                const SizedBox(height: 8),
                Text(
                  player.lastError!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 12),

              // Barra de progreso interactiva
              Slider(
                value: item == null ? 0 : currentMs,
                min: 0,
                max: maxMs,
                onChanged: item == null
                    ? null
                    : (v) => setState(() => _dragValueMs = v),
                onChangeEnd: item == null
                    ? null
                    : (v) {
                        setState(() => _dragValueMs = null);
                        player.seek(Duration(milliseconds: v.round()));
                      },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDuration(
                        Duration(milliseconds: currentMs.round()),
                      ),
                      style: TextStyle(fontSize: 12, color: tokens.textMuted),
                    ),
                    Text(
                      _formatDuration(player.duration),
                      style: TextStyle(fontSize: 12, color: tokens.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Controles principales: Shuffle, Prev, Play/Pause, Next, Repeat
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    tooltip: 'Aleatorio',
                    onPressed: player.toggleShuffle,
                    icon: Icon(
                      Icons.shuffle_rounded,
                      color: player.shuffle ? tokens.accent : tokens.textMuted,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Anterior',
                    onPressed: item == null ? null : player.previous,
                    icon: const Icon(Icons.skip_previous_rounded, size: 30),
                  ),
                  GestureDetector(
                    onTap: item == null ? null : player.togglePlayPause,
                    child: Container(
                      width: 66,
                      height: 66,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: tokens.accentGradient,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: tokens.glowColor.withValues(alpha: 0.55),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Icon(
                        player.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: 36,
                        color: tokens.onAccent,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Siguiente',
                    onPressed: item == null ? null : player.next,
                    icon: const Icon(Icons.skip_next_rounded, size: 30),
                  ),
                  IconButton(
                    tooltip: 'Repetir',
                    onPressed: player.cycleRepeatMode,
                    icon: Icon(
                      player.repeatMode == PlaybackRepeatMode.one
                          ? Icons.repeat_one_rounded
                          : Icons.repeat_rounded,
                      color: player.repeatMode != PlaybackRepeatMode.off
                          ? tokens.accent
                          : tokens.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Controles secundarios: EQ, Velocidad, Temporizador, Cola, Detener
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 6,
                runSpacing: 6,
                children: [
                  _ToolChip(
                    icon: Icons.tune_rounded,
                    label: player.equalizer.enabled
                        ? 'EQ · ${player.equalizer.presetName}'
                        : 'EQ',
                    selected: player.equalizer.enabled,
                    onTap: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => EqualizerSheet(
                        initial: player.equalizer,
                        onChanged: player.updateEqualizer,
                      ),
                    ),
                  ),
                  PopupMenuButton<double>(
                    tooltip: 'Velocidad',
                    onSelected: player.setSpeed,
                    itemBuilder: (_) => [
                      for (final v in [0.75, 1.0, 1.25, 1.5, 2.0])
                        PopupMenuItem(value: v, child: Text(_formatSpeed(v))),
                    ],
                    child: _ToolChip(
                      icon: Icons.speed_rounded,
                      label: _formatSpeed(player.speed),
                      selected: player.speed != 1.0,
                    ),
                  ),
                  PopupMenuButton<int>(
                    tooltip: 'Temporizador de apagado',
                    onSelected: player.setSleepTimer,
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 15, child: Text('15 minutos')),
                      PopupMenuItem(value: 30, child: Text('30 minutos')),
                      PopupMenuItem(value: 60, child: Text('60 minutos')),
                      PopupMenuItem(
                        value: -1,
                        child: Text('Al terminar esta pista'),
                      ),
                      PopupMenuItem(value: 0, child: Text('Desactivar')),
                    ],
                    child: _ToolChip(
                      icon: Icons.bedtime_outlined,
                      label: player.sleepLabel,
                      selected: player.sleepMinutes != 0,
                    ),
                  ),
                  _ToolChip(
                    icon: Icons.queue_music_rounded,
                    label: 'Cola (${player.queue.length})',
                    onTap: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => const QueueSheet(),
                    ),
                  ),
                  _ToolChip(
                    icon: Icons.palette_outlined,
                    label: 'Personalizar',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ThemesStudioScreen(),
                      ),
                    ),
                  ),
                  if (item != null)
                    _ToolChip(
                      icon: Icons.stop_rounded,
                      label: 'Detener',
                      onTap: player.stop,
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ToolChip extends StatelessWidget {
  const _ToolChip({
    required this.icon,
    required this.label,
    this.selected = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = KDevThemeTokens.of(context);
    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: selected
            ? tokens.accent.withValues(alpha: 0.22)
            : tokens.cardColor.withValues(alpha: 0.65),
        border: Border.all(
          color: selected ? tokens.accent : tokens.cardBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: selected ? tokens.accent : tokens.textPrimary,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: tokens.textPrimary,
            ),
          ),
        ],
      ),
    );
    return onTap != null
        ? InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: content,
          )
        : content;
  }
}
