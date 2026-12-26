import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth/auth_controller.dart';
import '../models/wellness_models.dart';
import '../state/wellness_store.dart';
import '../theme/app_theme_controller.dart';
import '../theme/app_tokens.dart';
import '../widgets/responsive_page.dart';
import '../widgets/section_header.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  void _openEditProfile(UserProfileData profile) {
    final nameController = TextEditingController(text: profile.name);
    final emailController = TextEditingController(text: profile.email);
    final ageController = TextEditingController(text: profile.age);
    final reminderController =
        TextEditingController(text: profile.reminderNote);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            bottom:
                MediaQuery.viewInsetsOf(sheetContext).bottom + AppSpacing.lg,
            top: AppSpacing.xs,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Edit profile',
                  style: Theme.of(sheetContext).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: nameController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.mail_outline),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: ageController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Age',
                    prefixIcon: Icon(Icons.cake_outlined),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: reminderController,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Reminder note',
                    prefixIcon: Icon(Icons.notifications_none),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                ElevatedButton.icon(
                  onPressed: () {
                    context.read<WellnessStore>().updateProfile(
                          profile.copyWith(
                            name: nameController.text.trim().isEmpty
                                ? profile.name
                                : nameController.text.trim(),
                            email: emailController.text.trim(),
                            age: ageController.text.trim(),
                            reminderNote:
                                reminderController.text.trim().isEmpty
                                    ? profile.reminderNote
                                    : reminderController.text.trim(),
                          ),
                        );
                    Navigator.pop(sheetContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Profile updated')),
                    );
                  },
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save changes'),
                ),
              ],
            ),
          ),
        );
      },
    ).whenComplete(() {
      nameController.dispose();
      emailController.dispose();
      ageController.dispose();
      reminderController.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<WellnessStore>();
    final profile = store.profile;
    final themeController = AppThemeScope.of(context);
    final activeTheme = themeController.value;
    final scheme = Theme.of(context).colorScheme;

    return ResponsiveListView(
      children: [
        _ProfileHeader(
          name: profile.name,
          email: profile.email.isEmpty ? 'Local device profile' : profile.email,
          onEdit: () => _openEditProfile(profile),
        ),
        const SizedBox(height: AppSpacing.md),
        _WellnessSnapshot(
          checkIns: store.moods.length,
          tasksDone: store.completedTaskCount,
          reflections: store.journalEntries.length,
        ),
        const SizedBox(height: AppSpacing.lg),
        const SectionHeader(title: 'Appearance'),
        const SizedBox(height: AppSpacing.xs),
        _ThemeModeSelector(
          themeMode: themeController.themeMode,
          onChanged: themeController.setThemeMode,
        ),
        const SizedBox(height: AppSpacing.sm),
        _ThemeSelector(
          activeTheme: activeTheme,
          onThemeSelected: themeController.selectTheme,
        ),
        const SizedBox(height: AppSpacing.lg),
        const SectionHeader(title: 'Account & privacy'),
        const SizedBox(height: AppSpacing.xs),
        _ProfileInfoTile(
          icon: Icons.cake_outlined,
          label: 'Age',
          value: profile.age.isEmpty ? 'Not added' : profile.age,
        ),
        const SizedBox(height: AppSpacing.xs),
        _ProfileInfoTile(
          icon: Icons.mail_outline,
          label: 'Email',
          value: profile.email.isEmpty ? 'Not added' : profile.email,
        ),
        const SizedBox(height: AppSpacing.xs),
        _ProfileInfoTile(
          icon: Icons.notifications_none,
          label: 'Reminders',
          value: profile.reminderNote,
        ),
        const SizedBox(height: AppSpacing.xs),
        _ProfileInfoTile(
          icon: Icons.palette_outlined,
          label: 'Colour theme',
          value: activeTheme.name,
        ),
        const SizedBox(height: AppSpacing.xs),
        const _ProfileInfoTile(
          icon: Icons.privacy_tip_outlined,
          label: 'Privacy',
          value: 'Your entries stay on this device',
        ),
        const SizedBox(height: AppSpacing.lg),
        OutlinedButton.icon(
          onPressed: () => context.read<AuthController>().signOut(),
          icon: const Icon(Icons.logout),
          label: const Text('Sign out'),
          style: OutlinedButton.styleFrom(
            foregroundColor: scheme.error,
            side: BorderSide(color: scheme.error),
            minimumSize: const Size.fromHeight(AppSizes.minTouchTarget),
          ),
        ),
      ],
    );
  }
}

