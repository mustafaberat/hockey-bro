// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'HockeyBro';

  @override
  String get tagline => 'Tokmağını sürükle. Diski it.';

  @override
  String get play => 'Oyna';

  @override
  String get howToPlay => 'Nasıl oynanır';

  @override
  String get settings => 'Ayarlar';

  @override
  String get howToLine => 'Tokmağını sürükle. Diski öteki kaleye it.';

  @override
  String get skip => 'Geç';

  @override
  String get close => 'Kapat';

  @override
  String get blue => 'Mavi';

  @override
  String get red => 'Kırmızı';

  @override
  String firstTo(int count) {
    return 'İlk $count gol';
  }

  @override
  String get ready => 'Hazır';

  @override
  String get goal => 'Gol';

  @override
  String winner(String name) {
    return '$name kazandı';
  }

  @override
  String get rematch => 'Rövanş!';

  @override
  String get home => 'Ana sayfa';

  @override
  String get pause => 'Durdur';

  @override
  String get paused => 'Duraklatıldı';

  @override
  String get resume => 'Devam et';

  @override
  String get restart => 'Yeniden';

  @override
  String get language => 'Dil';

  @override
  String get music => 'Müzik';

  @override
  String get vibration => 'Titreşim';

  @override
  String get privacy => 'Gizlilik';

  @override
  String get about => 'Hakkında';

  @override
  String versionLabel(String version) {
    return 'Sürüm $version';
  }

  @override
  String get deviceLanguage => 'Cihaz dili';

  @override
  String get privacyError => 'Gizlilik sayfası açılmadı. Tekrar dene.';

  @override
  String tapSide(String name, int score) {
    return '$name, $score. Sürükle';
  }

  @override
  String get youWin => 'Kazandın';

  @override
  String get robotWins => 'Robot kazandı';

  @override
  String get onePlayer => '1 Oyuncu';

  @override
  String get twoPlayers => '2 Oyuncu';

  @override
  String get difficulty => 'Zorluk';

  @override
  String get easy => 'Kolay';

  @override
  String get normal => 'Orta';

  @override
  String get hard => 'Zor';

  @override
  String get start => 'Başla';

  @override
  String get adSlot => 'Reklam';

  @override
  String get logoTop => 'HOCKEY';

  @override
  String get logoBottom => 'BRO';

  @override
  String get slogan => 'Bir telefon. İki kardeş. Bir kazanan.';

  @override
  String get onePlayerHint => 'Bota karşı';

  @override
  String get twoPlayersHint => 'Aynı telefonda, karşılıklı';

  @override
  String get goalShout => 'GOL!';

  @override
  String get bringPuck => 'Topu getir';

  @override
  String scoredBy(String name) {
    return '$name attı!';
  }

  @override
  String botTag(String level) {
    return 'BOT · $level';
  }

  @override
  String get youTag => 'SEN';

  @override
  String get menu => 'Menü';

  @override
  String get playAgain => 'Tekrar oyna';

  @override
  String get youWinShout => 'Kazandın!';

  @override
  String get closeOne => 'Az kaldı!';

  @override
  String wonRematch(String name) {
    return '$name kazandı · Rövanş?';
  }

  @override
  String get bot => 'Bot';

  @override
  String get you => 'SEN';

  @override
  String get botLabel => 'BOT';

  @override
  String get champion => 'Şampiyon!';

  @override
  String get botWonCaption => 'Bot kazandı';

  @override
  String pauseScore(int blue, int red) {
    return 'Mavi $blue – $red Kırmızı';
  }

  @override
  String get howToDrag => 'Tokmağını sürükle.';

  @override
  String get howToPush => 'Diski öteki kaleye it.';

  @override
  String get stepDrag => 'Sürükle';

  @override
  String get stepPush => 'İt';

  @override
  String vsBotBadge(String level) {
    return 'Bota karşı · $level';
  }

  @override
  String get vs => 'VS';
}
