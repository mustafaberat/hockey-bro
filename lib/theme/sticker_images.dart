import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import 'sticker_assets.dart';

/// Decoded match sprites for [canvas.drawImageRect].
class StickerPieceImages {
  StickerPieceImages._({
    required this.rink,
    required this.malletBlue,
    required this.malletRed,
    required this.puck,
    required this.puckTrail,
  });

  final ui.Image rink;
  final ui.Image malletBlue;
  final ui.Image malletRed;
  final ui.Image puck;
  final ui.Image puckTrail;

  static Future<StickerPieceImages> load() async {
    Future<ui.Image> one(String path) async {
      final data = await rootBundle.load(path);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      return frame.image;
    }

    final loaded = await Future.wait([
      one(StickerAssets.rink),
      one(StickerAssets.malletBlue),
      one(StickerAssets.malletRed),
      one(StickerAssets.puck),
      one(StickerAssets.puckTrail),
    ]);
    return StickerPieceImages._(
      rink: loaded[0],
      malletBlue: loaded[1],
      malletRed: loaded[2],
      puck: loaded[3],
      puckTrail: loaded[4],
    );
  }
}
