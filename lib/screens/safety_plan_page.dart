import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/wellness_models.dart';
import '../state/wellness_store.dart';
import '../theme/app_tokens.dart';
import '../widgets/responsive_page.dart';

class SafetyPlanPage extends StatefulWidget {
  const SafetyPlanPage({super.key});

  @override
  State<SafetyPlanPage> createState() => _SafetyPlanPageState();
}

class _SafetyPlanPageState extends State<SafetyPlanPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _warningController;
  late final TextEditingController _copingController;
  late final TextEditingController _placesController;

  @override
  void initState() {
    super.initState();
    final plan = context.read<WellnessStore>().safetyPlan;
    _nameController =
        TextEditingController(text: plan.trustedContactName ?? '');
    _phoneController =
        TextEditingController(text: plan.trustedContactPhone ?? '');
    _warningController =
        TextEditingController(text: plan.warningSigns.join('\n'));
    _copingController =
        TextEditingController(text: plan.copingSteps.join('\n'));
    _placesController = TextEditingController(text: plan.safePlaces.join('\n'));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _warningController.dispose();
    _copingController.dispose();
    _placesController.dispose();
    super.dispose();
  }

  List<String> _splitLines(String text) => text
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();

  void _save() {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    context.read<WellnessStore>().updateSafetyPlan(
          SafetyPlan(
            trustedContactName: name.isEmpty ? null : name,
            trustedContactPhone: phone.isEmpty ? null : phone,
            warningSigns: _splitLines(_warningController.text),
            copingSteps: _splitLines(_copingController.text),
            safePlaces: _splitLines(_placesController.text),
          ),
        );
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Safety plan saved privately on this device.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ResponsiveListView(
      children: [
        Text('My safety plan', style: textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(
          'Prepare gentle reminders for hard days. Everything stays privately on your device.',
          style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Trusted contact', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    hintText: 'e.g., Sister, Best friend, Counsellor',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone number',
                    hintText: 'e.g., 012-345 6789',
                    prefixIcon: Icon(Icons.call_outlined),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Personal prompts', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _warningController,
                  minLines: 2,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Early warning signs (one per line)',
                    hintText: 'e.g., Skipping meals, feeling numb',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _copingController,
                  minLines: 2,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Things that help me calm down (one per line)',
                    hintText: 'e.g., 4-6 breathing, warm shower, walk outside',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _placesController,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Safe places (one per line)',
                    hintText: 'e.g., Campus library quiet corner, home',
                    alignLabelWithHint: true,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.lock_outline),
          label: const Text('Save safety plan'),
        ),
      ],
    );
  }
}
