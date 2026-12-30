import 'package:flutter/material.dart';
import '../../services/library_controller.dart';
import '../../themes/kdev_theme.dart';
import '../../themes/lunar_painter.dart';
import '../../themes/theme_controller.dart';
import '../widgets/kdev_brand.dart';
import '../widgets/library_section.dart';
import '../widgets/player_card.dart';
import '../widgets/queue_sheet.dart';
import '../widgets/youtube_downloader_modal.dart';
import 'about_screen.dart';
import 'themes_studio_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openDownloader(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const YouTubeDownloaderModal(),
    );
  }

  void _openQueue(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const QueueSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeController = ThemeController.instance;

    return AnimatedBuilder(
      animation: themeController,
      builder: (context, _) {
        final tokens = themeController.tokens;
        return LunarBackground(
          tokens: tokens,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              leading: IconButton(
                tooltip: 'Regresar',
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              title: const KDevHeaderBrand(),
              actions: [
                IconButton(
                  tooltip: 'Pegar URL → MP3/MP4',
                  icon: const Icon(Icons.link_rounded),
                  onPressed: () => _openDownloader(context),
                ),
                IconButton(
                  tooltip: 'Cola',
                  icon: const Icon(Icons.queue_music_rounded),
                  onPressed: () => _openQueue(context),
                ),
                IconButton(
                  tooltip: 'Importar archivos locales',
                  icon: const Icon(Icons.add_rounded),
                  onPressed: () => LibraryController.instance.importFromDevice(),
                ),
                IconButton(
                  tooltip: 'Estudio de temas',
                  icon: const Icon(Icons.palette_outlined),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ThemesStudioScreen(),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Acerca de',
                  icon: const Icon(Icons.info_outline_rounded),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AboutScreen(),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
            ),
            body: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Diseño responsivo: horizontal / fold / escritorio (>= 860px)
                  final isWide = constraints.maxWidth >= 860;
                  if (isWide) {
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1280),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Expanded(
                                flex: 5,
                                child: SingleChildScrollView(
                                  child: PlayerCard(),
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                flex: 6,
                                child: SingleChildScrollView(
                                  child: LibrarySection(
                                    onOpenDownloader: () =>
                                        _openDownloader(context),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  // Diseño vertical (iPhone / Android)
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                    children: [
                      const PlayerCard(),
                      const SizedBox(height: 18),
                      LibrarySection(
                        onOpenDownloader: () => _openDownloader(context),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
