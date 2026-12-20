import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/constants.dart';
import '../../../core/router.dart';
import '../../../core/theme.dart';
import '../../../data/providers/database_providers.dart';
import '../../../shared/widgets/mascot_illustration.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _slides = [
    _OnboardingSlide(
      eyebrow: 'Step 1',
      title: 'Snap Your Closet',
      description:
          'Photograph your tops and bottoms, tag colors and styles, and keep your whole wardrobe in your pocket.',
      icon: Icons.camera_alt_rounded,
    ),
    _OnboardingSlide(
      eyebrow: 'Step 2',
      title: 'Mix & Match',
      description:
          'Swipe tops and bottoms independently, lock your favorite piece, or shuffle for a fresh outfit.',
      icon: Icons.auto_awesome_rounded,
    ),
    _OnboardingSlide(
      eyebrow: 'Step 3',
      title: 'Save & Plan',
      description:
          'Bookmark outfits you love and plan your week so getting dressed feels effortless.',
      icon: Icons.calendar_month_rounded,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(onboardingCompletedProvider.notifier).completeOnboarding();
    if (!mounted) return;
    context.go(ClosetteRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    final isLast = _page == _slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(ClosetteSpacing.xl),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _finish,
                  child: const Text('Skip'),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            const MascotIllustration(size: 160),
                            Positioned(
                              bottom: 8,
                              right: 8,
                              child: Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: colors.powderBlue,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: colors.softBrown,
                                    width: 1.4,
                                  ),
                                ),
                                child: Icon(
                                  slide.icon,
                                  color: colors.deepBlue,
                                ),
                              ),
                            ),
                          ],
                        ).animate().fadeIn(duration: 300.ms),
                        const SizedBox(height: ClosetteSpacing.xl),
                        Text(
                          slide.eyebrow,
                          style: ClosetteTheme.handwrittenStyle(
                            context,
                            fontSize: 22,
                            color: colors.cherryRed,
                          ),
                        ),
                        const SizedBox(height: ClosetteSpacing.xs),
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: context.textTheme.displayMedium,
                        ),
                        const SizedBox(height: ClosetteSpacing.md),
                        Text(
                          slide.description,
                          textAlign: TextAlign.center,
                          style: context.textTheme.bodyLarge?.copyWith(
                            color: colors.softBrownMuted,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (i) {
                  final active = i == _page;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? colors.cherryRed : colors.powderBlue,
                      borderRadius: BorderRadius.circular(ClosetteRadii.pill),
                    ),
                  );
                }),
              ),
              const SizedBox(height: ClosetteSpacing.xl),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (isLast) {
                      _finish();
                    } else {
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                      );
                    }
                  },
                  child: Text(isLast ? 'Open My Closet' : 'Next'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.icon,
  });

  final String eyebrow;
  final String title;
  final String description;
  final IconData icon;
}
