import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/onboarding/onboarding_background.dart';
import '../widgets/onboarding/onboarding_bottom_bar.dart';
import '../widgets/onboarding/onboarding_page.dart';
import '../widgets/onboarding/onboarding_slide1.dart';
import '../widgets/onboarding/onboarding_slide2.dart';
import '../widgets/onboarding/onboarding_slide3.dart';
import 'main_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  late AnimationController _illustrationController;
  late AnimationController _contentController;
  late Animation<double> _illustrationScale;
  late Animation<double> _contentFade;
  late Animation<Offset> _contentSlide;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    _illustrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _illustrationScale = CurvedAnimation(
      parent: _illustrationController,
      curve: Curves.easeOutBack,
    ).drive(Tween(begin: 0.7, end: 1.0));

    _contentFade = CurvedAnimation(
      parent: _contentController,
      curve: Curves.easeOut,
    ).drive(Tween(begin: 0.0, end: 1.0));

    _contentSlide = CurvedAnimation(
      parent: _contentController,
      curve: Curves.easeOutCubic,
    ).drive(Tween(begin: const Offset(0, 0.18), end: Offset.zero));

    _playEntrance();
  }

  void _playEntrance() {
    _illustrationController.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _contentController.forward(from: 0);
    });
  }

  void _onPageChanged(int page) {
    setState(() => _currentPage = page);
    _illustrationController.forward(from: 0);
    _contentController.forward(from: 0);
  }

  void _next() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _goHome();
    }
  }

  void _goHome() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const MainScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _illustrationController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D47A1),
      body: Stack(
        children: [
          const OnboardingBackground(),
          PageView(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            children: [
              OnboardingPage(
                illustration: OnboardingSlide1(anim: _illustrationScale),
                illustrationScale: _illustrationScale,
                contentFade: _contentFade,
                contentSlide: _contentSlide,
                badge: 'Tập trung · Rõ ràng',
                title: 'Mọi việc trong\nmột nơi',
                subtitle:
                    'Không còn lo quên deadline hay bỏ sót việc quan trọng. Tất cả được tổ chức gọn gàng, đúng lúc.',
              ),
              OnboardingPage(
                illustration: OnboardingSlide2(anim: _illustrationScale),
                illustrationScale: _illustrationScale,
                contentFade: _contentFade,
                contentSlide: _contentSlide,
                badge: 'Thông minh · Nhanh chóng',
                title: 'Nói là xong,\nAI lo phần còn lại',
                subtitle:
                    'Chỉ cần nói "họp sáng mai 9 giờ" — AI tự phân tích, tạo task và xếp vào đúng danh sách cho bạn.',
              ),
              OnboardingPage(
                illustration: OnboardingSlide3(anim: _illustrationScale),
                illustrationScale: _illustrationScale,
                contentFade: _contentFade,
                contentSlide: _contentSlide,
                badge: 'Sẵn sàng · Bắt đầu',
                title: 'Ngày năng suất\nbắt đầu từ đây',
                subtitle:
                    'Thiết lập chỉ mất 30 giây. Thêm việc đầu tiên và cảm nhận sự khác biệt ngay hôm nay.',
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: OnboardingBottomBar(
              currentPage: _currentPage,
              totalPages: 3,
              onNext: _next,
              onSkip: _goHome,
            ),
          ),
        ],
      ),
    );
  }
}
