import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/constants/app_colors.dart';

class _AppShimmer extends StatelessWidget {
  const _AppShimmer({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? AppColors.shimmerBaseDark : AppColors.shimmerBaseLight,
      highlightColor: isDark
          ? AppColors.shimmerHighlightDark
          : AppColors.shimmerHighlightLight,
      child: child,
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  const _ShimmerBox({
    this.width,
    required this.height,
    this.radius = 12,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class MovieCarouselShimmer extends StatelessWidget {
  const MovieCarouselShimmer({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return _AppShimmer(
      child: SizedBox(
        height: 268,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          itemCount: itemCount,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (_, _) => const SizedBox(
            width: 142,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 2 / 3,
                  child: _ShimmerBox(height: 213, radius: 14),
                ),
                SizedBox(height: 8),
                _ShimmerBox(width: 120, height: 14, radius: 6),
                SizedBox(height: 6),
                _ShimmerBox(width: 56, height: 12, radius: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomeShimmer extends StatelessWidget {
  const HomeShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: _AppShimmer(child: _ShimmerBox(height: 360, radius: 22)),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < 2; i++) ...[
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: _AppShimmer(
                child: _ShimmerBox(width: 160, height: 20, radius: 6),
              ),
            ),
            const MovieCarouselShimmer(),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class MovieGridShimmer extends StatelessWidget {
  const MovieGridShimmer({super.key, this.itemCount = 6});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return _AppShimmer(
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: itemCount,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 14,
          crossAxisSpacing: 12,
          childAspectRatio: 0.52,
        ),
        itemBuilder: (_, _) => const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 2 / 3,
              child: _ShimmerBox(height: 160, radius: 12),
            ),
            SizedBox(height: 8),
            _ShimmerBox(height: 12, radius: 5),
            SizedBox(height: 5),
            _ShimmerBox(width: 44, height: 10, radius: 5),
          ],
        ),
      ),
    );
  }
}

class MovieListShimmer extends StatelessWidget {
  const MovieListShimmer({super.key, this.itemCount = 6});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return _AppShimmer(
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: itemCount,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, _) => const _ShimmerBox(height: 132, radius: 16),
      ),
    );
  }
}

class DetailShimmer extends StatelessWidget {
  const DetailShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return _AppShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _ShimmerBox(height: 300, radius: 0),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _ShimmerBox(width: 240, height: 28, radius: 8),
                  const SizedBox(height: 10),
                  const _ShimmerBox(width: 180, height: 16, radius: 6),
                  const SizedBox(height: 20),
                  Row(
                    children: const [
                      Expanded(child: _ShimmerBox(height: 46, radius: 12)),
                      SizedBox(width: 12),
                      Expanded(child: _ShimmerBox(height: 46, radius: 12)),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const _ShimmerBox(height: 14, radius: 6),
                  const SizedBox(height: 8),
                  const _ShimmerBox(height: 14, radius: 6),
                  const SizedBox(height: 8),
                  const _ShimmerBox(width: 220, height: 14, radius: 6),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
