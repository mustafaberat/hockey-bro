import 'package:flutter/material.dart';

import '../analytics/analytics_events.dart';
import '../analytics/analytics_service.dart';
import '../app_scope.dart';
import '../components/banner_slot.dart';
import '../components/image_button.dart';
import '../components/nine_slice.dart';
import '../components/notebook_bg.dart';
import '../engine/robot.dart';
import '../l10n/app_localizations.dart';
import '../theme/game_theme.dart';
import '../theme/sticker_assets.dart';
import 'how_to_play_screen.dart';
import 'match_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({@visibleForTesting this.storeShot = false, super.key});

  /// Store screenshots hide the ad slot. The slogan stays.
  final bool storeShot;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  var _askedHowTo = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final path in StickerAssets.precache) {
        precacheImage(AssetImage(path), context);
      }
      _openFirstHowTo();
    });
  }

  void _openFirstHowTo() {
    if (!mounted || _askedHowTo) return;
    if (AppScope.read(context).settings.onboardingDone) return;
    _askedHowTo = true;
    _howTo(firstRun: true);
  }

  void _howTo({bool firstRun = false}) {
    AnalyticsService.instance.logHowToPlayOpen(
      source: firstRun
          ? AnalyticsValues.sourceFirstRun
          : AnalyticsValues.sourceHome,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => HowToPlayScreen(firstRun: firstRun),
      ),
    );
  }

  Future<void> _play({Difficulty? difficulty}) async {
    await AppScope.read(context).audio.play();
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MatchScreen(difficulty: difficulty),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = GameThemeScope.of(context);
    final settings = AppScope.of(context).settings;
    return Scaffold(
      backgroundColor: theme.background,
      body: NotebookBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final hScale = (box.maxHeight / 640).clamp(0.72, 1.0);
                    final wScale = (box.maxWidth / 360).clamp(0.75, 1.1);
                    final scale = hScale < wScale ? hScale : wScale;
                    return Padding(
                      padding: EdgeInsets.fromLTRB(
                        16 * wScale,
                        4 * scale,
                        16 * wScale,
                        4 * scale,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Semantics(
                            label: '${l10n.logoTop} ${l10n.logoBottom}',
                            child: Center(
                              child: Image.asset(
                                StickerAssets.logoHockeybro,
                                height: 88 * scale,
                                fit: BoxFit.contain,
                                gaplessPlayback: true,
                                filterQuality: FilterQuality.medium,
                              ),
                            ),
                          ),
                          SizedBox(height: 4 * scale),
                          Text(
                            l10n.slogan,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.body(
                              12 * scale,
                              weight: FontWeight.w600,
                              color: theme.ink,
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: Image.asset(
                                StickerAssets.mascotDuo,
                                height: double.infinity,
                                fit: BoxFit.contain,
                                gaplessPlayback: true,
                                filterQuality: FilterQuality.medium,
                              ),
                            ),
                          ),
                          _ModeButton(
                            title: l10n.onePlayer,
                            subtitle: l10n.onePlayerHint,
                            iconAsset: StickerAssets.iconRobot,
                            red: true,
                            height: (58 * scale).clamp(48.0, 64.0),
                            onPressed: () =>
                                _play(difficulty: settings.difficulty),
                          ),
                          SizedBox(height: 6 * scale),
                          _DifficultyPicker(
                            value: settings.difficulty,
                            labels: {
                              Difficulty.easy: l10n.easy,
                              Difficulty.normal: l10n.normal,
                              Difficulty.hard: l10n.hard,
                            },
                            height: (40 * scale).clamp(36.0, 44.0),
                            onChanged: settings.setDifficulty,
                          ),
                          SizedBox(height: 6 * scale),
                          _ModeButton(
                            title: l10n.twoPlayers,
                            subtitle: l10n.twoPlayersHint,
                            iconAsset: StickerAssets.iconPeople,
                            red: false,
                            height: (58 * scale).clamp(48.0, 64.0),
                            onPressed: () => _play(),
                          ),
                          SizedBox(height: 6 * scale),
                          Row(
                            children: [
                              Expanded(
                                child: ImageButton(
                                  normal: StickerAssets.btnPillSmCream,
                                  pressed: StickerAssets.btnPillSmCreamPressed,
                                  onPressed: () {
                                    AnalyticsService.instance.logSettingsOpen();
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => const SettingsScreen(),
                                      ),
                                    );
                                  },
                                  height: (40 * scale).clamp(36.0, 44.0),
                                  centerSlice: StickerAssets.pillSmSlice,
                                  contentPadding: StickerAssets.pillSmPad,
                                  pressedContentPadding:
                                      StickerAssets.pillSmPressedPad,
                                  semanticLabel: l10n.settings,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Image.asset(
                                        StickerAssets.iconGear,
                                        width: 15 * scale,
                                        height: 15 * scale,
                                        gaplessPlayback: true,
                                      ),
                                      SizedBox(width: 5 * scale),
                                      Flexible(
                                        child: Text(
                                          l10n.settings,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.body(
                                            13 * scale,
                                            weight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(width: 8 * scale),
                              Expanded(
                                child: ImageButton(
                                  normal: StickerAssets.btnPillSmCream,
                                  pressed: StickerAssets.btnPillSmCreamPressed,
                                  onPressed: _howTo,
                                  height: (40 * scale).clamp(36.0, 44.0),
                                  centerSlice: StickerAssets.pillSmSlice,
                                  contentPadding: StickerAssets.pillSmPad,
                                  pressedContentPadding:
                                      StickerAssets.pillSmPressedPad,
                                  semanticLabel: l10n.howToPlay,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Image.asset(
                                        StickerAssets.iconQuestion,
                                        width: 14 * scale,
                                        height: 14 * scale,
                                        gaplessPlayback: true,
                                      ),
                                      SizedBox(width: 5 * scale),
                                      Flexible(
                                        child: Text(
                                          l10n.howToPlay,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.body(
                                            13 * scale,
                                            weight: FontWeight.w900,
                                          ),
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
                    );
                  },
                ),
              ),
              if (!widget.storeShot) const BannerSlot(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.title,
    required this.subtitle,
    required this.iconAsset,
    required this.red,
    required this.onPressed,
    required this.height,
  });

  final String title;
  final String subtitle;
  final String iconAsset;
  final bool red;
  final VoidCallback onPressed;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = GameThemeScope.of(context);
    return ImageButton(
      normal: red ? StickerAssets.btnPillRed : StickerAssets.btnPillBlue,
      pressed: red
          ? StickerAssets.btnPillRedPressed
          : StickerAssets.btnPillBluePressed,
      onPressed: onPressed,
      height: height,
      centerSlice: StickerAssets.pillSlice,
      contentPadding: StickerAssets.pillPad,
      pressedContentPadding: StickerAssets.pillPressedPad,
      semanticLabel: '$title. $subtitle',
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Image.asset(
                StickerAssets.iconCircle,
                width: height * 0.55,
                height: height * 0.55,
                gaplessPlayback: true,
              ),
              Image.asset(
                iconAsset,
                width: height * 0.28,
                height: height * 0.28,
                color: Colors.white,
                colorBlendMode: BlendMode.srcIn,
                gaplessPlayback: true,
              ),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.body(
                    height * 0.34,
                    color: Colors.white,
                    weight: FontWeight.w900,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.body(
                    height * 0.2,
                    color: Colors.white,
                    weight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DifficultyPicker extends StatelessWidget {
  const _DifficultyPicker({
    required this.value,
    required this.labels,
    required this.onChanged,
    required this.height,
  });

  final Difficulty value;
  final Map<Difficulty, String> labels;
  final ValueChanged<Difficulty> onChanged;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = GameThemeScope.of(context);
    return NineSlice(
      asset: StickerAssets.panelRow,
      centerSlice: StickerAssets.panelRowSlice,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          for (final level in Difficulty.values)
            Expanded(
              child: Semantics(
                button: true,
                selected: level == value,
                label: labels[level],
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(level),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: level == value
                        ? NineSlice(
                            asset: StickerAssets.segSelected,
                            centerSlice: StickerAssets.segSlice,
                            child: Center(
                              child: Text(
                                labels[level]!,
                                maxLines: 1,
                                style: theme.body(
                                  height * 0.36,
                                  color: Colors.white,
                                  weight: FontWeight.w900,
                                ),
                              ),
                            ),
                          )
                        : Center(
                            child: Text(
                              labels[level]!,
                              maxLines: 1,
                              style: theme.body(
                                height * 0.36,
                                color: theme.ink.withValues(alpha: 0.55),
                                weight: FontWeight.w900,
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
