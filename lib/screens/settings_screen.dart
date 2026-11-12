import '../analytics/analytics_events.dart';
import '../analytics/analytics_service.dart';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_scope.dart';
import '../components/comic.dart';
import '../components/nine_slice.dart';
import '../config/app_config.dart';
import '../l10n/app_localizations.dart';
import '../services/settings_service.dart';
import '../theme/game_theme.dart';
import '../theme/sticker_assets.dart';
import 'about_screen.dart';
import 'how_to_play_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) {
        setState(() => _version = '${info.version}+${info.buildNumber}');
      }
    }).catchError((_) {});
  }

  Future<void> _privacy() async {
    final l10n = AppLocalizations.of(context);
    final opened = await launchUrl(
      Uri.parse(AppIdentity.privacyUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.privacyError)));
    }
  }

  void _open(Widget page, {bool dialog = false}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(fullscreenDialog: dialog, builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = GameThemeScope.of(context);
    final settings = AppScope.of(context).settings;
    final divider = Divider(
      height: 1,
      thickness: 1.5,
      indent: 14,
      endIndent: 14,
      color: theme.ink.withValues(alpha: 0.12),
    );
    return ComicPage(
      title: l10n.settings,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _Panel(
            children: [
              _Row(
                iconAsset: StickerAssets.iconGlobe,
                label: l10n.language,
                trailing: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: settings.language ?? '',
                    style: theme.body(14, weight: FontWeight.w600),
                    dropdownColor: theme.card,
                    borderRadius: BorderRadius.circular(12),
                    items: [
                      DropdownMenuItem(
                        value: '',
                        child: Text(l10n.deviceLanguage),
                      ),
                      for (final code in SettingsService.supportedLanguages)
                        DropdownMenuItem(
                          value: code,
                          child: Text(SettingsService.languageNames[code]!),
                        ),
                    ],
                    onChanged: (value) => settings.setLanguage(
                      value == null || value.isEmpty ? null : value,
                    ),
                  ),
                ),
              ),
              divider,
              _Row(
                iconAsset: StickerAssets.iconMusic,
                label: l10n.music,
                trailing: _Toggle(
                  value: settings.music,
                  onChanged: (value) async {
                    await settings.setMusic(value);
                    if (!context.mounted) return;
                    await AppScope.read(context).audio.setEnabled(value);
                  },
                ),
              ),
              divider,
              _Row(
                iconAsset: StickerAssets.iconVibe,
                label: l10n.vibration,
                trailing: _Toggle(
                  value: settings.haptics,
                  onChanged: settings.setHaptics,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _Panel(
            children: [
              _Row(
                iconAsset: StickerAssets.iconQuestion,
                label: l10n.howToPlay,
                showChev: true,
                onTap: () {
                  AnalyticsService.instance.logHowToPlayOpen(
                    source: AnalyticsValues.sourceSettings,
                  );
                  _open(const HowToPlayScreen(), dialog: true);
                },
              ),
              divider,
              _Row(
                iconAsset: StickerAssets.iconShield,
                label: l10n.privacy,
                showChev: true,
                onTap: _privacy,
              ),
              divider,
              _Row(
                iconAsset: StickerAssets.iconInfo,
                label: l10n.about,
                showChev: true,
                onTap: () => _open(const AboutScreen()),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Center(
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Image.asset(
                  StickerAssets.mascotDuoSm,
                  width: 160,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                ),
                Positioned(
                  right: -4,
                  top: 8,
                  child: Image.asset(StickerAssets.doodleStar, width: 18),
                ),
                Positioned(
                  left: 0,
                  bottom: 20,
                  child: Image.asset(StickerAssets.doodlePlus, width: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.appTitle,
            textAlign: TextAlign.center,
            style: theme.display(22, color: theme.red),
          ),
          Text(
            AppIdentity.developer,
            textAlign: TextAlign.center,
            style: theme.body(14, weight: FontWeight.w600),
          ),
          if (_version.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              l10n.versionLabel(_version),
              textAlign: TextAlign.center,
              style: theme.body(12, weight: FontWeight.w600, color: theme.subtle),
            ),
          ],
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return NineSlice(
      asset: StickerAssets.panelCard,
      centerSlice: StickerAssets.panelCardSlice,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(children: children),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Image.asset(
            value ? StickerAssets.toggleOn : StickerAssets.toggleOff,
            width: 41,
            height: 23,
            gaplessPlayback: true,
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.iconAsset,
    required this.label,
    this.trailing,
    this.onTap,
    this.showChev = false,
  });

  final String iconAsset;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChev;

  @override
  Widget build(BuildContext context) {
    final theme = GameThemeScope.of(context);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Image.asset(
                iconAsset,
                width: 22,
                height: 22,
                gaplessPlayback: true,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: theme.body(17, weight: FontWeight.w900),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ?trailing,
              if (showChev && trailing == null)
                Image.asset(
                  StickerAssets.iconChev,
                  width: 10,
                  height: 17,
                  gaplessPlayback: true,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
