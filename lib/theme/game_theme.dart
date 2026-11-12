/// Look of the whole game. Screens and painters read every color, outline
/// width, shadow offset and font from a [GameTheme], never from literals, so
/// a new look is just a new [GameTheme] value.
library;

import 'package:flutter/material.dart';

import '../engine/table.dart';

enum GameThemeId { sticker }

@immutable
class GameTheme {
  const GameTheme({
    required this.id,
    required this.ink,
    required this.backgroundTop,
    required this.background,
    required this.backgroundDot,
    required this.rink,
    required this.rinkDot,
    required this.line,
    required this.blue,
    required this.blueLight,
    required this.blueText,
    required this.red,
    required this.redLight,
    required this.redText,
    required this.puck,
    required this.primary,
    required this.card,
    required this.surface,
    required this.subtle,
    required this.dim,
    required this.gold,
    required this.confetti,
    required this.displayFont,
    required this.bodyFont,
    required this.numberFont,
    this.outline = 2.3,
    this.shadow = 3.3,
    this.radius = 15,
  });

  final GameThemeId id;

  /// Outlines, hard shadows and dark text.
  final Color ink;
  final Color backgroundTop;
  final Color background;
  final Color backgroundDot;
  final Color rink;
  final Color rinkDot;
  final Color line;
  final Color blue;
  final Color blueLight;
  final Color blueText;
  final Color red;
  final Color redLight;
  final Color redText;
  final Color puck;

  /// Main "go on" action (Resume).
  final Color primary;
  final Color card;
  final Color surface;
  final Color subtle;
  final Color dim;
  final Color gold;
  final List<Color> confetti;
  final String displayFont;
  final String bodyFont;
  final String numberFont;

  /// Base outline width in logical pixels.
  final double outline;

  /// Base hard-shadow offset in logical pixels.
  final double shadow;
  final double radius;

  Color side(Side side) => side == Side.blue ? blue : red;
  Color sideLight(Side side) => side == Side.blue ? blueLight : redLight;
  Color sideText(Side side) => side == Side.blue ? blueText : redText;

  /// Paytone One headlines.
  TextStyle display(double size, {Color? color, bool shadow = false}) {
    return TextStyle(
      fontFamily: displayFont,
      fontWeight: FontWeight.w400,
      fontSize: size,
      height: 1.05,
      color: color ?? ink,
      shadows: shadow
          ? [
              Shadow(
                color: const Color(0x55000000),
                offset: Offset(0, size * 0.06),
                blurRadius: size * 0.08,
              ),
            ]
          : null,
    );
  }

  /// Nunito body / buttons. Use [FontWeight.w900] for Black, [w600] SemiBold.
  TextStyle body(
    double size, {
    Color? color,
    FontWeight weight = FontWeight.w900,
  }) {
    return TextStyle(
      fontFamily: bodyFont,
      fontWeight: weight,
      fontSize: size,
      height: 1.2,
      color: color ?? ink,
    );
  }

  /// Luckiest Guy numbers / GOL! — always w400.
  TextStyle number(double size, {Color? color}) {
    return TextStyle(
      fontFamily: numberFont,
      fontWeight: FontWeight.w400,
      fontSize: size,
      height: 1.0,
      color: color ?? ink,
    );
  }
}

abstract final class GameThemes {
  /// C · Sticker Defter. Cream notebook, sticker mascots, polaroid results.
  static const GameTheme sticker = GameTheme(
    id: GameThemeId.sticker,
    ink: Color(0xFF3A2E2A),
    backgroundTop: Color(0xFFFFF1CF),
    background: Color(0xFFFFF1CF),
    backgroundDot: Color(0xFFF2DDA8),
    rink: Color(0xFFFFFFFF),
    rinkDot: Color(0x29F2DDA8),
    line: Color(0xFFFFB84D),
    blue: Color(0xFF4D8DFF),
    blueLight: Color(0xFF8BB4FF),
    blueText: Color(0xFF4D8DFF),
    red: Color(0xFFFF6B6B),
    redLight: Color(0xFFFF9B9B),
    redText: Color(0xFFFF6B6B),
    puck: Color(0xFFFFC93C),
    primary: Color(0xFF3CC46A),
    card: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    subtle: Color(0xFF3A2E2A),
    dim: Color(0x783A2E2A),
    gold: Color(0xFFFFC93C),
    confetti: [
      Color(0xFFFF6B6B),
      Color(0xFF4D8DFF),
      Color(0xFFFFC93C),
      Color(0xFF3CC46A),
      Color(0xFFFFB84D),
      Color(0xFFFFFFFF),
    ],
    displayFont: 'PaytoneOne',
    bodyFont: 'Nunito',
    numberFont: 'LuckiestGuy',
  );

  static const GameTheme fallback = sticker;

  static GameTheme byId(GameThemeId id) => switch (id) {
    GameThemeId.sticker => sticker,
  };
}

/// Hands the active [GameTheme] down the tree.
class GameThemeScope extends InheritedWidget {
  const GameThemeScope({required this.theme, required super.child, super.key});

  final GameTheme theme;

  static GameTheme of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GameThemeScope>()?.theme ??
      GameThemes.fallback;

  @override
  bool updateShouldNotify(GameThemeScope oldWidget) => oldWidget.theme != theme;
}
