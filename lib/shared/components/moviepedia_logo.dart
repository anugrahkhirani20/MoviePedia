import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class MoviePediaLogo extends StatelessWidget {
  const MoviePediaLogo({
    super.key,
    this.size = 48,
    this.showWordmark = true,
    this.wordmarkSize = 24,
  });

  final double size;
  final bool showWordmark;
  final double wordmarkSize;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.28),
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.4),
                blurRadius: size * 0.35,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.movie_filter_rounded,
                color: Colors.white,
                size: size * 0.58,
              ),
              Positioned(
                bottom: size * 0.14,
                right: size * 0.14,
                child: Container(
                  width: size * 0.2,
                  height: size * 0.2,
                  decoration: const BoxDecoration(
                    color: AppColors.secondary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showWordmark) ...[
          SizedBox(width: size * 0.26),
          RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: wordmarkSize,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
              ),
              children: [
                TextSpan(
                  text: 'Movie',
                  style: TextStyle(
                    color: isDark ? Colors.white : AppColors.textPrimaryLight,
                  ),
                ),
                const TextSpan(
                  text: 'Pedia',
                  style: TextStyle(color: AppColors.primary),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
