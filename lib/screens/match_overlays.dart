/// Overlays on top of the rink: goal moment, pause and match end. Each one
/// is mirrored for the top player in a two-player match.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../components/comic.dart';
import '../components/image_button.dart';
import '../engine/table.dart';
import '../l10n/app_localizations.dart';
import '../theme/game_theme.dart';
import '../theme/sticker_assets.dart';
import '../theme/sticker_images.dart';
import '../theme/table_painter.dart';

/// Two stacked halves. The [top] half is turned 180° so the top player
/// reads it the right way up.
class MirroredHalves extends StatelessWidget {
  const MirroredHalves({
    required this.bottom,
    this.top,
    this.padding = 14,
    super.key,
  });

  final Widget? top;
  final Widget bottom;
  final double padding;

  @override
  Widget build(BuildContext context) {
    Widget half(Widget? child) => Expanded(
      child: child == null
          ? const SizedBox.expand()
          : Padding(
              padding: EdgeInsets.all(padding),
              child: Center(child: child),
            ),
    );
    return Column(
      children: [
        half(
          top == null
              ? null
              : RotatedBox(quarterTurns: 2, child: Center(child: top)),
        ),
        half(bottom),
      ],
    );
  }
}

String sideName(AppLocalizations l10n, Side side, {required bool vsBot}) {
  if (vsBot && side == Side.blue) return l10n.bot;
  return side == Side.blue ? l10n.blue : l10n.red;
}

/// "GOL!" burst with confetti. Stays until [onBringPuck] is tapped.
class GoalOverlay extends StatefulWidget {
  const GoalOverlay({
    required this.scorer,
    required this.blue,
    required this.red,
    required this.vsBot,
    required this.bringLabel,
    required this.onBringPuck,
    super.key,
  });

  final Side scorer;
  final int blue;
  final int red;
  final bool vsBot;
  final String bringLabel;
  final VoidCallback? onBringPuck;

  @override
  State<GoalOverlay> createState() => _GoalOverlayState();
}

class _GoalOverlayState extends State<GoalOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  )..forward();
  late final CurvedAnimation _pop = CurvedAnimation(
    parent: _c,
    curve: Curves.elasticOut,
  );
  late final CurvedAnimation _spot = CurvedAnimation(
    parent: _c,
    curve: Curves.easeOutBack,
  );

  @override
  void dispose() {
    _spot.dispose();
    _pop.dispose();
    _c.dispose();
    super.dispose();
  }

  Widget _banner(BuildContext context, Side reader, {required bool goldBurst}) {
    final theme = GameThemeScope.of(context);
    final l10n = AppLocalizations.of(context);
    final mine = reader == Side.blue ? widget.blue : widget.red;
    final theirs = reader == Side.blue ? widget.red : widget.blue;
    final shoutColor = goldBurst ? Colors.white : theme.red;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth.clamp(160.0, 340.0);
        final h = box.maxHeight;
        final burstH = (h * 0.55).clamp(80.0, w * 0.42);
        final shout = (burstH * 0.55).clamp(36.0, 64.0);
        return ScaleTransition(
          scale: _pop,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: w, maxHeight: h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: w * 0.85,
                    height: burstH,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Image.asset(
                          goldBurst
                              ? StickerAssets.burstGold
                              : StickerAssets.burstWhite,
                          fit: BoxFit.contain,
                          gaplessPlayback: true,
                        ),
                        OutlinedText(
                          l10n.goalShout,
                          size: shout,
                          color: shoutColor,
                          strokeColor: theme.ink,
                          fontFamily: theme.numberFont,
                          stroke: 5,
                        ),
                      ],
                    ),
                  ),
                  if (goldBurst && reader == Side.red && h > 200)
                    Image.asset(
                      StickerAssets.mascotRedKick,
                      height: (h * 0.22).clamp(40.0, 64.0),
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: theme.side(widget.scorer),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: theme.ink, width: 2),
                    ),
                    child: Text(
                      '${l10n.scoredBy(sideName(l10n, widget.scorer, vsBot: widget.vsBot))}  $mine – $theirs',
                      style: theme.body(13, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            StickerAssets.overlayDim,
            fit: BoxFit.cover,
            gaplessPlayback: true,
          ),
          IgnorePointer(
            child: Image.asset(
              StickerAssets.overlayConfettiWin,
              fit: BoxFit.cover,
              gaplessPlayback: true,
            ),
          ),
          MirroredHalves(
            top: widget.vsBot
                ? null
                : _banner(context, Side.blue, goldBurst: false),
            bottom: _banner(context, Side.red, goldBurst: true),
          ),
          if (widget.onBringPuck != null)
            Center(
              child: _BringPuckButton(
                label: widget.bringLabel,
                scale: _spot,
                onPressed: widget.onBringPuck!,
              ),
            ),
        ],
      ),
    );
  }
}

