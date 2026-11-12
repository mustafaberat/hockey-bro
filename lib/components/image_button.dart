import 'package:flutter/material.dart';

import 'nine_slice.dart';

/// Raster chrome button: swaps [normal]/[pressed] on press, 9-slice optional.
class ImageButton extends StatefulWidget {
  const ImageButton({
    required this.normal,
    required this.pressed,
    required this.onPressed,
    this.label,
    this.semanticLabel,
    this.child,
    this.height = 52,
    this.width,
    this.centerSlice,
    this.contentPadding = EdgeInsets.zero,
    this.pressedContentPadding,
    this.minTapSize = 48,
    super.key,
  });

  final String normal;
  final String pressed;
  final VoidCallback? onPressed;
  final String? label;
  final String? semanticLabel;
  final Widget? child;
  final double height;
  final double? width;
  final Rect? centerSlice;
  final EdgeInsetsGeometry contentPadding;
  final EdgeInsetsGeometry? pressedContentPadding;
  final double minTapSize;

  @override
  State<ImageButton> createState() => _ImageButtonState();
}

class _ImageButtonState extends State<ImageButton> {
  var _down = false;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final asset = _down && enabled ? widget.pressed : widget.normal;
    final pad = _down && enabled
        ? (widget.pressedContentPadding ?? widget.contentPadding)
        : widget.contentPadding;
    final h = widget.height;
    final w = widget.width;
    final slice = widget.centerSlice;
    final chrome = slice == null
        ? Image.asset(
            asset,
            width: w,
            height: h,
            fit: BoxFit.fill,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
          )
        : NineSlice(
            asset: asset,
            centerSlice: slice,
            width: w,
            height: h,
          );
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel ?? widget.label,
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => _set(true) : null,
          onTapCancel: () => _set(false),
          onTapUp: enabled ? (_) => _set(false) : null,
          onTap: widget.onPressed,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: widget.minTapSize,
              minHeight: widget.minTapSize,
            ),
            child: SizedBox(
              width: w,
              height: h,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  chrome,
                  if (widget.child != null || widget.label != null)
                    Padding(
                      padding: pad,
                      child: Center(
                        child: widget.child ??
                            Text(
                              widget.label!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
