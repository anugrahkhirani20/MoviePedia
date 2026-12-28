import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Safe cached network image that gracefully handles null/invalid URLs.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
    this.placeholderIcon = Icons.movie_outlined,
  });

  final String? imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final IconData placeholderIcon;

  bool get _isValidUrl {
    if (imageUrl == null) return false;
    final trimmed = imageUrl!.trim();
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fallbackBg = isDark ? AppColors.darkCardElevated : const Color(0xFFE7E7F0);
    final iconColor = isDark ? AppColors.textTertiaryDark : const Color(0xFF9090A0);

    Widget fallback() => Container(
          width: width,
          height: height,
          color: fallbackBg,
          alignment: Alignment.center,
          child: Icon(placeholderIcon, color: iconColor, size: 28),
        );

    final content = _isValidUrl
        ? CachedNetworkImage(
            imageUrl: imageUrl!.trim(),
            width: width,
            height: height,
            fit: fit,
            fadeInDuration: const Duration(milliseconds: 220),
            placeholder: (_, _) => Container(
              width: width,
              height: height,
              color: fallbackBg,
            ),
            errorWidget: (_, _, _) => fallback(),
          )
        : fallback();

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: content);
    }
    return content;
  }
}
