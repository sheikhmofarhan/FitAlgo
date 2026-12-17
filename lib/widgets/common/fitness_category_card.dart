// lib/widgets/common/fitness_category_card.dart
//
// Premium workout category cards with network photography backgrounds,
// fitness icon overlays, and gradient text protection — inspired by the
// reference design showing "Back / Chest / Legs / Arms" muscle-group cards.

import 'package:flutter/material.dart';
import '../../util/design_constants.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

/// Data class representing a workout / fitness category card.
class FitnessCategoryData {
  final String label;
  final IconData icon;
  final String imageUrl;
  final Color accentColor;
  final VoidCallback? onTap;

  const FitnessCategoryData({
    required this.label,
    required this.icon,
    required this.imageUrl,
    required this.accentColor,
    this.onTap,
  });
}

/// A horizontally-scrollable row of workout category cards.
/// Each card shows a real gym photo with icon + label overlay.
class WorkoutCategoryRow extends StatelessWidget {
  final List<FitnessCategoryData> categories;

  const WorkoutCategoryRow({super.key, required this.categories});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: categories.length,
        separatorBuilder: (_, __) =>
            const SizedBox(width: DesignConstants.spacingS),
        itemBuilder: (context, i) =>
            _CategoryCard(data: categories[i]),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final FitnessCategoryData data;
  const _CategoryCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: data.onTap,
      child: SizedBox(
        width: 90,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(DesignConstants.borderRadiusM),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background: network photo with fallback gradient
              _CategoryBackground(
                imageUrl: data.imageUrl,
                accentColor: data.accentColor,
              ),

              // Gradient overlay for readability
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.15),
                      Colors.black.withValues(alpha: 0.72),
                    ],
                    stops: const [0.3, 1.0],
                  ),
                ),
              ),

              // Icon + label
              Padding(
                padding: const EdgeInsets.all(DesignConstants.spacingS),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: data.accentColor.withValues(alpha: 0.85),
                        borderRadius:
                            BorderRadius.circular(DesignConstants.borderRadiusS),
                      ),
                      child: Icon(data.icon, size: 14, color: Colors.black),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      data.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        letterSpacing: 0.1,
                        shadows: [
                          Shadow(
                            color: Colors.black54,
                            blurRadius: 4,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tries to load a network image; falls back to a gradient painter.
class _CategoryBackground extends StatelessWidget {
  final String imageUrl;
  final Color accentColor;

  const _CategoryBackground({
    required this.imageUrl,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _GradientFallback(color: accentColor),
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return _GradientFallback(color: accentColor);
      },
    );
  }
}

class _GradientFallback extends StatelessWidget {
  final Color color;
  const _GradientFallback({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.7),
            Colors.black87,
          ],
        ),
      ),
    );
  }
}

