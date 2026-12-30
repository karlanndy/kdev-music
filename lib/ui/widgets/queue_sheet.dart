import 'package:flutter/material.dart';
import '../../services/player_service.dart';
import '../../themes/kdev_theme.dart';

class QueueSheet extends StatelessWidget {
  const QueueSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final player = PlayerService.instance;
    final tokens = KDevThemeTokens.of(context);
    return AnimatedBuilder(
      animation: player,
      builder: (context, _) {
        final queue = player.queue;
        return SafeArea(
          child: SizedBox(
            height: 420,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: Row(
                    children: [
                      Icon(Icons.queue_music_rounded, color: tokens.accent),
                      const SizedBox(width: 10),
                      Text(
                        'Cola de reproducción (${queue.length})',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                ),
                if (queue.isEmpty)
                  Expanded(
                    child: Center(
                      child: Text(
                        'La cola está vacía. Reproduce una pista o video.',
                        style: TextStyle(color: tokens.textMuted),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      itemCount: queue.length,
                      itemBuilder: (context, index) {
                        final item = queue[index];
                        final isCurrent = index == player.currentIndex;
                        return ListTile(
                          leading: Icon(
                            item.isVideo
                                ? Icons.movie_rounded
                                : Icons.music_note_rounded,
                            color: isCurrent ? tokens.accent : tokens.textMuted,
                          ),
                          title: Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight:
                                  isCurrent ? FontWeight.w800 : FontWeight.w600,
                              color: isCurrent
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
                          trailing: IconButton(
                            tooltip: 'Quitar de la cola',
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () => player.removeFromQueue(index),
                          ),
                          onTap: () => player.playItem(item, queue: queue),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
