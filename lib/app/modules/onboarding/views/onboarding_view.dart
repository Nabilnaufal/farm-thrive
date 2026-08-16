import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/auth_session.dart';
import '../../../routes/app_pages.dart';
import '../../home/widgets/home_shared_widgets.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  static const _apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  final _pageController = PageController();
  var _page = 0;

  static const _items = [
    _OnboardingItem(
      icon: Icons.sensors_rounded,
      title: 'Kenali Kondisi Tanah',
      description:
          'Ukur parameter penting tanah menggunakan perangkat IoT Farm Thrive.',
      color: homeGreen,
    ),
    _OnboardingItem(
      icon: Icons.insights_rounded,
      title: 'Analisis Lebih Cerdas',
      description:
          'Hasil pengukuran membantu mengidentifikasi kondisi tanah dengan lebih mudah.',
      color: homeInfo,
    ),
    _OnboardingItem(
      icon: Icons.task_alt_rounded,
      title: 'Ambil Tindakan',
      description:
          'Dapatkan rekomendasi perbaikan berbasis hasil ukur dan pengetahuan ahli pertanian.',
      color: homeGreen,
    ),
  ];

  void _next() {
    if (_page == _items.length - 1) {
      _finishOnboarding();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _finishOnboarding() async {
    await AuthSession.completeOnboarding();
    Get.offAllNamed(_apiBaseUrl.isEmpty ? Routes.home : Routes.auth);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = _items[_page];
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF6),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
          child: Column(
            children: [
              const _Brand(),
              const Spacer(),
              SizedBox(
                height: 390,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _items.length,
                  onPageChanged: (value) => setState(() => _page = value),
                  itemBuilder: (_, index) =>
                      _OnboardingPage(item: _items[index]),
                ),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _items.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: index == _page ? 26 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: index == _page ? item.color : homeLine,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              HomePrimaryButton(
                icon: _page == _items.length - 1
                    ? Icons.arrow_forward_rounded
                    : Icons.navigate_next_rounded,
                label: _page == _items.length - 1 ? 'Mulai' : 'Lanjut',
                onTap: _next,
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: _finishOnboarding,
                child: const Text('Lewati'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        HomeRoundIcon(
          icon: Icons.eco_rounded,
          color: Colors.white,
          background: homeGreen,
          size: 42,
        ),
        SizedBox(width: 10),
        Text(
          'Farm Thrive',
          style: TextStyle(
            color: homeDeepGreen,
            fontSize: 21,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.item});

  final _OnboardingItem item;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 430;
        final illustrationSize = compact ? 150.0 : 190.0;
        final iconContainerSize = compact ? 106.0 : 132.0;

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: illustrationSize,
              height: illustrationSize,
              decoration: BoxDecoration(
                color: item.color.withValues(alpha: .12),
                shape: BoxShape.circle,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: iconContainerSize,
                    height: iconContainerSize,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(compact ? 34 : 42),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x16000000),
                          blurRadius: 24,
                          offset: Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Icon(
                      item.icon,
                      color: item.color,
                      size: compact ? 52 : 66,
                    ),
                  ),
                  Positioned(
                    right: compact ? 12 : 15,
                    top: compact ? 19 : 25,
                    child: Icon(
                      Icons.circle,
                      color: item.color.withValues(alpha: .35),
                      size: compact ? 14 : 18,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: compact ? 24 : 42),
            Text(
              item.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: homeInk,
                fontSize: compact ? 24 : 27,
                fontWeight: FontWeight.w900,
              ),
            ),
            SizedBox(height: compact ? 10 : 14),
            Text(
              item.description,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: homeMuted,
                fontSize: compact ? 15 : 16,
                height: 1.45,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _OnboardingItem {
  const _OnboardingItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color color;
}
