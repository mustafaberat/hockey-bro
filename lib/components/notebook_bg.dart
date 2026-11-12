import 'package:flutter/material.dart';

import '../theme/sticker_assets.dart';

/// Cream grid paper + optional left spiral binding.
class NotebookBackground extends StatelessWidget {
  const NotebookBackground({
    this.child,
    this.spiral = true,
    this.bottomAlignPaper = true,
    super.key,
  });

  final Widget? child;
  final bool spiral;
  final bool bottomAlignPaper;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: Image.asset(
            StickerAssets.bgPaper,
            fit: BoxFit.cover,
            alignment: bottomAlignPaper ? Alignment.bottomCenter : Alignment.center,
            filterQuality: FilterQuality.medium,
            gaplessPlayback: true,
          ),
        ),
        if (spiral)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 30,
            child: Padding(
              padding: const EdgeInsets.only(left: 5),
              child: Image.asset(
                StickerAssets.bgSpiralTile,
                fit: BoxFit.fitWidth,
                repeat: ImageRepeat.repeatY,
                alignment: Alignment.topLeft,
                filterQuality: FilterQuality.medium,
                gaplessPlayback: true,
              ),
            ),
          ),
        ?child,
      ],
    );
  }
}
