import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../auth/auth_controller.dart';
import '../models/wellness_models.dart';
import '../security/app_lock_service.dart';
import '../state/wellness_store.dart';
import '../theme/app_theme_controller.dart';
import '../theme/app_tokens.dart';
import '../widgets/mindbloom_app_bar.dart';
import '../widgets/privacy_summary_sheet.dart';
import '../widgets/responsive_page.dart';
import '../widgets/section_header.dart';
import 'safety_plan_page.dart';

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

  Future<void> _showEnablePinDialog() async {
    final pinController = TextEditingController();
    final confirmController = TextEditingController();
    String? error;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Set app lock PIN'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Choose a 4–6 digit PIN to lock MindBloom when you leave the app. Get help now stays accessible even when locked.',
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: pinController,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 6,
                decoration: const InputDecoration(
                  labelText: 'New PIN',
                  counterText: '',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: confirmController,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 6,
                decoration: InputDecoration(
                  labelText: 'Confirm PIN',
                  counterText: '',
                  errorText: error,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final pin = pinController.text.trim();
                final confirm = confirmController.text.trim();
                if (!AppLockService.isValidPin(pin)) {
                  setDialogState(() => error = 'Enter 4 to 6 digits.');
                  return;
                }
                if (pin != confirm) {
                  setDialogState(() => error = 'PINs do not match.');
                  return;
                }
                context.read<WellnessStore>().enableAppLock(pin);
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('App lock enabled.')),
                );
              },
              child: const Text('Enable'),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      pinController.dispose();
      confirmController.dispose();
    });
  }

  Future<void> _showDisablePinDialog() async {
    final pinController = TextEditingController();
    String? error;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Disable app lock'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Enter your current PIN to turn off app lock.'),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: pinController,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 6,
                decoration: InputDecoration(
                  labelText: 'Current PIN',
                  counterText: '',
                  errorText: error,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final ok = context
                    .read<WellnessStore>()
                    .disableAppLock(pinController.text.trim());
                if (!ok) {
                  setDialogState(
                    () => error = 'That PIN does not match.',
                  );
                  return;
                }
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('App lock disabled.')),
                );
              },
              child: const Text('Disable'),
            ),
          ],
        ),
      ),
    ).whenComplete(pinController.dispose);
  }

  Future<void> _showExportDialog(WellnessStore store) async {
    final jsonText = store.exportJson();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Export my data (JSON)'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(
              jsonText,
              style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: jsonText));
              if (!mounted) return;
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Data export copied to clipboard.'),
                ),
              );
            },
            icon: const Icon(Icons.copy_outlined, size: 18),
            label: const Text('Copy JSON'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete all local data?'),
        content: const Text(
          'This removes your moods, tasks, calendar reminders, journal reflections, profile, and app lock from this device. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete all data'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await context.read<WellnessStore>().clearAllData();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All local data has been deleted.')),
    );
  }

  Future<void> _confirmDeleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete account & data?'),
        content: const Text(
          'This permanently deletes your account and clears all local MindBloom data on this device. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete account'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final auth = context.read<AuthController>();
    final store = context.read<WellnessStore>();
    final deleted = await auth.deleteAccount();
    if (!mounted) return;
    if (!deleted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            auth.errorMessage ?? 'Could not delete account right now.',
          ),
        ),
      );
      return;
    }
    await store.clearAllData();
    if (!mounted) return;
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  Future<void> _signOut() async {
    await context.read<AuthController>().signOut();
    if (!mounted) return;
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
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
        const SectionHeader(title: 'Privacy & security'),
        const SizedBox(height: AppSpacing.xs),
        Card(
          child: ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                store.isAppLockEnabled
                    ? Icons.lock_outline
                    : Icons.lock_open_outlined,
                color: scheme.onPrimaryContainer,
                size: 20,
              ),
            ),
            title: const Text(
              'App lock (PIN)',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              store.isAppLockEnabled
                  ? 'Protected with your 4–6 digit PIN'
                  : 'Optional PIN lock when you leave MindBloom',
            ),
            trailing: TextButton(
              onPressed: store.isAppLockEnabled
                  ? _showDisablePinDialog
                  : _showEnablePinDialog,
              child: Text(store.isAppLockEnabled ? 'Disable' : 'Enable'),
            ),
          ),
        ),
        if (store.isAppLockEnabled) ...[
          const SizedBox(height: AppSpacing.xs),
          OutlinedButton.icon(
            onPressed: store.lockApp,
            icon: const Icon(Icons.lock_outline),
            label: const Text('Lock app now'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(AppSizes.minTouchTarget),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xs),
        Card(
          child: ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.download_outlined,
                color: scheme.onPrimaryContainer,
                size: 20,
              ),
            ),
            title: const Text(
              'Export my data',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: const Text('Preview or copy a JSON backup'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showExportDialog(store),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Card(
          child: ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.shield_outlined,
                color: scheme.onPrimaryContainer,
                size: 20,
              ),
            ),
            title: const Text(
              'My safety plan',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: const Text('Trusted contact & calming reminders'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const Scaffold(
                  appBar: MindBloomAppBar(title: 'Safety plan'),
                  body: SafetyPlanPage(),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Card(
          child: ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.privacy_tip_outlined,
                color: scheme.onPrimaryContainer,
                size: 20,
              ),
            ),
            title: const Text(
              'Privacy & Data Notice',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: const Text('Malaysia PDPA 2010 summary'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showPrivacySummarySheet(context),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Card(
          child: ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: scheme.errorContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.delete_outline,
                color: scheme.onErrorContainer,
                size: 20,
              ),
            ),
            title: const Text(
              'Delete all local data',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: const Text('Erase entries saved on this device'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _confirmDeleteAllData,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const SectionHeader(title: 'Account'),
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
        const SizedBox(height: AppSpacing.lg),
        if (!auth.isGuest) ...[
          OutlinedButton.icon(
            onPressed: _confirmDeleteAccount,
            icon: const Icon(Icons.person_remove_outlined),
            label: const Text('Delete account'),
            style: OutlinedButton.styleFrom(
              foregroundColor: scheme.error,
              side: BorderSide(color: scheme.error),
              minimumSize: const Size.fromHeight(AppSizes.minTouchTarget),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        OutlinedButton.icon(
          onPressed: _signOut,
          icon: const Icon(Icons.logout),
          label: Text(auth.isGuest ? 'Leave guest mode' : 'Sign out'),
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