class _ThemeModeSelector extends StatelessWidget {
  const _ThemeModeSelector({
    required this.themeMode,
    required this.onChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Display mode',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.system,
                    icon: Icon(Icons.brightness_auto_outlined),
                    label: Text('System'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: Icon(Icons.light_mode_outlined),
                    label: Text('Light'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode_outlined),
                    label: Text('Dark'),
                  ),
                ],
                selected: {themeMode},
                onSelectionChanged: (selection) => onChanged(selection.first),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.name,
    required this.email,
    required this.onEdit,
  });

  final String name;
  final String email;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 26),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  scheme.primaryContainer,
                  scheme.surface,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: scheme.primary.withValues(alpha: 0.16),
                  child: Icon(
                    Icons.person,
                    color: scheme.primary,
                    size: 40,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  email,
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit Profile'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeSelector extends StatelessWidget {
  const _ThemeSelector({
    required this.activeTheme,
    required this.onThemeSelected,
  });

  final SoftAppTheme activeTheme;
  final ValueChanged<SoftAppTheme> onThemeSelected;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Soft colour palette',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final theme in AppThemeController.themes)
                  _ThemeSwatch(
                    theme: theme,
                    isSelected: activeTheme.name == theme.name,
                    onTap: () => onThemeSelected(theme),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeSwatch extends StatelessWidget {
  const _ThemeSwatch({
    required this.theme,
    required this.isSelected,
    required this.onTap,
  });

  final SoftAppTheme theme;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedBg =
        isDark ? theme.darkPrimaryContainer : theme.primaryTint;

    return Semantics(
      button: true,
      selected: isSelected,
      label: 'Colour theme: ${theme.name}',
      child: InkWell(
        borderRadius: AppRadii.input,
        onTap: onTap,
        child: Container(
          width: 96,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isSelected ? selectedBg : scheme.surfaceContainerLow,
            borderRadius: AppRadii.input,
            border: Border.all(
              color: isSelected ? scheme.primary : scheme.outlineVariant,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: isDark ? theme.primaryLight : theme.primary,
                  shape: BoxShape.circle,
                ),
                child: isSelected
                    ? Icon(
                        Icons.check,
                        size: 18,
                        color: isDark ? theme.primaryDark : Colors.white,
                      )
                    : null,
              ),
              const SizedBox(height: 6),
              Text(
                theme.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WellnessSnapshot extends StatelessWidget {
  const _WellnessSnapshot({
    required this.checkIns,
    required this.tasksDone,
    required this.reflections,
  });

  final int checkIns;
  final int tasksDone;
  final int reflections;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MetricCard(
            value: '$checkIns',
            label: 'Check-ins',
            icon: Icons.mood_outlined,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: _MetricCard(
            value: '$tasksDone',
            label: 'Tasks done',
            icon: Icons.task_alt,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: _MetricCard(
            value: '$reflections',
            label: 'Reflections',
            icon: Icons.auto_stories_outlined,
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        child: Column(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: scheme.onPrimaryContainer, size: 18),
            ),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileInfoTile extends StatelessWidget {
  const _ProfileInfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: ListTile(
        minLeadingWidth: 0,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xxs,
        ),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: scheme.onPrimaryContainer, size: 20),
        ),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(value),
      ),
    );
  }
}
