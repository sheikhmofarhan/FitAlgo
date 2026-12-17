// lib/features/profile/presentation/profile_screen.dart
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../domain/repositories/profile_repository.dart';
import '../domain/models/user_gender.dart';
import '../../../data/drift_database.dart' as db; // Access to Profile class
import '../../../generated/app_localizations.dart';
import 'goals_screen.dart';
import '../../onboarding/presentation/onboarding_screen.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../../services/profile_service.dart';
import '../../../services/unit_service.dart';
import '../../app/presentation/about_screen.dart';
import '../../../util/design_constants.dart';
import '../../../widgets/common/common.dart';
import '../../../widgets/common/bottom_content_spacer.dart';
import '../../app/presentation/widgets/glass_bottom_menu.dart';
import '../../../widgets/common/summary_card.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../widgets/common/fitness_category_card.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

/// A screen for managing user-specific identity and data.
class ProfileScreen extends StatefulWidget {
  final IProfileRepository? repository;

  const ProfileScreen({super.key, this.repository});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final IProfileRepository _repository =
      widget.repository ?? context.read<IProfileRepository>();
  db.Profile? _userProfile;
  bool _isLoading = true;

  bool _shouldReloadAfterSettings(bool? result) {
    return result == true || (result == null && !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS);
  }

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    try {
      final profileMap = await _repository.getUserProfile();
      // Map back to a Profile object or similar if available, or just mock one.
      // Wait, what does `getUserProfile` return in DatabaseHelper?
      // Let's check: in DatabaseHelper, `getUserProfile()` query returns a Drift `Profile?` object!
      // But in our ProfileRepository:
      // `Future<Map<String, dynamic>?> getUserProfile()` -> wait, did we define `Future<Map<String, dynamic>?>`?
      // Ah! DatabaseHelper's `getUserProfile()` actually returns `Future<db.Profile?>`. Let's check!
      // Let's see: yes, since they are in drift_database.dart, let's keep it as `db.Profile?` in `ProfileRepository`.
      // Let's make sure our `ProfileRepository` is updated to correctly match the return types of DatabaseHelper!
      // Actually, we can define `getUserProfile` as returning `Future<db.Profile?>`. Let's check!
      // Yes, DatabaseHelper has:
      // `Future<db.Profile?> getUserProfile() async { ... }`
      // and `Future<void> saveUserProfile({ required String username, required DateTime? birthday, required int? height, required String? gender })`
      // Wait! The call to `saveUserProfile` in `profile_screen.dart` was:
      // `await DatabaseHelper.instance.saveUserProfile(name: nameCtrl.text.trim(), ...)`
      // Let's update `ProfileRepository` to delegate exactly to DatabaseHelper.
      // Let's write `profile_screen.dart` delegating correctly.

      if (mounted) {
        setState(() {
          // Since we can query it directly:
          _userProfile = profileMap;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('ProfileScreen: failed to load profile data: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _calculateAge(DateTime? birthday) {
    if (birthday == null) return '';
    final now = DateTime.now();
    int age = now.year - birthday.year;
    if (now.month < birthday.month ||
        (now.month == birthday.month && now.day < birthday.day)) {
      age--;
    }
    return AppLocalizations.of(context)!.yearsOld(age);
  }

  Future<void> _showEditProfileDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final unitService = context.read<UnitService>();

    final nameCtrl = TextEditingController(text: _userProfile?.username ?? '');
    DateTime? selectedDate = _userProfile?.birthday;
    String? selectedGender = _userProfile?.gender ?? 'male';
    final heightCtrl = TextEditingController(
      text: _userProfile?.height == null
          ? ''
          : unitService
              .convertDisplayValue(
                _userProfile!.height!.toDouble(),
                UnitDimension.height,
              )
              .toStringAsFixed(1)
              .replaceAll('.0', ''),
    );

    await showGlassBottomMenu(
      context: context,
      title: l10n.profileEdit,
      contentBuilder: (ctx, close) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final dateText = selectedDate == null
                ? l10n.selectBirthday
                : DateFormat.yMMMd(
                    Localizations.localeOf(context).toString(),
                  ).format(selectedDate!);

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.onboardingNameLabel,
                    prefixIcon: const Icon(LucideIcons.user),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(DesignConstants.borderRadiusM),
                    ),
                  ),
                ),
                const SizedBox(height: DesignConstants.spacingM),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showAdaptiveDatePicker(
                            context: context,
                            initialDate: selectedDate ?? DateTime(2000),
                            firstDate: DateTime(1900),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setModalState(() => selectedDate = picked);
                          }
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: l10n.onboardingDobLabel,
                            prefixIcon: const Icon(LucideIcons.cake),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(DesignConstants.borderRadiusM),
                            ),
                          ),
                          child: Text(
                            dateText,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: DesignConstants.spacingM),
                    Expanded(
                      child: PlatformAdaptiveDropdownFormField<String>(
                        initialValue: selectedGender,
                        decoration: InputDecoration(
                          labelText: l10n.onboardingGenderLabel,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(DesignConstants.borderRadiusM),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10,
                            vertical: DesignConstants.spacingL,
                          ),
                        ),
                        items: [
                          DropdownMenuItem(
                            value: 'male',
                            child: Text(l10n.genderMale),
                          ),
                          DropdownMenuItem(
                            value: 'female',
                            child: Text(l10n.genderFemale),
                          ),
                          DropdownMenuItem(
                            value: 'diverse',
                            child: Text(l10n.genderDiverse),
                          ),
                        ],
                        onChanged: (val) =>
                            setModalState(() => selectedGender = val),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: DesignConstants.spacingXL),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          close();
                          Navigator.of(ctx).pop();
                        },
                        child: Text(l10n.cancel),
                      ),
                    ),
                    const SizedBox(width: DesignConstants.spacingM),
                    Expanded(
                      child: FilledButton(
                        onPressed: () async {
                          final parsedHeight = double.tryParse(
                            heightCtrl.text.replaceAll(',', '.'),
                          );
                          final heightMetric = parsedHeight == null
                              ? null
                              : unitService
                                  .convertToMetric(
                                    parsedHeight,
                                    UnitDimension.height,
                                  )
                                  .round();

                          final profileService = context.read<ProfileService>();
                          await _repository.saveUserProfile(
                            name: nameCtrl.text.trim(),
                            birthday: selectedDate,
                            height: heightMetric,
                            gender: selectedGender,
                          );
                          if (selectedGender != null) {
                            await profileService.updateGender(
                              UserGender.fromString(selectedGender),
                              _repository,
                            );
                          }
                          if (!ctx.mounted) return;
                          close();
                          Navigator.of(ctx).pop();
                          _loadProfileData();
                        },
                        child: Text(l10n.save),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final profileService = Provider.of<ProfileService>(context);
    final double topPadding =
        MediaQuery.of(context).padding.top + kToolbarHeight;

    final String displayName = _userProfile?.username?.isNotEmpty == true
        ? _userProfile!.username!
        : 'Dein Name';

    final String ageString = _calculateAge(_userProfile?.birthday);

    String genderString = '';
    if (_userProfile?.gender == 'male') {
      genderString = l10n.genderMale;
    } else if (_userProfile?.gender == 'female') {
      genderString = l10n.genderFemale;
    } else if (_userProfile?.gender == 'diverse') {
      genderString = l10n.genderDiverse;
    }

    final String subline = [
      ageString,
      genderString,
    ].where((s) => s.isNotEmpty).join(' • ');

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(title: l10n.profileScreenTitle),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: DesignConstants.cardPadding.copyWith(
                top: DesignConstants.cardPadding.top + topPadding,
              ),
              children: [
                // ── Premium Profile Header Card ─────────────────────
                Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1A2800), Color(0xFF111111)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(
                        DesignConstants.borderRadiusL),
                    border: Border.all(
                      color: const Color(0xFFDDFF00).withValues(alpha: 0.25),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: InkWell(
                    borderRadius:
                        BorderRadius.circular(DesignConstants.borderRadiusL),
                    onTap: _showEditProfileDialog,
                    child: Padding(
                      padding: const EdgeInsets.all(DesignConstants.spacingL),
                      child: Row(
                        children: [
                          // Avatar with lime-green ring
                          GestureDetector(
                            onTap: () async {
                              await profileService.pickAndSaveProfileImage();
                            },
                            child: Stack(
                              children: [
                                Container(
                                  width: 76,
                                  height: 76,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: const Color(0xFFDDFF00),
                                      width: 2.5,
                                    ),
                                  ),
                                  child: ClipOval(
                                    child: profileService.profileImagePath != null
                                        ? Image.file(
                                            File(profileService.profileImagePath!),
                                            key: ValueKey(
                                              '${profileService.profileImagePath}${profileService.cacheBuster}',
                                            ),
                                            fit: BoxFit.cover,
                                          )
                                        : Container(
                                            color: const Color(0xFF1C2A00),
                                            child: const Icon(
                                              LucideIcons.user,
                                              size: 36,
                                              color: Color(0xFFDDFF00),
                                            ),
                                          ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFDDFF00),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFF111111),
                                        width: 2,
                                      ),
                                    ),
                                    child: const Icon(
                                      LucideIcons.camera,
                                      size: 10,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: DesignConstants.spacingL),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  displayName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 20,
                                    letterSpacing: -0.3,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (subline.isNotEmpty) ...
                                  [
                                    const SizedBox(height: 3),
                                    Text(
                                      subline,
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                            alpha: 0.55),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ]
                                else ...
                                  [
                                    const SizedBox(height: 3),
                                    Text(
                                      l10n.profileTapToSetUp,
                                      style: const TextStyle(
                                        color: Color(0xFFDDFF00),
                                        fontSize: 12,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ],
                                const SizedBox(height: DesignConstants.spacingS),
                                // FitAlgo athlete badge
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDDFF00)
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(
                                        DesignConstants.borderRadiusS),
                                    border: Border.all(
                                      color: const Color(0xFFDDFF00)
                                          .withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: const Text(
                                    '🏋️ FitAlgo Athlete',
                                    style: TextStyle(
                                      color: Color(0xFFDDFF00),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            LucideIcons.pencil,
                            color: Colors.white38,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (profileService.profileImagePath != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () async {
                        await profileService.deleteProfileImage();
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red.shade400,
                      ),
                      child: Text(l10n.delete_profile_picture_button),
                    ),
                  ),
                const SizedBox(height: DesignConstants.spacingM),

                // ── Achievement Banner ────────────────────────────
                AchievementBannerCard(
                  title: 'Achievement Unlocked!',
                  subtitle: 'Tracking consistently — keep it up!',
                  icon: LucideIcons.trophy,
                  accentColor: const Color(0xFFFFD700),
                ),
                const SizedBox(height: DesignConstants.spacingL),

                // ── Navigation Cards ───────────────────────────────
                _buildNavigationCard(
                  icon: LucideIcons.flag,
                  title: l10n.my_goals,
                  subtitle: l10n.my_goals_description,
                  accentColor: const Color(0xFFDDFF00),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            GoalsScreen(repository: _repository),
                      ),
                    );
                  },
                ),
                _buildNavigationCard(
                  icon: LucideIcons.settings,
                  title: l10n.settingsTitle,
                  subtitle: l10n.settingsDescription,
                  accentColor: Colors.blue.shade400,
                  onTap: () async {
                    final result = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(
                        builder: (context) => const SettingsScreen(),
                      ),
                    );
                    if (_shouldReloadAfterSettings(result) && mounted) {
                      _loadProfileData();
                    }
                  },
                ),
                _buildOnboardingCard(l10n),
                const SizedBox(height: DesignConstants.spacingM),
                AppSectionHeader(title: l10n.about_section),
                _buildNavigationCard(
                  icon: LucideIcons.info,
                  title: l10n.about_fitalgo,
                  subtitle: l10n.app_version,
                  accentColor: Colors.purple.shade300,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const AboutScreen(),
                      ),
                    );
                  },
                ),
                const BottomContentSpacer(),
              ],
            ),
    );
  }

  Widget _buildNavigationCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color accentColor = const Color(0xFFDDFF00),
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SummaryCard(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: DesignConstants.spacingL,
          vertical: DesignConstants.spacingS,
        ),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: isDark ? 0.15 : 0.10),
            borderRadius:
                BorderRadius.circular(DesignConstants.borderRadiusS),
          ),
          child: Icon(icon, color: accentColor, size: 22),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : Colors.black87,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: isDark
                ? Colors.white.withValues(alpha: 0.5)
                : Colors.black.withValues(alpha: 0.45),
          ),
        ),
        trailing: const Icon(LucideIcons.chevron_right),
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignConstants.borderRadiusM),
        ),
      ),
    );
  }

  Widget _buildOnboardingCard(AppLocalizations l10n) {
    final theme = Theme.of(context);
    return SummaryCard(
      child: ListTile(
        leading: Icon(
          LucideIcons.graduation_cap,
          size: 36,
          color: theme.colorScheme.primary,
        ),
        title: Text(
          l10n.onbShowTutorialAgain,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(l10n.onbFinishBody, style: theme.textTheme.bodyMedium),
        trailing: const Icon(LucideIcons.chevron_right),
        onTap: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const OnboardingScreen()));
        },
        contentPadding: const EdgeInsets.symmetric(horizontal: DesignConstants.spacingL,
          vertical: DesignConstants.spacingM,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DesignConstants.borderRadiusM)),
      ),
    );
  }
}
