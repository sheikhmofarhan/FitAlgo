// lib/widgets/common/fitness_hero_banner.dart
//
// A premium, animated hero banner for the FitAlgo home/diary screen.
// Displays a personalized greeting, motivational message, and a prominent
// "Start Workout" action button. Uses gradient and geometric decorations
// to communicate a professional gym/fitness aesthetic immediately.

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../util/design_constants.dart';
import '../../theme/color_constants.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

/// The hero banner widget shown at the top of the diary/home screen.
///
/// Adapts its greeting message based on the time of day and displays
/// an animated fitness-themed decoration in the background.
class FitnessHeroBanner extends StatefulWidget {
  /// Display name of the current user.
  final String userName;

  /// Callback when the "Start Workout" button is tapped.
  final VoidCallback? onStartWorkout;

  const FitnessHeroBanner({
    super.key,
    required this.userName,
    this.onStartWorkout,
  });

  @override
  State<FitnessHeroBanner> createState() => _FitnessHeroBannerState();
}

class _FitnessHeroBannerState extends State<FitnessHeroBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _pulseAnim;
  late final Animation<double> _floatAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );

    _floatAnim = Tween<double>(begin: -4, end: 4).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String _getMotivationMessage() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Start strong today 💪';
    if (hour < 17) return 'Keep pushing forward 🔥';
    return 'Finish the day strong 🏆';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;

    // Brand lime-green as accent
    const accent = brandAccentColor;

    final bgGradientColors = isDark
        ? [
            const Color(0xFF1A1A1A),
            const Color(0xFF0F1A00),
          ]
        : [
            const Color(0xFF111111),
            const Color(0xFF1C2D00),
          ];

    return Container(
      margin: const EdgeInsets.only(bottom: DesignConstants.spacingM),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(DesignConstants.borderRadiusL + 4),
        gradient: LinearGradient(
          colors: bgGradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: accent.withValues(alpha: 0.15),
            blurRadius: 30,
            spreadRadius: -5,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(DesignConstants.borderRadiusL + 4),
        child: Stack(
          children: [
            // Background geometric decoration
            Positioned.fill(
              child: CustomPaint(
                painter: _HeroBannerPainter(
                  accentColor: accent,
                  animValue: _animController.value,
                ),
              ),
            ),

            // Animated floating fitness icon
            Positioned(
              right: -10,
              top: 0,
              bottom: 0,
              child: AnimatedBuilder(
                animation: _animController,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _floatAnim.value),
                    child: Transform.scale(
                      scale: _pulseAnim.value,
                      child: child,
                    ),
                  );
                },
                child: _FitnessDecorIcon(size: screenWidth * 0.42),
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.fromLTRB(
                DesignConstants.spacingL,
                DesignConstants.spacingXL,
                120,
                DesignConstants.spacingXL,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Greeting chip
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: DesignConstants.spacingM,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.18),
                      borderRadius:
                          BorderRadius.circular(DesignConstants.borderRadiusS),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.35),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(LucideIcons.flame, size: 12, color: accent),
                        const SizedBox(width: 5),
                        Text(
                          _getMotivationMessage(),
                          style: TextStyle(
                            color: accent,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: DesignConstants.spacingM),

                  // Greeting text
                  Text(
                    _getGreeting(),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.65),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.userName.isNotEmpty ? widget.userName : 'Athlete',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.1,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: DesignConstants.spacingXL),

                  // Start Workout CTA
                  if (widget.onStartWorkout != null)
                    GestureDetector(
                      onTap: widget.onStartWorkout,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: DesignConstants.spacingL,
                          vertical: DesignConstants.spacingM,
                        ),
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(
                            DesignConstants.borderRadiusM,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: accent.withValues(alpha: 0.4),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              LucideIcons.play,
                              size: 16,
                              color: Colors.black,
                            ),
                            const SizedBox(width: DesignConstants.spacingS),
                            const Text(
                              'Start Workout',
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                letterSpacing: 0.2,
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
    );
  }
}

