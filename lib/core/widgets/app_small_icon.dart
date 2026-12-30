import 'package:flutter/material.dart';

/// Reusable small image icon widget for custom feature icons
/// (such as ជញ្ជីញ scale and បាវស្រូវ rice bag).
class AppSmallIcon extends StatelessWidget {
  const AppSmallIcon({
    super.key,
    required this.assetPath,
    this.size = 24.0,
    this.width,
    this.height,
    this.color,
    this.fallbackIcon = Icons.image_not_supported_outlined,
    this.fit = BoxFit.contain,
  });

  /// Path to the asset image (e.g. [AppAssets.scale] or [AppAssets.riceBag]).
  final String assetPath;

  /// Default square dimension (used if [width] or [height] are omitted).
  final double size;

  /// Explicit width override.
  final double? width;

  /// Explicit height override.
  final double? height;

  /// Optional color filter/tint. If null, the image's original full colors are preserved.
  final Color? color;

  /// Fallback icon if the image cannot be loaded.
  final IconData fallbackIcon;

  /// How to fit the image into its dimensions.
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final double targetWidth = width ?? size;
    final double targetHeight = height ?? size;

    return SizedBox(
      width: targetWidth,
      height: targetHeight,
      child: Image.asset(
        assetPath,
        width: targetWidth,
        height: targetHeight,
        fit: fit,
        color: color,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stackTrace) => Icon(
          fallbackIcon,
          size: size,
          color: color,
        ),
      ),
    );
  }
}

