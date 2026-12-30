import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../themes/kdev_theme.dart';
import '../../themes/lunar_painter.dart';
import '../../themes/theme_controller.dart';
import '../widgets/kdev_brand.dart';
import '../widgets/vinyl_disc_widget.dart';

class ThemesStudioScreen extends StatelessWidget {
  const ThemesStudioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ThemeController.instance;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final active = controller.tokens;
        final waveStyle = controller.waveStyle;
        final customPrimary = controller.customWavePrimary;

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
                  const Text('Personalización'),
                  Text(
                    'Temas, ondas y color en tiempo real',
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
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
                    children: [
                      // Vista previa en vivo del disco K-DEV y el visualizador
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: active.surfaceDecoration(radius: 26),
                        child: Column(
                          children: [
                            const VinylDiscWidget(
                              isPlaying: true,
                              size: 164,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  waveStyle.icon,
                                  size: 15,
                                  color: active.accent,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${active.name} · ${waveStyle.label}',
                                  style: TextStyle(
                                    color: active.textMuted,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Sección: Estilos de ondas de sonido
                      _SectionTitle(
                        title: 'Estilos de ondas de sonido',
                        subtitle: 'Reactivos a la reproducción',
                        tokens: active,
                      ),
                      const SizedBox(height: 10),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 1.9,
                        children: [
                          for (final style in WaveVisualizerStyle.values)
                            _WaveStyleCard(
                              style: style,
                              tokens: active,
                              selected: waveStyle == style,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                controller.selectWaveStyle(style);
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 22),

                      // Sección: Color de ondas y controles
                      _SectionTitle(
                        title: 'Color de ondas y controles',
                        subtitle: 'Paletas rápidas o espectro libre',
                        tokens: active,
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: active.surfaceDecoration(radius: 22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 38,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: [
                                  _PalettePill(
                                    label: 'Del tema',
                                    primary: KDevThemeTokens.fromId(
                                      controller.currentId,
                                    ).accent,
                                    secondary: KDevThemeTokens.fromId(
                                      controller.currentId,
                                    ).sparkTintB,
                                    selected: customPrimary == null,
                                    tokens: active,
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      controller.selectWaveColors();
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  for (final preset in kWaveColorPresets) ...[
                                    _PalettePill(
                                      label: preset.name,
                                      primary: preset.primary,
                                      secondary: preset.secondary,
                                      selected: customPrimary?.toARGB32() ==
                                          preset.primary.toARGB32(),
                                      tokens: active,
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        controller.selectWaveColors(
                                          primary: preset.primary,
                                          secondary: preset.secondary,
                                        );
                                      },
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: active.accent,
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.9),
                                      width: 2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: active.glowColor,
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Tono personalizado (espectro)',
                                  style: TextStyle(
                                    color: active.textPrimary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            _HueSliderBar(
                              hue: controller.activeHue,
                              onChanged: controller.setWaveHue,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Sección: Temas del reproductor
                      _SectionTitle(
                        title: 'Temas del reproductor',
                        subtitle: '${KDevThemeTokens.all.length} presets oficiales',
                        tokens: active,
                      ),
                      const SizedBox(height: 10),
                      for (final theme in KDevThemeTokens.all) ...[
                        _ThemePreviewCard(
                          tokens: theme,
                          selected: theme.id == active.id,
                          onSelect: () {
                            HapticFeedback.selectionClick();
                            controller.select(theme.id);
                          },
                        ),
                        const SizedBox(height: 14),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.subtitle,
    required this.tokens,
  });

  final String title;
  final String subtitle;
  final KDevThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: tokens.textPrimary,
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Text(
          subtitle,
          style: TextStyle(
            color: tokens.textMuted,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _WaveStyleCard extends StatelessWidget {
  const _WaveStyleCard({
    required this.style,
    required this.tokens,
    required this.selected,
    required this.onTap,
  });

  final WaveVisualizerStyle style;
  final KDevThemeTokens tokens;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: selected
                ? tokens.accent.withValues(alpha: tokens.isDark ? 0.22 : 0.28)
                : tokens.cardColor.withValues(alpha: 0.72),
            border: Border.all(
              color: selected ? tokens.accent : tokens.cardBorder,
              width: selected ? 1.8 : 0.9,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: selected
                      ? LinearGradient(colors: tokens.accentGradient)
                      : null,
                  color: selected
                      ? null
                      : tokens.cardBorder.withValues(alpha: 0.22),
                ),
                child: Icon(
                  style.icon,
                  size: 19,
                  color: selected ? tokens.onAccent : tokens.textPrimary,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      style.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: tokens.textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      style.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: tokens.textMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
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

class _PalettePill extends StatelessWidget {
  const _PalettePill({
    required this.label,
    required this.primary,
    required this.secondary,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  final String label;
  final Color primary;
  final Color secondary;
  final bool selected;
  final KDevThemeTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: selected
                ? primary.withValues(alpha: tokens.isDark ? 0.24 : 0.28)
                : tokens.cardColor.withValues(alpha: 0.7),
            border: Border.all(
              color: selected ? primary : tokens.cardBorder,
              width: selected ? 1.6 : 0.9,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [primary, secondary]),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.85),
                    width: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  color: tokens.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HueSliderBar extends StatelessWidget {
  const _HueSliderBar({required this.hue, required this.onChanged});

  final double hue;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: 12,
          margin: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: const LinearGradient(
              colors: [
                Color(0xFFFF4D4D),
                Color(0xFFFFB84D),
                Color(0xFFFDE047),
                Color(0xFF4ADE80),
                Color(0xFF2DD4BF),
                Color(0xFF38BDF8),
                Color(0xFF818CF8),
                Color(0xFFE879F9),
                Color(0xFFFF4D4D),
              ],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.45),
              width: 0.8,
            ),
          ),
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 12,
            activeTrackColor: Colors.transparent,
            inactiveTrackColor: Colors.transparent,
            thumbColor: Colors.white,
            overlayColor: Colors.white.withValues(alpha: 0.16),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
          ),
          child: Slider(
            value: hue.clamp(0.0, 360.0),
            min: 0,
            max: 360,
            onChanged: onChanged,
          ),
        ),
      ],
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
          height: 152,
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
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      tokens.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: tokens.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (final swatch in tokens.swatches) ...[
                          Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: swatch,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.85),
                                width: 1.3,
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
