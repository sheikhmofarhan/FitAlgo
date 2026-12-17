import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/sources/workout_local_data_source.dart';
import '../../../generated/app_localizations.dart';
import '../domain/models/routine.dart';
import '../domain/repositories/workout_repository.dart';
import '../../../services/haptic_feedback_service.dart';
import 'edit_routine_screen.dart';
import '../../exercise_catalog/presentation/exercise_catalog_screen.dart';
import 'live_workout_screen.dart';
import 'routines_screen.dart';
import 'workout_history_screen.dart';
import '../../../util/design_constants.dart';
import '../../../widgets/common/bottom_content_spacer.dart';
import '../../../widgets/common/common.dart';
import '../../../widgets/common/summary_card.dart';
import '../../../widgets/common/fitness_category_card.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../app/presentation/widgets/glass_bottom_menu.dart';
import 'live_workout_view_model.dart';

/// The central management screen for all workout-related activities.
///
/// Provides quick actions to start an empty workout, launch saved routines,
/// and navigate to workout history, routine management, and the exercise catalog.
class WorkoutHubScreen extends StatefulWidget {
  const WorkoutHubScreen({super.key});

  @override
  State<WorkoutHubScreen> createState() => _WorkoutHubScreenState();
}

class _WorkoutHubScreenState extends State<WorkoutHubScreen> {
  late final Stream<List<Routine>> _routinesStream;
  late final l10n = AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _routinesStream = Provider.of<IWorkoutRepository>(context, listen: false)
        .watchAllRoutines();
  }

  Future<bool> _checkAndHandleOngoingWorkout() async {
    final manager = Provider.of<LiveWorkoutViewModel>(context, listen: false);
    if (!manager.isActive) return true;

    final choice = await showActiveWorkoutConflictDialog(context);
    if (choice == ActiveWorkoutConflictResult.resume) {
      if (mounted && manager.workoutLog != null) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => LiveWorkoutScreen(
              workoutLog: manager.workoutLog!,
              routine: null,
            ),
          ),
        );
      }
      return false;
    } else if (choice == ActiveWorkoutConflictResult.discard) {
      final logId = manager.workoutLog?.id;
      if (logId != null) {
        await WorkoutLocalDataSource.instance.deleteWorkoutLog(logId);
      }
      await manager.clearLocalSessionState();
      return true;
    }

    return false;
  }

  void _startEmptyWorkout() async {
    final canProceed = await _checkAndHandleOngoingWorkout();
    if (!canProceed) return;
    if (!mounted) return;

    final newLog = await WorkoutLocalDataSource.instance.startWorkout(
      routineName: l10n.free_training,
    );
    if (mounted) {
      HapticFeedbackService.instance.confirmationFeedback();
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => LiveWorkoutScreen(workoutLog: newLog),
        ),
      );
    }
  }

  void _startRoutine(Routine routine) async {
    final canProceed = await _checkAndHandleOngoingWorkout();
    if (!canProceed) return;
    if (!mounted) return;

    // Need the full routine details to start.
    final detailedRoutine =
        await WorkoutLocalDataSource.instance.getRoutineById(
      routine.id!,
    );
    if (detailedRoutine == null) return;

    final newLog = await WorkoutLocalDataSource.instance.startWorkout(
      routineName: routine.name,
    );
    if (mounted) {
      HapticFeedbackService.instance.confirmationFeedback();
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => LiveWorkoutScreen(
            routine: detailedRoutine,
            workoutLog: newLog,
          ),
        ),
      );
    }
  }

  Future<void> _createNewRoutine() async {
    // Navigates to the editor for a new routine.
    final created = await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const EditRoutineScreen()));
    if (created == true) {
      HapticFeedbackService.instance.confirmationFeedback();
    }
  }

  void _navigateToCatalog() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const ExerciseCatalogScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final double appBarHeight = MediaQuery.of(context).padding.top;
    const EdgeInsets basePadding = DesignConstants.cardPadding;
    final EdgeInsets finalPadding = basePadding.copyWith(
      top: basePadding.top + appBarHeight,
    );

    final categories = getDefaultWorkoutCategories(
      onBack: _navigateToCatalog,
      onChest: _navigateToCatalog,
      onLegs: _navigateToCatalog,
      onArms: _navigateToCatalog,
      onCardio: _navigateToCatalog,
    );

    return ListView(
      padding: finalPadding,
      children: [
        // ── Featured Workout Hero Card ───────────────────────────────────
        FeaturedWorkoutCard(
          title: 'Stronger\nEvery Day',
          subtitle: 'Full Body · 45 min · All Levels',
          imageUrl:
              'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=800&q=80',
          onStartTap: _startEmptyWorkout,
        ),
        const SizedBox(height: DesignConstants.spacingXL),

        // ── Quick Start ──────────────────────────────────────────────────
        AppSectionHeader(title: l10n.workoutSectionStart),
        _buildPremiumStartCard(context, l10n, isDark),
        const SizedBox(height: DesignConstants.spacingXL),

        // ── Workout Categories ───────────────────────────────────────────
        AppSectionHeader(title: 'Muscle Groups'),
        WorkoutCategoryRow(categories: categories),
        const SizedBox(height: DesignConstants.spacingXL),

        // ── My Plans (Routines) ──────────────────────────────────────────
        AppSectionHeader(title: l10n.workoutSectionMyPlans),
        SizedBox(
          height: 160,
          child: StreamBuilder<List<Routine>>(
            stream: _routinesStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final routines = snapshot.data ?? [];
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: routines.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _buildCreateRoutineCard(context, l10n, isDark);
                  }
                  return _buildRoutineCard(
                    context,
                    routines[index - 1],
                    isDark,
                  );
                },
              );
            },
          ),
        ),
        _buildNavigationTile(
          context: context,
          icon: LucideIcons.list,
          title: l10n.workoutAllRoutines,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const RoutinesScreen(),
            ),
          ),
        ),
        const SizedBox(height: DesignConstants.spacingXL),

        // ── History & Library ─────────────────────────────────────────────
        AppSectionHeader(title: l10n.workoutSectionHistoryLibrary),
        _buildNavigationTile(
          context: context,
          icon: LucideIcons.history,
          title: l10n.workoutEntryWorkouts,
          subtitle: 'View all past sessions',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const WorkoutHistoryScreen(),
            ),
          ),
        ),
        _buildNavigationTile(
          context: context,
          icon: LucideIcons.folder_open,
          title: l10n.drawerExerciseCatalog,
          subtitle: 'Browse all exercises',
          onTap: _navigateToCatalog,
        ),
        const BottomContentSpacer(),
      ],
    );
  }

  /// Premium "Start Empty Workout" button with gradient border.
  Widget _buildPremiumStartCard(
      BuildContext context, AppLocalizations l10n, bool isDark) {
    const accent = Color(0xFFDDFF00);
    return GestureDetector(
      onTap: _startEmptyWorkout,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(DesignConstants.spacingL),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF1C2A00), const Color(0xFF111111)]
                : [const Color(0xFF0F1A00), const Color(0xFF1A1A1A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(DesignConstants.borderRadiusL),
          border: Border.all(
            color: accent.withValues(alpha: 0.35),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.10),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.15),
                borderRadius:
                    BorderRadius.circular(DesignConstants.borderRadiusS),
              ),
              child: const Icon(LucideIcons.plus, size: 20, color: accent),
            ),
            const SizedBox(width: DesignConstants.spacingM),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.startEmptyWorkoutButton,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                Text(
                  'No plan? Just lift.',
                  style: TextStyle(
                    color: accent.withValues(alpha: 0.75),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const Spacer(),
            const Icon(LucideIcons.chevron_right,
                color: Colors.white54, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildCreateRoutineCard(
      BuildContext context, AppLocalizations l10n, bool isDark) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = (screenWidth - 32 - 12) / 2.5;
    return SizedBox(
      width: cardWidth,
      child: Padding(
        padding: const EdgeInsets.only(right: DesignConstants.spacingM),
        child: GestureDetector(
          onTap: _createNewRoutine,
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1C1C1C) : const Color(0xFF111111),
              borderRadius:
                  BorderRadius.circular(DesignConstants.borderRadiusM),
              border: Border.all(
                color: const Color(0xFFDDFF00).withValues(alpha: 0.3),
              ),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(LucideIcons.plus, size: 28, color: Color(0xFFDDFF00)),
                SizedBox(height: DesignConstants.spacingS),
                Text(
                  'New\nRoutine',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoutineCard(
      BuildContext context, Routine routine, bool isDark) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = (screenWidth - 32 - 12) / 2;
    const accent = Color(0xFFDDFF00);

    return SizedBox(
      width: cardWidth,
      child: Padding(
        padding: const EdgeInsets.only(right: DesignConstants.spacingM),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.circular(DesignConstants.borderRadiusM),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.06),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: DesignConstants.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Routine icon
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius:
                        BorderRadius.circular(DesignConstants.borderRadiusS),
                  ),
                  child:
                      const Icon(LucideIcons.dumbbell, size: 18, color: accent),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      routine.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: DesignConstants.spacingS),
                    GestureDetector(
                      onTap: () => _startRoutine(routine),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: DesignConstants.spacingM,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(
                              DesignConstants.borderRadiusS),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(LucideIcons.play,
                                size: 11, color: Colors.black),
                            const SizedBox(width: 4),
                            Text(
                              l10n.start_button,
                              style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w800,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const accent = Color(0xFFDDFF00);

    return SummaryCard(
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: isDark ? 0.15 : 0.12),
            borderRadius: BorderRadius.circular(DesignConstants.borderRadiusS),
          ),
          child: Icon(icon, color: accent, size: 20),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.5)
                      : Colors.black.withValues(alpha: 0.45),
                ),
              )
            : null,
        trailing: const Icon(LucideIcons.chevron_right),
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignConstants.borderRadiusM),
        ),
      ),
    );
  }
}