/// Background geometric decoration painter for the hero banner.
class _HeroBannerPainter extends CustomPainter {
  final Color accentColor;
  final double animValue;

  _HeroBannerPainter({required this.accentColor, required this.animValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Large arc circle (top-right)
    paint.color = accentColor.withValues(alpha: 0.06);
    canvas.drawCircle(
      Offset(size.width * 0.85, -size.height * 0.2),
      size.height * 0.8,
      paint,
    );

    // Smaller accent circle (bottom-left)
    paint.color = accentColor.withValues(alpha: 0.04);
    canvas.drawCircle(
      Offset(-size.width * 0.05, size.height * 1.1),
      size.height * 0.5,
      paint,
    );

    // Pulsing small dot grid
    paint.color = accentColor.withValues(alpha: 0.1 + animValue * 0.05);
    const dotRadius = 2.5;
    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 2; j++) {
        canvas.drawCircle(
          Offset(
            size.width * 0.05 + i * 14,
            size.height * 0.75 + j * 14,
          ),
          dotRadius,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_HeroBannerPainter old) =>
      old.animValue != animValue || old.accentColor != accentColor;
}

/// The stylized fitness dumbbell/flame icon decoration on the right side.
class _FitnessDecorIcon extends StatelessWidget {
  final double size;
  const _FitnessDecorIcon({required this.size});

  @override
  Widget build(BuildContext context) {
    const accent = brandAccentColor;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _DumbbellPainter(accent: accent),
      ),
    );
  }
}

/// Paints a stylized abstract dumbbell shape for the hero banner decoration.
class _DumbbellPainter extends CustomPainter {
  final Color accent;
  _DumbbellPainter({required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final barW = size.width * 0.55;
    final barH = size.height * 0.10;
    final plateR = size.height * 0.22;
    final innerPlateR = size.height * 0.15;
    final innerPlateOffset = barW * 0.38;

    final paint = Paint()..style = PaintingStyle.fill;

    // Glow effect
    paint.color = accent.withValues(alpha: 0.08);
    canvas.drawCircle(Offset(cx, cy), size.width * 0.42, paint);
    paint.color = accent.withValues(alpha: 0.04);
    canvas.drawCircle(Offset(cx, cy), size.width * 0.48, paint);

    // Bar
    paint.color = accent.withValues(alpha: 0.5);
    final barRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy), width: barW, height: barH),
      Radius.circular(barH / 2),
    );
    canvas.drawRRect(barRect, paint);

    // Left outer plate
    paint.color = accent.withValues(alpha: 0.85);
    canvas.drawCircle(Offset(cx - innerPlateOffset, cy), plateR, paint);

    // Left inner plate (cutout style)
    paint.color = const Color(0xFF151A00).withValues(alpha: 0.6);
    canvas.drawCircle(
        Offset(cx - innerPlateOffset, cy), innerPlateR * 0.6, paint);

    // Right outer plate
    paint.color = accent.withValues(alpha: 0.85);
    canvas.drawCircle(Offset(cx + innerPlateOffset, cy), plateR, paint);

    // Right inner cutout
    paint.color = const Color(0xFF151A00).withValues(alpha: 0.6);
    canvas.drawCircle(
        Offset(cx + innerPlateOffset, cy), innerPlateR * 0.6, paint);
  }

  @override
  bool shouldRepaint(_DumbbellPainter old) => old.accent != accent;
}

/// A horizontal set of quick-stat chips shown below the hero banner.
/// Summarizes today's key metrics at a glance.
class FitnessQuickStats extends StatelessWidget {
  final int caloriesConsumed;
  final int caloriesTarget;
  final int stepsToday;
  final int workoutsToday;

