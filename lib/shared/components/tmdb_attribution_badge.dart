import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';

/// Official-style TMDB branding badge with required attribution statement.
class TmdbAttributionBadge extends StatelessWidget {
  const TmdbAttributionBadge({super.key});

  // Compact official-palette TMDB wordmark badge rendered as crisp SVG.
  static const String _tmdbSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 180 42">
  <rect width="180" height="42" rx="8" fill="#0D253F"/>
  <defs>
    <linearGradient id="tmdbGrad" x1="0%" y1="0%" x2="100%" y2="0%">
      <stop offset="0%" stop-color="#90CEA1"/>
      <stop offset="100%" stop-color="#01B4E4"/>
    </linearGradient>
  </defs>
  <text x="16" y="27" font-family="Arial, Helvetica, sans-serif" font-size="20" font-weight="900" letter-spacing="2" fill="url(#tmdbGrad)">TMDB</text>
  <rect x="108" y="13" width="52" height="16" rx="8" fill="url(#tmdbGrad)"/>
  <circle cx="152" cy="21" r="5" fill="#0D253F"/>
</svg>
''';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.tmdbSecondary.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.string(
            _tmdbSvg,
            height: 36,
            semanticsLabel: 'TMDB Logo',
          ),
          const SizedBox(height: 12),
          Text(
            AppConstants.tmdbAttributionText,
            style: textTheme.bodySmall?.copyWith(
              height: 1.45,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
