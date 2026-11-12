/// Rink drawing. The rink itself never moves, so it lives in its own cached
/// layer ([RinkPainter]); mallets, puck and hit effects repaint every frame
/// from a [Listenable] ([PiecesPainter]) without rebuilding any widgets.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../engine/table.dart';
import 'game_theme.dart';
import 'sticker_assets.dart';
import 'sticker_images.dart';

class TableFit {
  TableFit(Size size)
    : scale = math.min(
        size.width / TableGeom.width,
        size.height / TableGeom.height,
      ),
      ox =
          (size.width -
              TableGeom.width *
                  math.min(
                    size.width / TableGeom.width,
                    size.height / TableGeom.height,
                  )) /
          2,
      oy =
          (size.height -
              TableGeom.height *
                  math.min(
                    size.width / TableGeom.width,
                    size.height / TableGeom.height,
                  )) /
          2;

  final double scale;
  final double ox;
  final double oy;

  Offset of(double x, double y) => Offset(ox + x * scale, oy + y * scale);

  /// The visible playing surface (inside the rail).
  Rect get ice => Rect.fromPoints(
    of(TableGeom.rail, TableGeom.rail),
    of(TableGeom.width - TableGeom.rail, TableGeom.height - TableGeom.rail),
  );

  /// Full table rect including rails (maps to rink.png).
  Rect get board => Rect.fromPoints(
    of(0, 0),
    of(TableGeom.width, TableGeom.height),
  );
}

/// Static rink: raster [StickerAssets.rink] when images are loaded.
class RinkPainter extends CustomPainter {
  const RinkPainter(this.theme, {this.images});

  final GameTheme theme;
  final StickerPieceImages? images;

  @override
  void paint(Canvas canvas, Size size) =>
      paintRink(canvas, size, theme, images: images);

  @override
  bool shouldRepaint(RinkPainter oldDelegate) =>
      oldDelegate.theme != theme || oldDelegate.images != images;
}

void paintRink(
  Canvas canvas,
  Size size,
  GameTheme theme, {
  StickerPieceImages? images,
}) {
  final fit = TableFit(size);
  if (fit.scale <= 0) return;
  final img = images?.rink;
  if (img != null) {
    final src = Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble());
    canvas.drawImageRect(img, src, fit.board, Paint());
    return;
  }
  // Fallback vector rink (howto before images load / tests).
  final k = fit.scale;
  final ink = theme.ink;
  final o = theme.outline;
  final ice = fit.ice;
  final rrect = RRect.fromRectAndRadius(ice, Radius.circular(k * 0.09));
  canvas.drawRRect(rrect, Paint()..color = theme.rink);
  canvas.save();
  canvas.clipRRect(rrect);
  final cy = fit.of(0, TableGeom.centerY).dy;
  final lineH = k * 0.018;
  canvas.drawRect(
    Rect.fromLTRB(ice.left, cy - lineH / 2, ice.right, cy + lineH / 2),
    Paint()..color = theme.line,
  );
  final center = fit.of(TableGeom.centerX, TableGeom.centerY);
  canvas.drawCircle(
    center,
    k * 0.2,
    Paint()
      ..color = theme.line
      ..style = PaintingStyle.stroke
      ..strokeWidth = k * 0.014,
  );
  canvas.restore();
  canvas.drawRRect(
    rrect,
    Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = o * 1.3,
  );
}