/// A "featured workout" card with a large photo background,
/// overlaid with workout name, duration, and a start button.
/// Inspired by the reference "Stronger Every Day" card.
class FeaturedWorkoutCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imageUrl;
  final VoidCallback? onStartTap;

  const FeaturedWorkoutCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    this.onStartTap,
  });

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFFDDFF00);

    return GestureDetector(
      onTap: onStartTap,
      child: SizedBox(
        height: 170,
        child: ClipRRect(
          borderRadius:
              BorderRadius.circular(DesignConstants.borderRadiusL + 2),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Photo background
              Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1A2A00), Color(0xFF0A0A0A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),

              // Gradient scrim
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerRight,
                    end: Alignment.centerLeft,
                    colors: [
                      Colors.black.withValues(alpha: 0.05),
                      Colors.black.withValues(alpha: 0.75),
                    ],
                  ),
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(DesignConstants.spacingL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Green accent underline
                    Container(
                      width: 32,
                      height: 3,
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: DesignConstants.spacingS),
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.1,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.75),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: DesignConstants.spacingM),
                    if (onStartTap != null)
                      GestureDetector(
                        onTap: onStartTap,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DesignConstants.spacingL,
                            vertical: DesignConstants.spacingS,
                          ),
                          decoration: BoxDecoration(
                            color: accent,
                            borderRadius: BorderRadius.circular(
                                DesignConstants.borderRadiusS),
                            boxShadow: [
                              BoxShadow(
                                color: accent.withValues(alpha: 0.4),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(LucideIcons.play,
                                  size: 14, color: Colors.black),
                              const SizedBox(width: 6),
                              const Text(
                                'Start Now',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The "Eat Good, Feel Good" food photo card used in the nutrition section.
class NutritionPhotoCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const NutritionPhotoCard({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(DesignConstants.borderRadiusM),
        child: SizedBox(
          height: 110,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1A4A00), Color(0xFF0D0D0D)],
                    ),
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.80),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(DesignConstants.spacingM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFFDDFF00),
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The "Stay Hydrated" water bottle card with progress bar.
class HydrationPhotoCard extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final String currentLabel;
  final String targetLabel;
  final VoidCallback? onTap;

  const HydrationPhotoCard({
    super.key,
    required this.progress,
    required this.currentLabel,
    required this.targetLabel,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final clampedProgress = progress.clamp(0.0, 1.0);
    final percentLabel = '${(clampedProgress * 100).round()}%';

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(DesignConstants.borderRadiusM),
        child: SizedBox(
          height: 110,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Water bottle photo
              Image.network(
                'https://images.unsplash.com/photo-1606107557195-0e29a4b5b4aa?w=600&q=80',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF003A6E), Color(0xFF001A3A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),

              // Dark overlay
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withValues(alpha: 0.45),
                      Colors.black.withValues(alpha: 0.75),
                    ],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(DesignConstants.spacingM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(LucideIcons.droplets,
                            color: Color(0xFF60B4FF), size: 16),
                        const SizedBox(width: 6),
                        const Text(
                          'Stay Hydrated',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          percentLabel,
                          style: const TextStyle(
                            color: Color(0xFF60B4FF),
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      '$currentLabel / $targetLabel',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    // Progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: clampedProgress,
                        backgroundColor:
                            Colors.white.withValues(alpha: 0.25),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF60B4FF),
                        ),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Achievement Unlocked" card shown in the profile section.
/// Uses a gold trophy icon with a dark background, mimicking the reference.
class AchievementBannerCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;

  const AchievementBannerCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = LucideIcons.trophy,
    this.accentColor = const Color(0xFFFFD700),
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(DesignConstants.spacingL),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : const Color(0xFF111111),
        borderRadius: BorderRadius.circular(DesignConstants.borderRadiusM),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.12),
            blurRadius: 16,
            spreadRadius: -2,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accentColor.withValues(alpha: 0.15),
              border: Border.all(
                  color: accentColor.withValues(alpha: 0.4), width: 1.5),
            ),
            child: Icon(icon, color: accentColor, size: 22),
          ),
          const SizedBox(width: DesignConstants.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Icon(LucideIcons.circle_check,
              color: accentColor.withValues(alpha: 0.8), size: 20),
        ],
      ),
    );
  }
}

/// Default workout categories with Unsplash fitness photography.
List<FitnessCategoryData> getDefaultWorkoutCategories({
  VoidCallback? onBack,
  VoidCallback? onChest,
  VoidCallback? onLegs,
  VoidCallback? onArms,
  VoidCallback? onCardio,
}) =>
    [
      FitnessCategoryData(
        label: 'Back',
        icon: LucideIcons.arrow_up,
        imageUrl:
            'https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?w=400&q=80',
        accentColor: const Color(0xFFDDFF00),
        onTap: onBack,
      ),
      FitnessCategoryData(
        label: 'Chest',
        icon: LucideIcons.heart_pulse,
        imageUrl:
            'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=400&q=80',
        accentColor: const Color(0xFFDDFF00),
        onTap: onChest,
      ),
      FitnessCategoryData(
        label: 'Legs',
        icon: LucideIcons.footprints,
        imageUrl:
            'https://images.unsplash.com/photo-1574680178050-55c6a6a96e0a?w=400&q=80',
        accentColor: const Color(0xFFDDFF00),
        onTap: onLegs,
      ),
      FitnessCategoryData(
        label: 'Arms',
        icon: LucideIcons.dumbbell,
        imageUrl:
            'https://images.unsplash.com/photo-1581009146145-b5ef050c2e1e?w=400&q=80',
        accentColor: const Color(0xFFDDFF00),
        onTap: onArms,
      ),
      FitnessCategoryData(
        label: 'Cardio',
        icon: LucideIcons.activity,
        imageUrl:
            'https://images.unsplash.com/photo-1538805060514-97d9cc172144?w=400&q=80',
        accentColor: const Color(0xFFDDFF00),
        onTap: onCardio,
      ),
    ];
