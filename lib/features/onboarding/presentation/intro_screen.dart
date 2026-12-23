import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/spacing.dart';
import '../../../core/widgets/progress_rings.dart';
import '../../../core/widgets/week_bars.dart';

/// Three short slides that show what the app does.
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final _pages = PageController();
  int _page = 0;

  static const _slides = [
    (
      picture: _RingsPicture(),
      title: 'Your day at a glance',
      body: 'See your active minutes and steps fill up as you move.',
    ),
    (
      picture: _TimerPicture(),
      title: 'Follow along, set by set',
      body: 'Stride times your sets and rests, and tracks your route outside.',
    ),
    (
      picture: _BarsPicture(),
      title: 'See if it is working',
      body: 'Look back at your week, month or year whenever you like.',
    ),
  ];

  bool get _isLast => _page == _slides.length - 1;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    if (_isLast) {
      context.push('/signup');
      return;
    }
    _pages.nextPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: PageView(
                      controller: _pages,
                      onPageChanged: (page) => setState(() => _page = page),
                      children: [
                        for (final slide in _slides)
                          _Slide(
                            picture: slide.picture,
                            title: slide.title,
                            body: slide.body,
                          ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: AppSpacing.s,
                    children: [
                      for (var i = 0; i < _slides.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i == _page
                                ? colors.primary
                                : colors.surfaceContainerHighest,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.l),
                  FilledButton(
                    onPressed: _next,
                    child: Text(_isLast ? 'Get started' : 'Next'),
                  ),
                  TextButton(
                    onPressed: () => context.push('/signup'),
                    child: const Text('Skip'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({
    required this.picture,
    required this.title,
    required this.body,
  });

  final Widget picture;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Card(
            child: Center(
              child: ExcludeSemantics(
                child: FittedBox(fit: BoxFit.scaleDown, child: picture),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.l),
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.s),
        Text(body, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.l),
      ],
    );
  }
}

// The pictures are real parts of the app with example numbers.

class _RingsPicture extends StatelessWidget {
  const _RingsPicture();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ProgressRings(
      size: 200,
      strokeWidth: 20,
      rings: [
        (value: 0.8, color: colors.primary),
        (value: 0.6, color: colors.tertiary),
      ],
    );
  }
}

class _TimerPicture extends StatelessWidget {
  const _TimerPicture();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Text('08:24', style: text.displayLarge),
        const SizedBox(height: AppSpacing.s),
        Text('Squats · set 2 of 3', style: text.titleMedium),
      ],
    );
  }
}

class _BarsPicture extends StatelessWidget {
  const _BarsPicture();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      height: 180,
      child: WeekBars(
        points: [
          for (final (i, minutes) in const [20, 35, 0, 40, 30, 0, 0].indexed)
            (date: DateTime(2026, 1, 5 + i), minutes: minutes),
        ],
        highlighted: DateTime(2026, 1, 9),
      ),
    );
  }
}