class PiecesPainter extends CustomPainter {
  PiecesPainter({
    required this.table,
    required this.theme,
    this.fx,
    this.showPuck = true,
    this.images,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final ValueListenable<TableState> table;
  final GameTheme theme;
  final RinkFx? fx;
  final bool showPuck;
  final StickerPieceImages? images;

  @override
  void paint(Canvas canvas, Size size) {
    final fit = TableFit(size);
    if (fit.scale <= 0) return;
    paintPieces(
      canvas,
      fit,
      table.value,
      theme,
      showPuck: showPuck,
      images: images,
    );
    final effects = fx;
    if (effects != null && effects.active) _paintFx(canvas, fit, effects);
  }

  void _paintFx(Canvas canvas, TableFit fit, RinkFx fx) {
    final k = fit.scale;
    for (final item in fx.items) {
      final t = ((fx.now - item.born) / RinkFx.life).clamp(0.0, 1.0);
      final fade = 1 - t;
      final c = fit.of(item.x, item.y);
      if (item.kind == RinkFxKind.hit) {
        final r0 = k * TableGeom.puckR * 1.2;
        final r = r0 + k * 0.07 * Curves.easeOut.transform(t);
        final paint = Paint()
          ..color = theme.ink.withValues(alpha: fade)
          ..strokeWidth = theme.outline * 0.9
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4 + 0.3;
          final dir = Offset(math.cos(a), math.sin(a));
          canvas.drawLine(c + dir * r, c + dir * (r + k * 0.03 * fade), paint);
        }
      } else {
        final r =
            k * TableGeom.malletR * (1 + 0.6 * Curves.easeOut.transform(t));
        canvas.drawCircle(
          c,
          r,
          Paint()
            ..color = item.color.withValues(alpha: 0.7 * fade)
            ..style = PaintingStyle.stroke
            ..strokeWidth = theme.outline * 1.2,
        );
      }
    }
  }

  @override
  bool shouldRepaint(PiecesPainter oldDelegate) =>
      oldDelegate.table != table ||
      oldDelegate.theme != theme ||
      oldDelegate.fx != fx ||
      oldDelegate.showPuck != showPuck ||
      oldDelegate.images != images;
}

void paintPieces(
  Canvas canvas,
  TableFit fit,
  TableState state,
  GameTheme theme, {
  bool showPuck = true,
  StickerPieceImages? images,
}) {
  final blueR = fit.scale * TableGeom.malletR;
  final redR = fit.scale * TableGeom.malletR;
  if (images != null) {
    paintMalletSprite(
      canvas,
      fit.of(state.blueX, state.blueY),
      blueR,
      images.malletBlue,
    );
    paintMalletSprite(
      canvas,
      fit.of(state.redX, state.redY),
      redR,
      images.malletRed,
    );
  } else {
    paintMallet(
      canvas,
      fit.of(state.blueX, state.blueY),
      blueR,
      Side.blue,
      theme,
    );
    paintMallet(
      canvas,
      fit.of(state.redX, state.redY),
      redR,
      Side.red,
      theme,
    );
  }
  if (!showPuck) return;
  final puck = fit.of(state.puckX, state.puckY);
  final r = fit.scale * TableGeom.puckR;
  final speed = math.sqrt(
    state.puckVx * state.puckVx + state.puckVy * state.puckVy,
  );
  if (state.phase == RinkPhase.live && speed > 0.9 && images != null) {
    paintPuckTrail(canvas, puck, r, state.puckVx, state.puckVy, images.puckTrail);
  } else if (state.phase == RinkPhase.live && speed > 0.9) {
    final back = Offset(-state.puckVx, -state.puckVy) / speed;
    final side = Offset(-back.dy, back.dx);
    final len = r * (0.6 + (speed / TableGeom.maxSpeed).clamp(0.0, 1.0) * 1.2);
    final paint = Paint()
      ..color = theme.ink.withValues(alpha: 0.75)
      ..strokeWidth = theme.outline * 0.8
      ..strokeCap = StrokeCap.round;
    for (final lane in const [-0.55, 0.0, 0.55]) {
      final start = puck + back * (r * 1.5) + side * (r * lane);
      canvas.drawLine(
        start,
        start + back * (lane == 0 ? len * 1.3 : len),
        paint,
      );
    }
  }
  if (images != null) {
    paintPuckSprite(canvas, puck, r, images.puck);
  } else {
    paintPuck(canvas, puck, r, theme);
  }
}

void paintMalletSprite(Canvas canvas, Offset center, double r, ui.Image img) {
  final w = 2 * r * StickerAssets.malletVisual;
  final h = w * img.height / img.width;
  final dst = Rect.fromLTWH(center.dx - w / 2, center.dy - h * 0.55, w, h);
  canvas.drawOval(
    Rect.fromCenter(
      center: center + Offset(r * 0.08, r * 0.28),
      width: w * 0.9,
      height: w * 0.38,
    ),
    Paint()
      ..color = const Color(0x40000000)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.12),
  );
  canvas.drawImageRect(
    img,
    Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
    dst,
    Paint()..filterQuality = FilterQuality.medium,
  );
}