  const FitnessQuickStats({
    super.key,
    required this.caloriesConsumed,
    required this.caloriesTarget,
    this.stepsToday = 0,
    this.workoutsToday = 0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      children: [
        _QuickStatChip(
          icon: LucideIcons.flame,
          label: '$caloriesConsumed kcal',
          sublabel: 'Calories',
          color: Colors.orange,
          isDark: isDark,
        ),
        const SizedBox(width: DesignConstants.spacingS),
        _QuickStatChip(
          icon: LucideIcons.footprints,
          label: stepsToday > 0 ? '$stepsToday' : '—',
          sublabel: 'Steps',
          color: brandAccentColor,
          isDark: isDark,
        ),
        const SizedBox(width: DesignConstants.spacingS),
        _QuickStatChip(
          icon: LucideIcons.dumbbell,
          label: workoutsToday > 0 ? '$workoutsToday' : '—',
          sublabel: 'Workouts',
          color: Colors.blue,
          isDark: isDark,
        ),
      ],
    );
  }
}

class _QuickStatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sublabel;
  final Color color;
  final bool isDark;

  const _QuickStatChip({
    required this.icon,
    required this.label,
    required this.sublabel,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: DesignConstants.spacingM,
          horizontal: DesignConstants.spacingS,
        ),
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF1E1E1E)
              : Colors.white.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(DesignConstants.borderRadiusM),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.05),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : Colors.black87,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              sublabel,
              style: TextStyle(
                fontSize: 10,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.5)
                    : Colors.black.withValues(alpha: 0.45),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A circular macro progress ring widget used in the premium nutrition overview.
class MacroRingCard extends StatefulWidget {
  final String label;
  final String unit;
  final double value;
  final double target;
  final Color color;
  final IconData icon;

  const MacroRingCard({
    super.key,
    required this.label,
    required this.unit,
    required this.value,
    required this.target,
    required this.color,
    required this.icon,
  });

  @override
  State<MacroRingCard> createState() => _MacroRingCardState();
}

class _MacroRingCardState extends State<MacroRingCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    final raw =
        widget.target > 0 ? (widget.value / widget.target).clamp(0.0, 1.0) : 0.0;
    _progress = Tween<double>(begin: 0, end: raw).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _controller.forward();
  }

  @override
  void didUpdateWidget(MacroRingCard old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value || old.target != widget.target) {
      final raw = widget.target > 0
          ? (widget.value / widget.target).clamp(0.0, 1.0)
          : 0.0;
      _progress = Tween<double>(begin: _progress.value, end: raw).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final valueStr = widget.value >= 1000
        ? '${(widget.value / 1000).toStringAsFixed(1)}k'
        : widget.value.toStringAsFixed(0);

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: DesignConstants.spacingM,
          horizontal: DesignConstants.spacingS,
        ),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1C1C) : Colors.white,
          borderRadius: BorderRadius.circular(DesignConstants.borderRadiusM),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.07)
                : Colors.black.withValues(alpha: 0.05),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Progress ring
            AnimatedBuilder(
              animation: _progress,
              builder: (context, _) {
                return SizedBox(
                  width: 56,
                  height: 56,
                  child: CustomPaint(
                    painter: _RingPainter(
                      progress: _progress.value,
                      color: widget.color,
                      isDark: isDark,
                    ),
                    child: Center(
                      child: Icon(widget.icon, size: 18, color: widget.color),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: DesignConstants.spacingS),
            Text(
              valueStr,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            Text(
              widget.unit,
              style: TextStyle(
                fontSize: 10,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.45)
                    : Colors.black.withValues(alpha: 0.4),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              widget.label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.7)
                    : Colors.black.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom painter for a circular progress ring.
class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final bool isDark;

  _RingPainter({
    required this.progress,
    required this.color,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 5.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Background track
    final trackPaint = Paint()
      ..color = color.withValues(alpha: isDark ? 0.15 : 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    // Progress arc
    if (progress > 0) {
      final progressPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color || old.isDark != isDark;
}
