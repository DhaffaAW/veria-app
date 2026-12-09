import 'package:flutter/material.dart';

/// Wrapper responsif yang menjaga lebar tampilan pada layar lebar (Web / Desktop / Tablet)
/// agar proporsional dan tidak meregang ekstrem (meniru tampilan mobile/tablet yang rapi).
class ResponsiveWrapper extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ResponsiveWrapper({
    super.key,
    required this.child,
    this.maxWidth = 600, // Lebar ideal untuk layout mobile-first di layar lebar
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > maxWidth) {
          return Center(
            child: Container(
              width: maxWidth,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 20,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRect(
                child: child,
              ),
            ),
          );
        }
        return child;
      },
    );
  }
}