void paintPuckSprite(Canvas canvas, Offset center, double r, ui.Image img) {
  final w = 2 * r * StickerAssets.puckVisual;
  final h = w * img.height / img.width;
  final dst = Rect.fromLTWH(center.dx - w / 2, center.dy - h * 0.5, w, h);
  canvas.drawOval(
    Rect.fromCenter(
      center: center + Offset(r * 0.1, r * 0.35),
      width: w * 0.9,
      height: w * 0.35,
    ),
    Paint()
      ..color = const Color(0x40000000)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.12),
  );
  canvas.drawImageRect(
    img,
    Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
    dst,
    Paint()..filterQuality = FilterQuality.medium,
  );
}

void paintPuckTrail(
  Canvas canvas,
  Offset puck,
  double r,
  double vx,
  double vy,
  ui.Image trail,
) {
  final speed = math.sqrt(vx * vx + vy * vy);
  if (speed < 0.01) return;
  final back = Offset(-vx, -vy) / speed;
  final angle = math.atan2(back.dy, back.dx);
  final w = r * 3.2;
  final h = w * trail.height / trail.width;
  final center = puck + back * (r * 1.6);
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(angle);
  canvas.drawImageRect(
    trail,
    Rect.fromLTWH(0, 0, trail.width.toDouble(), trail.height.toDouble()),
    Rect.fromCenter(center: Offset.zero, width: w, height: h),
    Paint()
      ..filterQuality = FilterQuality.medium
      ..color = const Color(0xCCFFFFFF),
  );
  canvas.restore();
}

void paintMallet(
  Canvas canvas,
  Offset c,
  double r,
  Side side,
  GameTheme theme,
) {
  final o = theme.outline;
  canvas.drawCircle(
    c + Offset(r * 0.09, r * 0.14),
    r,
    Paint()..color = theme.ink,
  );
  canvas.drawCircle(c, r, Paint()..color = theme.ink);
  canvas.drawCircle(c, r - o, Paint()..color = theme.side(side));
  canvas.drawCircle(c, r * 0.56, Paint()..color = theme.ink);
  canvas.drawCircle(
    c,
    r * 0.56 - o * 0.8,
    Paint()..color = theme.sideLight(side),
  );
}

void paintPuck(Canvas canvas, Offset c, double r, GameTheme theme) {
  final o = theme.outline;
  canvas.drawCircle(
    c + Offset(r * 0.14, r * 0.22),
    r,
    Paint()..color = theme.ink,
  );
  canvas.drawCircle(c, r, Paint()..color = theme.ink);
  canvas.drawCircle(c, r - o * 0.85, Paint()..color = theme.puck);
}

/// Rink plus pieces in one painter, for small static boards (how to play).
class TablePainter extends CustomPainter {
  const TablePainter(this.state, this.theme, {this.images});

  final TableState state;
  final GameTheme theme;
  final StickerPieceImages? images;

  @override
  void paint(Canvas canvas, Size size) {
    paintRink(canvas, size, theme, images: images);
    final fit = TableFit(size);
    if (fit.scale > 0) {
      paintPieces(canvas, fit, state, theme, images: images);
    }
  }

  @override
  bool shouldRepaint(TablePainter oldDelegate) =>
      oldDelegate.state != state ||
      oldDelegate.theme != theme ||
      oldDelegate.images != images;
}

// --- FX (unchanged API) ----------------------------------------------------

/// One short-lived effect on the rink, in table units.
class RinkFxItem {
  RinkFxItem(this.kind, this.x, this.y, this.color, this.born);

  final RinkFxKind kind;
  final double x;
  final double y;
  final Color color;
  final double born;
}

enum RinkFxKind { hit, grab }

/// Ring buffer of hit and grab effects.
class RinkFx {
  static const int capacity = 16;
  static const double life = 0.32;

  final List<RinkFxItem> items = [];
  double now = 0;

  bool get active => items.isNotEmpty;

  void add(RinkFxKind kind, double x, double y, Color color) {
    if (items.length >= capacity) items.removeAt(0);
    items.add(RinkFxItem(kind, x, y, color, now));
  }

  void prune() => items.removeWhere((fx) => now - fx.born > life);

  void clear() => items.clear();
}
