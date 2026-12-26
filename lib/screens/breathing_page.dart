import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';
import '../widgets/responsive_page.dart';

class _BreathingPattern {
  const _BreathingPattern({
    required this.name,
    required this.description,
    required this.steps,
  });

  final String name;
  final String description;
  final List<_BreathStep> steps;
}

class _BreathStep {
  const _BreathStep({
    required this.label,
    required this.seconds,
    required this.scale,
  });

  final String label;
  final int seconds;
  final double scale;
}

class BreathingPage extends StatefulWidget {
  const BreathingPage({super.key});

  @override
  State<BreathingPage> createState() => _BreathingPageState();
}

class _BreathingPageState extends State<BreathingPage> {
  static const List<_BreathingPattern> _patterns = [
    _BreathingPattern(
      name: 'Box 4-4-4-4',
      description: 'Steady and grounding when your mind feels busy.',
      steps: [
        _BreathStep(label: 'Breathe in', seconds: 4, scale: 1.0),
        _BreathStep(label: 'Hold gently', seconds: 4, scale: 1.0),
        _BreathStep(label: 'Breathe out', seconds: 4, scale: 0.62),
        _BreathStep(label: 'Rest', seconds: 4, scale: 0.62),
      ],
    ),
    _BreathingPattern(
      name: '4-7-8 Rest',
      description: 'A slower exhale for winding down or settling tension.',
      steps: [
        _BreathStep(label: 'Breathe in', seconds: 4, scale: 1.0),
        _BreathStep(label: 'Hold gently', seconds: 7, scale: 1.0),
        _BreathStep(label: 'Breathe out', seconds: 8, scale: 0.62),
      ],
    ),
    _BreathingPattern(
      name: 'Gentle 4-6',
      description: 'Simple, easy pacing with no breath holding.',
      steps: [
        _BreathStep(label: 'Breathe in', seconds: 4, scale: 1.0),
        _BreathStep(label: 'Breathe out', seconds: 6, scale: 0.62),
      ],
    ),
  ];

  int _patternIndex = 0;
  int _stepIndex = 0;
  late int _secondsLeft;
  int _completedCycles = 0;
  bool _running = false;
  Timer? _timer;

  _BreathingPattern get _pattern => _patterns[_patternIndex];
  _BreathStep get _currentStep => _pattern.steps[_stepIndex];

  @override
  void initState() {
    super.initState();
    _secondsLeft = _pattern.steps.first.seconds;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _selectPattern(int index) {
    _timer?.cancel();
    setState(() {
      _running = false;
      _patternIndex = index;
      _stepIndex = 0;
      _secondsLeft = _patterns[index].steps.first.seconds;
      _completedCycles = 0;
    });
  }

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }

    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsLeft > 1) {
        setState(() => _secondsLeft--);
        return;
      }

      setState(() {
        final nextIndex = (_stepIndex + 1) % _pattern.steps.length;
        if (nextIndex == 0) {
          _completedCycles++;
        }
        _stepIndex = nextIndex;
        _secondsLeft = _pattern.steps[nextIndex].seconds;
      });
    });
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _stepIndex = 0;
      _secondsLeft = _pattern.steps.first.seconds;
      _completedCycles = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final circleTargetScale = _running ? _currentStep.scale : 0.78;
    final availableWidth = MediaQuery.sizeOf(context).width;
    final circleSize = (availableWidth * 0.56).clamp(160.0, 224.0);

    return ResponsiveListView(
      children: [
        Text('Guided breathing', style: textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(
          'Even one slow breath counts. Pause whenever you want.',
          style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < _patterns.length; i++)
              ChoiceChip(
                label: Text(_patterns[i].name),
                selected: _patternIndex == i,
                selectedColor: scheme.primaryContainer,
                onSelected: (_) => _selectPattern(i),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          _pattern.description,
          style: textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.xl),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xxl,
            ),
            child: Column(
              children: [
                SizedBox(
                  height: circleSize,
                  width: circleSize,
                  child: Center(
                    child: AnimatedContainer(
                      duration: disableAnimations
                          ? Duration.zero
                          : Duration(
                              seconds: _running ? _currentStep.seconds : 1,
                            ),
                      curve: Curves.easeInOut,
                      width: circleSize * circleTargetScale,
                      height: circleSize * circleTargetScale,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: scheme.primary.withValues(alpha: 0.45),
                          width: 2,
                        ),
                      ),
                      child: Semantics(
                        liveRegion: true,
                        label: _running
                            ? '${_currentStep.label}, $_secondsLeft seconds remaining'
                            : 'Ready to begin breathing exercise',
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _running ? _currentStep.label : 'Ready 🌿',
                              textAlign: TextAlign.center,
                              style: textTheme.titleMedium?.copyWith(
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$_secondsLeft',
                              style: textTheme.headlineMedium?.copyWith(
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  _completedCycles == 0
                      ? 'Follow the rhythm at your own pace'
                      : _completedCycles == 1
                          ? '1 calm cycle completed'
                          : '$_completedCycles calm cycles completed',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _toggle,
                        icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                        label: Text(_running ? 'Pause' : 'Start'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    IconButton.filledTonal(
                      onPressed: _reset,
                      tooltip: 'Reset breathing exercise',
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
