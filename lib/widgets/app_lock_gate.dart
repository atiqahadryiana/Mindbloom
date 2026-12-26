import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/wellness_store.dart';
import '../theme/app_tokens.dart';
import 'help_now.dart';

class AppLockGate extends StatefulWidget {
  const AppLockGate({super.key, required this.child});

  final Widget child;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  final _pinController = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pinController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      context.read<WellnessStore>().lockApp();
    }
  }

  void _unlock() {
    final pin = _pinController.text.trim();
    final ok = context.read<WellnessStore>().unlockApp(pin);
    if (!ok) {
      setState(() => _error = 'That PIN does not match. Please try again.');
      return;
    }
    _pinController.clear();
    setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<WellnessStore>();
    if (!store.isLocked) {
      return widget.child;
    }

    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 10, 8, 0),
                child: HelpNowButton(),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppBreakpoints.authMaxWidth,
                    ),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Icon(
                              Icons.lock_outline,
                              size: 44,
                              color: scheme.primary,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'MindBloom is locked',
                              textAlign: TextAlign.center,
                              style: textTheme.headlineSmall,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Enter your PIN to open your private space.',
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            TextField(
                              controller: _pinController,
                              keyboardType: TextInputType.number,
                              obscureText: true,
                              maxLength: 6,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _unlock(),
                              decoration: InputDecoration(
                                labelText: 'PIN',
                                counterText: '',
                                errorText: _error,
                                prefixIcon: const Icon(Icons.pin_outlined),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            ElevatedButton.icon(
                              onPressed: _unlock,
                              icon: const Icon(Icons.lock_open_outlined),
                              label: const Text('Unlock'),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Get help now stays available anytime, even while locked.',
                              textAlign: TextAlign.center,
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
