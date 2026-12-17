// lib/features/diary/presentation/widgets/nutrition_summary_widget.dart
//
// Redesigned with a premium macro ring card row above the classic glass
// progress bars. This preserves all existing functionality while giving
// the overview section a modern, fitness-app aesthetic matching the
// reference image's circular progress indicators.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../generated/app_localizations.dart';
import '../../domain/models/daily_nutrition.dart';
import '../../../../services/unit_service.dart';
import '../../../../util/design_constants.dart';
import '../../../../widgets/common/glass_progress_bar.dart';
import '../../../../widgets/common/fitness_hero_banner.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

/// A comprehensive summary widget for daily nutrition and macro tracking.
///
/// Shows macro ring cards (protein, carbs, fat, calories) at the top,
/// followed by multiple [GlassProgressBar]s in a grid-like layout for
/// calories, water, protein, carbs, and fats.
/// Can be expanded to show sub-macros like sugar.
class NutritionSummaryWidget extends StatelessWidget {
  /// The daily nutrition data to display.
  final DailyNutrition nutritionData;

  /// Whether to show the expanded set of macros (e.g., sugar, fiber, salt, caffeine).
  final bool isExpandedView;
  final bool showSugarInOverview;

  /// Localization instance for labels.
  final AppLocalizations l10n;

  const NutritionSummaryWidget({
    super.key,
    required this.nutritionData,
    this.isExpandedView = false,
    this.showSugarInOverview = false,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final showSugarTile = !isExpandedView && showSugarInOverview;
    final unitService = context.watch<UnitService>();

    // ── Top: Macro Ring Cards Row ─────────────────────────────────────────
    final macroRings = Row(
      children: [
        MacroRingCard(
          label: l10n.calories,
          unit: 'kcal',
          value: nutritionData.calories.toDouble(),
          target: nutritionData.targetCalories.toDouble(),
          color: Colors.orange,
          icon: LucideIcons.flame,
        ),
        const SizedBox(width: DesignConstants.spacingS),
        MacroRingCard(
          label: l10n.protein,
          unit: 'g',
          value: nutritionData.protein.toDouble(),
          target: nutritionData.targetProtein.toDouble(),
          color: Colors.red.shade400,
          icon: LucideIcons.beef,
        ),
        const SizedBox(width: DesignConstants.spacingS),
        MacroRingCard(
          label: l10n.carbs,
          unit: 'g',
          value: nutritionData.carbs.toDouble(),
          target: nutritionData.targetCarbs.toDouble(),
          color: Colors.green.shade400,
          icon: LucideIcons.wheat,
        ),
        const SizedBox(width: DesignConstants.spacingS),
        MacroRingCard(
          label: l10n.fat,
          unit: 'g',
          value: nutritionData.fat.toDouble(),
          target: nutritionData.targetFat.toDouble(),
          color: Colors.purple.shade300,
          icon: LucideIcons.droplet,
        ),
      ],
    );

    // ── Bottom: Water + extras progress bars ──────────────────────────────
    final waterValue = unitService.convertDisplayValue(
      nutritionData.water.toDouble(),
      UnitDimension.liquid,
    );
    final waterTarget = unitService.convertDisplayValue(
      nutritionData.targetWater.toDouble(),
      UnitDimension.liquid,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Macro rings
        macroRings,
        const SizedBox(height: DesignConstants.spacingS),

        // Water + optional sugar progress bars
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: showSugarTile ? 3 : 4,
                child: GlassProgressBar(
                  label: l10n.water,
                  unit: unitService.suffixFor(UnitDimension.liquid),
                  value: waterValue,
                  target: waterTarget,
                  color: Colors.blue,
                ),
              ),
              if (showSugarTile) ...[
                const SizedBox(width: DesignConstants.spacingS),
                Expanded(
                  flex: 3,
                  child: GlassProgressBar(
                    label: l10n.sugar,
                    unit: 'g',
                    value: nutritionData.sugar,
                    target: nutritionData.targetSugar.toDouble(),
                    color: Colors.pink.shade200,
                  ),
                ),
              ],
            ],
          ),
        ),

        // Expanded view extras: sugar, fiber, salt, caffeine
        if (isExpandedView) ...[
          const SizedBox(height: DesignConstants.spacingS),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: GlassProgressBar(
                    label: l10n.sugar,
                    unit: 'g',
                    value: nutritionData.sugar,
                    target: nutritionData.targetSugar.toDouble(),
                    color: Colors.pink.shade200,
                  ),
                ),
                const SizedBox(width: DesignConstants.spacingS),
                Expanded(
                  child: GlassProgressBar(
                    label: l10n.fiber,
                    unit: 'g',
                    value: nutritionData.fiber,
                    target: nutritionData.targetFiber.toDouble(),
                    color: Colors.brown.shade400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: DesignConstants.spacingS),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: GlassProgressBar(
                    label: l10n.salt,
                    unit: 'g',
                    value: nutritionData.salt,
                    target: nutritionData.targetSalt.toDouble(),
                    color: Colors.grey.shade500,
                  ),
                ),
                const SizedBox(width: DesignConstants.spacingS),
                Expanded(
                  child: GlassProgressBar(
                    label: l10n.supplement_caffeine,
                    unit: 'mg',
                    value: nutritionData.caffeine,
                    target: nutritionData.targetCaffeine.toDouble(),
                    color: Colors.brown,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