class _BringPuckButton extends StatelessWidget {
  const _BringPuckButton({
    required this.label,
    required this.scale,
    required this.onPressed,
  });

  final String label;
  final Animation<double> scale;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: scale,
      child: Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          onTap: onPressed,
          behavior: HitTestBehavior.opaque,
          child: Image.asset(
            StickerAssets.btnBringPuck,
            width: 67,
            height: 67,
            gaplessPlayback: true,
          ),
        ),
      ),
    );
  }
}

/// Puck falling onto the center spot.
class FallingPuckPainter extends CustomPainter {
  FallingPuckPainter({
    required this.t,
    required this.theme,
    this.images,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final double Function() t;
  final GameTheme theme;
  final StickerPieceImages? images;

  @override
  void paint(Canvas canvas, Size size) {
    final fit = TableFit(size);
    if (fit.scale <= 0) return;
    final fall = Curves.easeIn.transform(t().clamp(0.0, 1.0));
    final land = fit.of(TableGeom.centerX, TableGeom.centerY);
    final start = fit.of(TableGeom.centerX, TableGeom.rail + TableGeom.puckR);
    final puck = Offset.lerp(start, land, fall)!;
    final puckR = fit.scale * TableGeom.puckR;
    final radius = puckR * (2.7 - 1.7 * fall);
    final shadowW = puckR * (0.45 + fall);
    final shadowH = shadowW * 0.38;
    canvas.drawOval(
      Rect.fromCenter(
        center: land + Offset(0, puckR * 0.55),
        width: shadowW * 2,
        height: shadowH * 2,
      ),
      Paint()..color = theme.ink.withValues(alpha: 0.12 + 0.5 * fall),
    );
    final img = images?.puck;
    if (img != null) {
      paintPuckSprite(canvas, puck, radius, img);
    } else {
      paintPuck(canvas, puck, radius, theme);
    }
  }

  @override
  bool shouldRepaint(FallingPuckPainter oldDelegate) =>
      oldDelegate.theme != theme || oldDelegate.images != images;
}

class PauseOverlay extends StatelessWidget {
  const PauseOverlay({
    required this.vsBot,
    required this.blue,
    required this.red,
    required this.onResume,
    required this.onRestart,
    required this.onMenu,
    super.key,
  });

  final bool vsBot;
  final int blue;
  final int red;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final theme = GameThemeScope.of(context);
    final l10n = AppLocalizations.of(context);
    // Single sticky note for both modes (mockup C).
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          StickerAssets.overlayDim,
          fit: BoxFit.cover,
          gaplessPlayback: true,
        ),
        Center(
          child: Transform.rotate(
            angle: 2.5 * math.pi / 180,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300, maxHeight: 480),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: 280,
                  child: Stack(
                alignment: Alignment.topCenter,
                clipBehavior: Clip.none,
                children: [
                  Image.asset(
                    StickerAssets.panelSticky,
                    width: 280,
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                  ),
                  Positioned(
                    top: -36,
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        Image.asset(
                          StickerAssets.mascotDuoSm,
                          width: 140,
                          fit: BoxFit.contain,
                          gaplessPlayback: true,
                        ),
                        Positioned(
                          top: 8,
                          child: Image.asset(
                            StickerAssets.tapeWhite,
                            width: 56,
                            fit: BoxFit.contain,
                            gaplessPlayback: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(28, 100, 28, 36),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.paused,
                          style: theme.display(29, color: theme.ink),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.pauseScore(blue, red),
                          style: theme.body(15, weight: FontWeight.w600),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ImageButton(
                          normal: StickerAssets.btnPillGold,
                          pressed: StickerAssets.btnPillGoldPressed,
                          onPressed: onResume,
                          height: 52,
                          centerSlice: StickerAssets.pillSlice,
                          contentPadding: StickerAssets.pillPad,
                          pressedContentPadding: StickerAssets.pillPressedPad,
                          semanticLabel: l10n.resume,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                StickerAssets.iconPlay,
                                width: 16,
                                height: 18,
                                gaplessPlayback: true,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l10n.resume,
                                style: theme.body(17, color: theme.ink),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: ImageButton(
                                normal: StickerAssets.btnPillSmCream,
                                pressed: StickerAssets.btnPillSmCreamPressed,
                                onPressed: onRestart,
                                height: 44,
                                centerSlice: StickerAssets.pillSmSlice,
                                contentPadding: StickerAssets.pillSmPad,
                                pressedContentPadding:
                                    StickerAssets.pillSmPressedPad,
                                semanticLabel: l10n.restart,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Image.asset(
                                      StickerAssets.iconReset,
                                      width: 16,
                                      gaplessPlayback: true,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        l10n.restart,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.body(14),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ImageButton(
                                normal: StickerAssets.btnPillSmCream,
                                pressed: StickerAssets.btnPillSmCreamPressed,
                                onPressed: onMenu,
                                height: 44,
                                centerSlice: StickerAssets.pillSmSlice,
                                contentPadding: StickerAssets.pillSmPad,
                                pressedContentPadding:
                                    StickerAssets.pillSmPressedPad,
                                semanticLabel: l10n.menu,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Image.asset(
                                      StickerAssets.iconHome,
                                      width: 16,
                                      gaplessPlayback: true,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        l10n.menu,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.body(14),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Winner and loser halves. Buttons stay locked for [lock] so a tap that was
/// meant for the puck does not skip the result.
class MatchEndOverlay extends StatefulWidget {
  const MatchEndOverlay({
    required this.winner,
    required this.blue,
    required this.red,
    required this.vsBot,
    required this.onRematch,
    this.onShown,
    required this.onMenu,
    this.difficultyLabel,
    this.lock = const Duration(milliseconds: 800),
    super.key,
  });

  final Side winner;
  final int blue;
  final int red;
  final bool vsBot;
  final VoidCallback onRematch;
  final VoidCallback? onShown;
  final VoidCallback onMenu;
  final String? difficultyLabel;
  final Duration lock;

  @override
  State<MatchEndOverlay> createState() => _MatchEndOverlayState();
}

class _MatchEndOverlayState extends State<MatchEndOverlay>
    with SingleTickerProviderStateMixin {
  Timer? _unlock;
  var _open = false;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..forward();
  late final CurvedAnimation _in = CurvedAnimation(
    parent: _c,
    curve: const Interval(0, 0.2, curve: Curves.easeOutBack),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onShown?.call();
    });
    _unlock = Timer(widget.lock, () {
      if (mounted) setState(() => _open = true);
    });
  }

  @override
  void dispose() {
    _unlock?.cancel();
    _in.dispose();
    _c.dispose();
    super.dispose();
  }

  Widget _scorePair(
    BuildContext context, {
    required int left,
    required int right,
    required String leftLabel,
    required String rightLabel,
    required bool leftRed,
  }) {
    final theme = GameThemeScope.of(context);
    Widget box(int value, bool red, String label) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 64,
            height: 52,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  red ? StickerAssets.scoreBoxRed : StickerAssets.scoreBoxBlue,
                  fit: BoxFit.fill,
                  gaplessPlayback: true,
                ),
                Text(
                  '$value',
                  style: theme.number(36, color: Colors.white).copyWith(
                    shadows: const [
                      Shadow(color: Color(0xFF3A2E2A), offset: Offset(1.5, 1.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: theme.body(13, weight: FontWeight.w900)),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        box(left, leftRed, leftLabel),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text('–', style: theme.body(28)),
        ),
        box(right, !leftRed, rightLabel),
      ],
    );
  }

  Widget _botResult(BuildContext context) {
    final theme = GameThemeScope.of(context);
    final l10n = AppLocalizations.of(context);
    final won = widget.winner == Side.red;
    final level = widget.difficultyLabel ?? '';
    return ScaleTransition(
      scale: _in,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            won ? StickerAssets.bgResultWin : StickerAssets.bgResultLose,
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
            gaplessPlayback: true,
          ),
          if (won)
            Image.asset(
              StickerAssets.overlayConfettiWin,
              fit: BoxFit.cover,
              gaplessPlayback: true,
            )
          else
            Image.asset(
              StickerAssets.overlayConfettiLose,
              fit: BoxFit.cover,
              gaplessPlayback: true,
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Column(
                children: [
                  OutlinedText(
                    won ? l10n.youWinShout : l10n.closeOne,
                    size: 48,
                    color: won ? theme.red : theme.blue,
                    stroke: 6,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: theme.blue,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: theme.ink, width: 2),
                    ),
                    child: Text(
                      won
                          ? l10n.vsBotBadge(level)
                          : l10n.wonRematch(l10n.bot),
                      style: theme.body(13, color: Colors.white),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          Transform.rotate(
                            angle: (won ? -4 : 5) * math.pi / 180,
                            child: SizedBox(
                              width: 200,
                              child: Stack(
                                alignment: Alignment.bottomCenter,
                                children: [
                                  Image.asset(
                                    won
                                        ? StickerAssets.polaroidWin
                                        : StickerAssets.polaroidLose,
                                    fit: BoxFit.contain,
                                    gaplessPlayback: true,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 14),
                                    child: Text(
                                      won
                                          ? l10n.champion
                                          : l10n.botWonCaption,
                                      style: theme.display(18, color: theme.ink),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (!won)
                            Positioned(
                              left: -10,
                              bottom: 10,
                              child: Image.asset(
                                StickerAssets.mascotRedSad,
                                width: 90,
                                gaplessPlayback: true,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  _scorePair(
                    context,
                    left: widget.red,
                    right: widget.blue,
                    leftLabel: l10n.you,
                    rightLabel: l10n.botLabel,
                    leftRed: true,
                  ),
                  const SizedBox(height: 14),
                  ImageButton(
                    normal: StickerAssets.btnPillRed,
                    pressed: StickerAssets.btnPillRedPressed,
                    onPressed: _open ? widget.onRematch : null,
                    height: 54,
                    centerSlice: StickerAssets.pillSlice,
                    contentPadding: StickerAssets.pillPad,
                    pressedContentPadding: StickerAssets.pillPressedPad,
                    semanticLabel: won ? l10n.playAgain : l10n.rematch,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          StickerAssets.iconReset,
                          width: 18,
                          color: Colors.white,
                          colorBlendMode: BlendMode.srcIn,
                          gaplessPlayback: true,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          won ? l10n.playAgain : l10n.rematch,
                          style: theme.body(17, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  ImageButton(
                    normal: StickerAssets.btnPillCream,
                    pressed: StickerAssets.btnPillCreamPressed,
                    onPressed: _open ? widget.onMenu : null,
                    height: 48,
                    centerSlice: StickerAssets.pillSlice,
                    contentPadding: StickerAssets.pillPad,
                    pressedContentPadding: StickerAssets.pillPressedPad,
                    semanticLabel: l10n.menu,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          StickerAssets.iconHome,
                          width: 18,
                          gaplessPlayback: true,
                        ),
                        const SizedBox(width: 8),
                        Text(l10n.menu, style: theme.body(16)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _twoPlayerHalf(BuildContext context, Side reader) {
    final theme = GameThemeScope.of(context);
    final l10n = AppLocalizations.of(context);
    final won = reader == widget.winner;
    final mine = reader == Side.blue ? widget.blue : widget.red;
    final theirs = reader == Side.blue ? widget.red : widget.blue;
    final color = theme.side(reader);
    return ScaleTransition(
      scale: _in,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            won ? StickerAssets.bgResultWin : StickerAssets.bgResultLose,
            fit: BoxFit.cover,
            gaplessPlayback: true,
          ),
          Image.asset(
            won
                ? StickerAssets.overlayConfettiWin
                : StickerAssets.overlayConfettiLose,
            fit: BoxFit.cover,
            gaplessPlayback: true,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                OutlinedText(
                  won ? l10n.youWinShout : l10n.closeOne,
                  size: 36,
                  color: color,
                  stroke: 5,
                ),
                Text(
                  '$mine – $theirs',
                  style: theme.number(40, color: color).copyWith(
                    shadows: [
                      Shadow(color: theme.ink, offset: const Offset(1.5, 1.5)),
                    ],
                  ),
                ),
                Text(
                  won
                      ? l10n.winner(sideName(l10n, widget.winner, vsBot: false))
                      : l10n.wonRematch(
                          sideName(l10n, widget.winner, vsBot: false),
                        ),
                  style: theme.body(13, weight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
                Expanded(
                  child: Center(
                    child: Image.asset(
                      won
                          ? (reader == Side.red
                                ? StickerAssets.mascotRedTrophy
                                : StickerAssets.mascotBlueTrophy)
                          : (reader == Side.red
                                ? StickerAssets.mascotRedSad
                                : StickerAssets.mascotBlueSad),
                      height: 110,
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: ImageButton(
                        normal: reader == Side.red
                            ? StickerAssets.btnPillRed
                            : StickerAssets.btnPillBlue,
                        pressed: reader == Side.red
                            ? StickerAssets.btnPillRedPressed
                            : StickerAssets.btnPillBluePressed,
                        onPressed: _open ? widget.onRematch : null,
                        height: 44,
                        centerSlice: StickerAssets.pillSlice,
                        contentPadding: StickerAssets.pillPad,
                        pressedContentPadding: StickerAssets.pillPressedPad,
                        semanticLabel: l10n.playAgain,
                        child: Text(
                          l10n.playAgain,
                          style: theme.body(15, color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ImageButton(
                      normal: StickerAssets.btnBack,
                      pressed: StickerAssets.btnBack,
                      onPressed: _open ? widget.onMenu : null,
                      height: 44,
                      width: 44,
                      semanticLabel: l10n.menu,
                      child: Image.asset(
                        StickerAssets.iconHome,
                        width: 18,
                        gaplessPlayback: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = GameThemeScope.of(context);
    final l10n = AppLocalizations.of(context);
    if (widget.vsBot) return _botResult(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        Column(
          children: [
            Expanded(
              child: RotatedBox(
                quarterTurns: 2,
                child: _twoPlayerHalf(context, Side.blue),
              ),
            ),
            Expanded(child: _twoPlayerHalf(context, Side.red)),
          ],
        ),
        Center(
          child: Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.gold,
              border: Border.all(color: theme.ink, width: 3),
            ),
            child: Text(l10n.vs, style: theme.number(22, color: theme.ink)),
          ),
        ),
      ],
    );
  }
}
