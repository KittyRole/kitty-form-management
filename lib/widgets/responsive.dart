import 'package:flutter/material.dart';

/// Layout breakpoints.
class Bp {
  static const compact = 600.0;
  static const wide = 1000.0;
  static const xwide = 1300.0;

  static bool isWide(BuildContext c) => MediaQuery.sizeOf(c).width >= wide;
}

/// Lays children out in [columns] columns; children whose key is in
/// [fullWidth] span the whole row.
class ResponsiveFormGrid extends StatelessWidget {
  final List<Widget> children;
  final Set<int> fullWidth;
  final double gap;
  const ResponsiveFormGrid({
    super.key,
    required this.children,
    this.fullWidth = const {},
    this.gap = 16,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 720 ? 2 : 1;
        final colW = (c.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < children.length; i++)
              SizedBox(
                width: fullWidth.contains(i) ? c.maxWidth : colW,
                child: children[i],
              ),
          ],
        );
      },
    );
  }
}
