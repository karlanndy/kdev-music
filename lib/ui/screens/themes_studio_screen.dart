import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../themes/kdev_theme.dart';
import '../../themes/lunar_painter.dart';
import '../../themes/theme_controller.dart';
import '../widgets/kdev_brand.dart';

class ThemesStudioScreen extends StatelessWidget {
  const ThemesStudioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ThemeController.instance;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final active = controller.tokens;
        return LunarBackground(
          tokens: active,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              leading: IconButton(
                tooltip: 'Volver',
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Estudio de temas'),
                  Text(
                    'Vista previa en vivo · 3 estilos oficiales',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: active.textMuted,
                        ),
                  ),
                ],
              ),
            ),
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
                    children: [
                      for (final theme in KDevThemeTokens.all) ...[
                        _ThemePreviewCard(
                          tokens: theme,
                          selected: theme.id == active.id,
                          onSelect: () {
                            HapticFeedback.selectionClick();
                            controller.select(theme.id);
                          },
                        ),
                        const SizedBox(height: 16),
                      ],
                      const SizedBox(height: 8),
                      const KDevStudioWatermark(compact: true),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ThemePreviewCard extends StatelessWidget {
  const _ThemePreviewCard({
    required this.tokens,
    required this.selected,
    required this.onSelect,
  });

  final KDevThemeTokens tokens;
  final bool selected;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onSelect,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: selected ? tokens.accent : tokens.cardBorder,
            width: selected ? 2.2 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? tokens.glowColor.withValues(alpha: 0.45)
                  : Colors.black.withValues(alpha: 0.12),
              blurRadius: selected ? 22 : 12,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: 168,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: LunarBackdropPainter(tokens: tokens, phase: 0.8),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            color: tokens.cardColor,
                            border: Border.all(color: tokens.cardBorder),
                          ),
                          child: Text(
                            tokens.badge,
                            style: TextStyle(
                              color: tokens.textPrimary,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (selected)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              gradient: LinearGradient(
                                colors: tokens.accentGradient,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_rounded,
                                  size: 14,
                                  color: tokens.onAccent,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Activo',
                                  style: TextStyle(
                                    color: tokens.onAccent,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      tokens.name,
                      style: TextStyle(
                        color: tokens.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tokens.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: tokens.textMuted,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (final swatch in tokens.swatches) ...[
                          Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: swatch,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.85),
                                width: 1.4,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
