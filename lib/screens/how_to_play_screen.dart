import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../components/comic.dart';
import '../components/image_button.dart';
import '../components/nine_slice.dart';
import '../engine/table.dart';
import '../l10n/app_localizations.dart';
import '../theme/game_theme.dart';
import '../theme/sticker_assets.dart';
import '../theme/sticker_images.dart';
import '../theme/table_painter.dart';

class HowToPlayScreen extends StatefulWidget {
  const HowToPlayScreen({this.firstRun = false, super.key});

  final bool firstRun;

  @override
  State<HowToPlayScreen> createState() => _HowToPlayScreenState();
}

class _HowToPlayScreenState extends State<HowToPlayScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _play = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  StickerPieceImages? _images;

  @override
  void initState() {
    super.initState();
    StickerPieceImages.load().then((imgs) {
      if (mounted) setState(() => _images = imgs);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      _play.value = 0.42;
      _play.stop();
    } else if (!_play.isAnimating) {
      _play.repeat();
    }
  }

  @override
  void dispose() {
    _play.dispose();
    super.dispose();
  }

  void _close() {
    AppScope.read(context).settings.setOnboardingDone();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = GameThemeScope.of(context);
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) AppScope.read(context).settings.setOnboardingDone();
      },
      child: ComicPage(
        title: l10n.howToPlay,
        onBack: _close,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 5,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: NineSlice(
                        asset: StickerAssets.panelCard,
                        centerSlice: StickerAssets.panelCardSlice,
                        padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
                        child: RepaintBoundary(
                          child: AnimatedBuilder(
                            animation: _play,
                            builder: (context, _) => CustomPaint(
                              painter: TablePainter(
                                _demo(_play.value),
                                theme,
                                images: _images,
                              ),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: -8,
                      bottom: 8,
                      child: Image.asset(
                        StickerAssets.mascotBluePoint,
                        width: 110,
                        fit: BoxFit.contain,
                        gaplessPlayback: true,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.howToDrag,
                textAlign: TextAlign.center,
                style: theme.body(20, weight: FontWeight.w900),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.howToPush,
                textAlign: TextAlign.center,
                style: theme.body(17, weight: FontWeight.w900),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _Step(
                    badge: StickerAssets.stepBadge1,
                    number: '1',
                    label: l10n.stepDrag,
                  ),
                  _Step(
                    badge: StickerAssets.stepBadge2,
                    number: '2',
                    label: l10n.stepPush,
                  ),
                  _Step(
                    badge: StickerAssets.stepBadge3,
                    number: '3',
                    label: l10n.firstTo(TableRules.goalsToWin),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ImageButton(
                normal: StickerAssets.btnPillRed,
                pressed: StickerAssets.btnPillRedPressed,
                onPressed: _close,
                height: 54,
                centerSlice: StickerAssets.pillSlice,
                contentPadding: StickerAssets.pillPad,
                pressedContentPadding: StickerAssets.pillPressedPad,
                semanticLabel: widget.firstRun ? l10n.skip : l10n.close,
                child: Text(
                  widget.firstRun ? l10n.skip : l10n.close,
                  style: theme.body(18, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.badge,
    required this.number,
    required this.label,
  });

  final String badge;
  final String number;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = GameThemeScope.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 56,
          height: 56,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Image.asset(badge, fit: BoxFit.contain, gaplessPlayback: true),
              Text(
                number,
                style: theme.number(28, color: Colors.white).copyWith(
                  shadows: const [
                    Shadow(
                      color: Color(0xFF3A2E2A),
                      offset: Offset(0, 1),
                      blurRadius: 0,
                    ),
                    Shadow(color: Color(0xFF3A2E2A), offset: Offset(1.5, 1.5)),
                    Shadow(color: Color(0xFF3A2E2A), offset: Offset(-1, 1)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.body(13, weight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

TableState _demo(double t) {
  const hit = 0.42;
  final approach = (t / hit).clamp(0.0, 1.0);
  final travel = ((t - hit) / 0.4).clamp(0.0, 1.0);
  final malletY =
      TableGeom.redHomeY +
      (TableGeom.centerY +
              TableGeom.malletR +
              TableGeom.puckR -
              TableGeom.redHomeY) *
          approach;
  final puckY = t < hit
      ? TableGeom.centerY
      : TableGeom.centerY +
            (TableGeom.puckR * 0.3 - TableGeom.centerY) * travel;
  return TableState(phase: RinkPhase.live, redY: malletY, puckY: puckY);
}
