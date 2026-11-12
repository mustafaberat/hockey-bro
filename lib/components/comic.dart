/// Sticker Defter building blocks: notebook paper, image buttons, outlined text.
library;

import 'package:flutter/material.dart';

import '../theme/game_theme.dart';
import '../theme/sticker_assets.dart';
import 'image_button.dart';
import 'nine_slice.dart';
import 'notebook_bg.dart';

/// Cream notebook paper (alias kept for older call sites).
class DottedBackground extends StatelessWidget {
  const DottedBackground({this.child, this.spiral = false, super.key});

  final Widget? child;
  final bool spiral;

  @override
  Widget build(BuildContext context) {
    return NotebookBackground(spiral: spiral, child: child);
  }
}

/// Cream card with raster panel chrome when possible.
class ComicCard extends StatelessWidget {
  const ComicCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.usePanel = true,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool usePanel;

  @override
  Widget build(BuildContext context) {
    if (!usePanel) {
      return Padding(padding: padding, child: child);
    }
    return NineSlice(
      asset: StickerAssets.panelCard,
      centerSlice: StickerAssets.panelCardSlice,
      padding: padding,
      child: child,
    );
  }
}

/// Raster pill button. [color] picks chrome; null = cream.
class ComicButton extends StatelessWidget {
  const ComicButton({
    required this.label,
    required this.onPressed,
    this.color,
    this.icon,
    this.iconAsset,
    this.height = 52,
    this.fontSize = 17,
    this.inkLabel = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  final IconData? icon;
  final String? iconAsset;
  final double height;
  final double fontSize;
  final bool inkLabel;

  (String, String, Rect, bool) _chrome(GameTheme theme) {
    final c = color;
    if (c == theme.red) {
      return (
        StickerAssets.btnPillRed,
        StickerAssets.btnPillRedPressed,
        StickerAssets.pillSlice,
        false,
      );
    }
    if (c == theme.blue) {
      return (
        StickerAssets.btnPillBlue,
        StickerAssets.btnPillBluePressed,
        StickerAssets.pillSlice,
        false,
      );
    }
    if (c == theme.gold || c == theme.primary) {
      return (
        StickerAssets.btnPillGold,
        StickerAssets.btnPillGoldPressed,
        StickerAssets.pillSlice,
        true,
      );
    }
    if (height <= 44) {
      return (
        StickerAssets.btnPillSmCream,
        StickerAssets.btnPillSmCreamPressed,
        StickerAssets.pillSmSlice,
        true,
      );
    }
    return (
      StickerAssets.btnPillCream,
      StickerAssets.btnPillCreamPressed,
      StickerAssets.pillSlice,
      true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = GameThemeScope.of(context);
    final chrome = _chrome(theme);
    final light = chrome.$4 || inkLabel;
    final fg = light ? theme.ink : Colors.white;
    final style = theme.body(fontSize, color: fg, weight: FontWeight.w900);
    return ImageButton(
      normal: chrome.$1,
      pressed: chrome.$2,
      onPressed: onPressed,
      label: label,
      height: height,
      centerSlice: chrome.$3,
      contentPadding: height <= 44
          ? StickerAssets.pillSmPad
          : StickerAssets.pillPad,
      pressedContentPadding: height <= 44
          ? StickerAssets.pillSmPressedPad
          : StickerAssets.pillPressedPad,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (iconAsset != null) ...[
              Image.asset(
                iconAsset!,
                width: fontSize * 1.1,
                height: fontSize * 1.1,
                color: light ? null : Colors.white,
                colorBlendMode: light ? null : BlendMode.srcIn,
                gaplessPlayback: true,
              ),
              SizedBox(width: fontSize * 0.35),
            ] else if (icon != null) ...[
              Icon(icon, size: fontSize * 1.2, color: fg),
              SizedBox(width: fontSize * 0.35),
            ],
            Text(label, maxLines: 1, style: style),
          ],
        ),
      ),
    );
  }
}

/// Headline with stroke. Default white stroke for sticker titles.
class OutlinedText extends StatelessWidget {
  const OutlinedText(
    this.text, {
    required this.size,
    required this.color,
    this.stroke,
    this.strokeColor = Colors.white,
    this.fontFamily,
    this.softShadow = true,
    this.textAlign = TextAlign.center,
    super.key,
  });

  final String text;
  final double size;
  final Color color;
  final double? stroke;
  final Color strokeColor;
  final String? fontFamily;
  final bool softShadow;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final theme = GameThemeScope.of(context);
    final width = stroke ?? (size * 0.11).clamp(2.0, 9.0);
    final base = (fontFamily == theme.numberFont
            ? theme.number(size)
            : theme.display(size))
        .copyWith(fontFamily: fontFamily ?? theme.displayFont);
    return Stack(
      alignment: Alignment.center,
      children: [
        Text(
          text,
          maxLines: 1,
          textAlign: textAlign,
          style: base.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = width
              ..strokeJoin = StrokeJoin.round
              ..color = strokeColor,
            shadows: softShadow
                ? [
                    Shadow(
                      color: const Color(0x55000000),
                      offset: Offset(0, size * 0.06),
                      blurRadius: size * 0.1,
                    ),
                  ]
                : null,
          ),
        ),
        Text(
          text,
          maxLines: 1,
          textAlign: textAlign,
          style: base.copyWith(color: color),
        ),
      ],
    );
  }
}

/// Round back button from raster.
class ComicIconButton extends StatelessWidget {
  const ComicIconButton({
    required this.onPressed,
    required this.tooltip,
    this.icon,
    this.color,
    this.size = 37,
    super.key,
  });

  final IconData? icon;
  final VoidCallback onPressed;
  final String tooltip;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          child: SizedBox(
            width: size.clamp(48, 56),
            height: size.clamp(48, 56),
            child: Center(
              child: Image.asset(
                StickerAssets.btnBack,
                width: size,
                height: size,
                gaplessPlayback: true,
                filterQuality: FilterQuality.medium,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Menu page frame: notebook paper, back button and Paytone title.
class ComicPage extends StatelessWidget {
  const ComicPage({
    required this.title,
    required this.child,
    this.onBack,
    this.spiral = true,
    super.key,
  });

  final String title;
  final Widget child;
  final VoidCallback? onBack;
  final bool spiral;

  @override
  Widget build(BuildContext context) {
    final theme = GameThemeScope.of(context);
    return Scaffold(
      backgroundColor: theme.background,
      body: NotebookBackground(
        spiral: spiral,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 16, 4),
                child: Row(
                  children: [
                    ComicIconButton(
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                      onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FittedBox(
                        alignment: Alignment.centerLeft,
                        fit: BoxFit.scaleDown,
                        child: Text(
                          title,
                          style: theme.display(24, color: theme.ink),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}
