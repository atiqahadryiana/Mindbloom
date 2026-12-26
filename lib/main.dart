import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'auth/auth_controller.dart';
import 'auth/auth_repository.dart';
import 'auth/auth_wrapper.dart';
import 'screens/home_page.dart';
import 'screens/info_page.dart';
import 'screens/login_page.dart';
import 'state/wellness_store.dart';
import 'theme/app_theme.dart';
import 'theme/app_theme_controller.dart';
import 'theme/app_tokens.dart';
import 'widgets/app_lock_gate.dart';
import 'widgets/help_now.dart';
import 'widgets/responsive_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final authRepository = await AuthRepository.bootstrap();
  final wellnessStore = WellnessStore();
  await wellnessStore.load();
  runApp(MindBloomApp(
    authRepository: authRepository,
    wellnessStore: wellnessStore,
  ));
}

class MindBloomApp extends StatefulWidget {
  const MindBloomApp({
    super.key,
    required this.authRepository,
    this.wellnessStore,
  });

  final AuthRepository authRepository;
  final WellnessStore? wellnessStore;

  @override
  State<MindBloomApp> createState() => _MindBloomAppState();
}

class _MindBloomAppState extends State<MindBloomApp> {
  late final AppThemeController _themeController;
  late final WellnessStore _wellnessStore;
  late final bool _ownsStore;

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.wellnessStore == null;
    _wellnessStore = widget.wellnessStore ?? WellnessStore();
    if (!_wellnessStore.isLoaded) {
      _wellnessStore.load();
    }

    final initialTheme = AppThemeController.themes.firstWhere(
      (t) => t.name == _wellnessStore.themeName,
      orElse: () => AppThemeController.themes.first,
    );
    _themeController = AppThemeController(
      initialTheme: initialTheme,
      initialThemeMode: _wellnessStore.themeMode,
    );
    _themeController.addListener(_syncThemeToStore);
  }

  void _syncThemeToStore() {
    _wellnessStore.updateAppearance(
      themeName: _themeController.value.name,
      themeMode: _themeController.themeMode,
    );
  }

  @override
  void dispose() {
    _themeController.removeListener(_syncThemeToStore);
    _themeController.dispose();
    if (_ownsStore) {
      _wellnessStore.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppThemeScope(
      controller: _themeController,
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => AuthController(widget.authRepository),
          ),
          ChangeNotifierProvider.value(value: _wellnessStore),
        ],
        child: ListenableBuilder(
          listenable: _themeController,
          builder: (context, _) {
            final softTheme = _themeController.value;
            return MaterialApp(
              title: 'MindBloom',
              debugShowCheckedModeBanner: false,
              theme: buildLightTheme(softTheme),
              darkTheme: buildDarkTheme(softTheme),
              themeMode: _themeController.themeMode,
              routes: {
                '/login': (context) => const LoginPage(),
                '/home': (context) => const HomePage(),
                '/about': (context) => const InfoPage(),
              },
              home: const AppLockGate(child: AuthWrapper()),
            );
          },
        ),
      ),
    );
  }
}

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  final PageController _controller = PageController();
  int _page = 0;
  String _selectedGoal = 'Stress less';

  static const List<_GoalOption> _goals = [
    _GoalOption('Stress less', Icons.air_outlined),
    _GoalOption('Sleep better', Icons.bedtime_outlined),
    _GoalOption('Manage anxiety', Icons.psychology_alt_outlined),
    _GoalOption('Build gentle habits', Icons.task_alt),
    _GoalOption('Find support', Icons.menu_book),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goToLogin() {
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _back() {
    if (_page == 0) return;
    _controller.previousPage(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  void _next() {
    if (_page == 2) {
      _goToLogin();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: ResponsivePageContainer(
          maxWidth: AppBreakpoints.authMaxWidth + 120,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            children: [
              Row(
                children: [
                  if (_page > 0) ...[
                    IconButton(
                      tooltip: 'Back',
                      onPressed: _back,
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Icon(
                    Icons.local_florist_rounded,
                    color: scheme.primary,
                    size: 26,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'MindBloom',
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  const HelpNowButton(compact: true),
                ],
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (page) => setState(() => _page = page),
                  children: [
                    const _WelcomeStep(),
                    _GoalStep(
                      goals: _goals,
                      selectedGoal: _selectedGoal,
                      onSelected: (goal) =>
                          setState(() => _selectedGoal = goal),
                    ),
                    _ReadyStep(goal: _selectedGoal),
                  ],
                ),
              ),
              _PageDots(currentPage: _page, pageCount: 3),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _next,
                  child: Text(_page == 2 ? 'Create my space' : 'Continue'),
                ),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: _goToLogin,
                child: const Text('Already have an account? Log in'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep();

  @override
  Widget build(BuildContext context) {
    return const _OnboardingStep(
      icon: Icons.self_improvement,
      title: 'Take a mindful minute',
      text:
          'Check in with how you feel, plan one small task, and keep support close when the day feels heavy.',
    );
  }
}

class _GoalStep extends StatelessWidget {
  const _GoalStep({
    required this.goals,
    required this.selectedGoal,
    required this.onSelected,
  });

  final List<_GoalOption> goals;
  final String selectedGoal;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      children: [
        Text('What brings you here?', style: textTheme.headlineMedium),
        const SizedBox(height: 10),
        Text(
          'Choose a focus so MindBloom can start with the right tools.',
          style: textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        for (final goal in goals) ...[
          _GoalTile(
            goal: goal,
            isSelected: selectedGoal == goal.label,
            onTap: () => onSelected(goal.label),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _ReadyStep extends StatelessWidget {
  const _ReadyStep({required this.goal});

  final String goal;

  @override
  Widget build(BuildContext context) {
    return _OnboardingStep(
      icon: Icons.check_circle_outline,
      title: 'Your first step is ready',
      text:
          "We will start with '$goal' and bring you into Home for mood check-ins, gentle planning, and support.",
    );
  }
}

class _OnboardingStep extends StatelessWidget {
  const _OnboardingStep({
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 16),
              Container(
                width: 172,
                height: 172,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: scheme.onPrimaryContainer,
                  size: 72,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              Text(
                text,
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalTile extends StatelessWidget {
  const _GoalTile({
    required this.goal,
    required this.isSelected,
    required this.onTap,
  });

  final _GoalOption goal;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: isSelected,
      label: goal.label,
      child: InkWell(
        borderRadius: AppRadii.input,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isSelected ? scheme.primaryContainer : scheme.surface,
            borderRadius: AppRadii.input,
            border: Border.all(
              color: isSelected ? scheme.primary : scheme.outlineVariant,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
                child: Icon(goal.icon, color: scheme.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  goal.label,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle, color: scheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.currentPage, required this.pageCount});

  final int currentPage;
  final int pageCount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var index = 0; index < pageCount; index++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: currentPage == index ? 24 : 8,
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: currentPage == index
                  ? scheme.primary
                  : scheme.outlineVariant,
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
          ),
      ],
    );
  }
}

class _GoalOption {
  const _GoalOption(this.label, this.icon);

  final String label;
  final IconData icon;
}
