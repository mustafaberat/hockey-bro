import 'package:flutter/material.dart';

/// Nine-slice raster chrome. Falls back to plain stretch when the box is
/// smaller than the unscalable borders (Flutter asserts otherwise).
class NineSlice extends StatelessWidget {
  const NineSlice({
    required this.asset,
    required this.centerSlice,
    this.child,
    this.width,
    this.height,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final String asset;
  final Rect centerSlice;
  final Widget? child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: LayoutBuilder(
        builder: (context, box) {
          // Approximate 1× asset size from the slice rect (corners + center).
          // If the laid-out box is smaller than the nine-patch borders, skip
          // centerSlice and stretch.
          final minW = centerSlice.left + 8;
          final minH = centerSlice.top + 8;
          final useSlice =
              box.maxWidth >= minW && box.maxHeight >= minH &&
              box.maxWidth.isFinite &&
              box.maxHeight.isFinite;
          return DecoratedBox(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(asset),
                centerSlice: useSlice ? centerSlice : null,
                fit: BoxFit.fill,
                filterQuality: FilterQuality.medium,
              ),
            ),
            child: Padding(padding: padding, child: child),
          );
        },
      ),
    );
  }
}
