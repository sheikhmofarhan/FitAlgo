// lib/features/workout/presentation/widgets/todays_workout_summary_card.dart
//
// Redesigned as a premium fitness card with dark gradient background,
// lime-green accent, and workout stats presented in a visually rich grid.

import 'package:flutter/material.dart';
import '../../../../util/design_constants.dart';
import '../../../../generated/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../../../services/unit_service.dart';
import '../../../../util/time_util.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

/// A premium summary card for today's workout activity on the diary screen.
///
/// Displays total [duration], [volume], [sets], and the number of workouts
/// completed today. Uses a dark gradient + lime-green accent palette for an
/// immediate gym-app feel.
class TodaysWorkoutSummaryCard extends StatelessWidget {
  /// Combined duration of all workouts today.
  final Duration duration;

  /// Total weight lifted across all workouts today.
  final double volume;

  /// Total number of sets completed.
  final int sets;

  /// Total number of workout sessions logged today.
  final int workoutCount;

  /// Callback when the card is tapped.
  final VoidCallback onTap;

  const TodaysWorkoutSummaryCard({
    super.key,
    required this.duration,
    required this.volume,
    required this.sets,
    required this.workoutCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final unitService = Provider.of<UnitService>(context);
    final displayVolume =
        unitService.convertDisplayValue(volume, UnitDimension.weight);
    const accent = Color(0xFFDDFF00);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: DesignConstants.spacingS),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1A2800), Color(0xFF111111)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(DesignConstants.borderRadiusL),
          border: Border.all(
            color: accent.withValues(alpha: 0.25),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: accent.withValues(alpha: 0.06),
              blurRadius: 20,
              spreadRadius: -2,
            ),
          ],
        ),
        child: Padding(
          padding: DesignConstants.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.15),
                      borderRadius:
                          BorderRadius.circular(DesignConstants.borderRadiusS),
                    ),
                    child:
                        const Icon(LucideIcons.dumbbell, color: accent, size: 18),
                  ),
                  const SizedBox(width: DesignConstants.spacingM),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        workoutCount > 1
                            ? l10n.workoutsLabel
                            : l10n.workout,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Today\'s Session',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: DesignConstants.spacingM,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius:
                          BorderRadius.circular(DesignConstants.borderRadiusS),
                      border: Border.all(
                          color: accent.withValues(alpha: 0.25), width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'View',
                          style: TextStyle(
                            color: accent,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(LucideIcons.chevron_right,
                            size: 12, color: accent),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: DesignConstants.spacingM),

              // Stats row
              Row(
                children: [
                  _WorkoutStatItem(
                    icon: LucideIcons.timer,
                    value: formatDuration(duration),
                    label: 'Duration',
                  ),
                  _StatDivider(),
                  _WorkoutStatItem(
                    icon: LucideIcons.weight,
                    value:
                        '${displayVolume.toStringAsFixed(0)} ${unitService.suffixFor(UnitDimension.weight)}',
                    label: 'Volume',
                  ),
                  _StatDivider(),
                  _WorkoutStatItem(
                    icon: LucideIcons.repeat_2,
                    value: l10n.setCount(sets),
                    label: 'Sets',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkoutStatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _WorkoutStatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFFDDFF00);
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: accent.withValues(alpha: 0.7), size: 16),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.45),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 40,
      color: Colors.white.withValues(alpha: 0.08),
      margin: const EdgeInsets.symmetric(horizontal: DesignConstants.spacingS),
    );
  }
}
