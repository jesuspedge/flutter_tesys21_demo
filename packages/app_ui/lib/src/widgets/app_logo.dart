import 'package:flutter/material.dart';

/// {@template app_logo}
/// The brand logo, bundled with the design system.
///
/// Renders the packaged `logo_white.png` asset so call sites never hardcode an
/// asset path. Wrap or size it via [width]/[height] and dim it with [opacity]
/// (e.g. a faint watermark).
/// {@endtemplate}
class AppLogo extends StatelessWidget {
  /// {@macro app_logo}
  const AppLogo({
    this.width,
    this.height,
    this.opacity = 1,
    this.fit = BoxFit.contain,
    super.key,
  });

  /// The logo width, or `null` to size from the layout.
  final double? width;

  /// The logo height, or `null` to size from the layout.
  final double? height;

  /// The logo opacity, `1` by default. Use a low value for a watermark.
  final double opacity;

  /// How the image is inscribed into its box.
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      'assets/logo_white.png',
      package: 'app_ui',
      width: width,
      height: height,
      fit: fit,
    );

    if (opacity >= 1) return image;
    return Opacity(opacity: opacity, child: image);
  }
}
