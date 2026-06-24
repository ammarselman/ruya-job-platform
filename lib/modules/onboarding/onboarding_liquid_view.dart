import 'package:cvapp/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:liquid_swipe/liquid_swipe.dart';

class OnboardingLiquidView extends StatefulWidget {
  const OnboardingLiquidView({super.key});

  @override
  State<OnboardingLiquidView> createState() => _OnboardingLiquidViewState();
}

class _OnboardingLiquidViewState extends State<OnboardingLiquidView> {
  final LiquidController _liquidController = LiquidController();

  int page = 0; // الفهرس الحالي

  // لو بدك RTL (عربي) اجعل isRtl = true
  final bool isRtl = true;

  // بيانات كل صفحة
  final List<_OnbPageData> pages = const [
    _OnbPageData(
      bgColor: Color.fromARGB(255, 104, 125, 194), // أزرق داكن قريب من الصورة
      title: 'لقد عملنا بجد',
      subtitle: 'عملنا بجد لنجد الحلول',
      lottieAsset: 'assets/animation/workhard.json',
    ),
    _OnbPageData(
      bgColor: Color(0xFF6A1B9A), // بنفسجي
      title: 'لقد بحثنا',
      subtitle: 'لقد بحثنا من اجل ايجاد حلول ',
      lottieAsset: 'assets/animation/anim2.json',
    ),
    _OnbPageData(
      bgColor: Color(0xFF673AB7), // أرجواني
      title: 'لقد حللنا',
      subtitle: 'صممنا واستحدثنا الحلول',
      lottieAsset: 'assets/animation/anim3.json',
    ),
  ];

  void _onPageChangeCallback(int activePageIndex) {
    setState(() => page = activePageIndex);
  }

  void _nextOrFinish() {
    if (page < pages.length - 1) {
      _liquidController.animateToPage(
        page: page + 1,
        duration: 550,
      );
    } else {
      // النهاية → انتقل لواجهة الدخول
      Get.offAllNamed('/login-glass');
    }
  }

  void _prev() {
    if (page > 0) {
      _liquidController.animateToPage(page: page - 1, duration: 450);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textDir = isRtl ? TextDirection.rtl : TextDirection.ltr;

    return Directionality(
      textDirection: textDir,
      child: Scaffold(
        body: Stack(
          children: [
            LiquidSwipe(
              liquidController: _liquidController,
              enableLoop: false,
              fullTransitionValue: 600, // مدى حركة السائل
              slideIconWidget: Icon(
                isRtl ? Icons.arrow_back_ios_new : Icons.arrow_forward_ios,
                color: Colors.white.withOpacity(.9),
              ),
              positionSlideIcon: .85,
              waveType: WaveType.liquidReveal,
              ignoreUserGestureWhileAnimating: true,
              onPageChangeCallback: _onPageChangeCallback,
              // عكس الاتجاه إذا RTL
              enableSideReveal: true,
              pages: List.generate(
                pages.length,
                (i) => _OnboardingPage(
                  data: pages[i],
                  showTopIndex: true,
                  indexText: '${i + 1}/${pages.length}',
                ),
              ),
            ),

            // مؤشرات + أزرار تحكم سفلية
            Positioned(
              left: 0,
              right: 0,
              bottom: 22,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    children: [
                      // رجوع
                      _RoundBtn(
                        icon: isRtl
                            ? Icons.keyboard_arrow_right
                            : Icons.keyboard_arrow_left,
                        onTap: _prev,
                        disabled: page == 0,
                      ),
                      const Spacer(),
                      // مؤشر صفحات نقطي بسيط
                      Row(
                        children: List.generate(
                          pages.length,
                          (i) => AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            height: 6,
                            width: page == i ? 20 : 8,
                            decoration: BoxDecoration(
                              color: Colors.white
                                  .withOpacity(page == i ? 0.95 : 0.45),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      // التالي / ابدأ الآن
                      _RoundBtn(
                        icon: page == pages.length - 1
                            ? Icons.check
                            : (isRtl
                                ? Icons.keyboard_arrow_left
                                : Icons.keyboard_arrow_right),
                        onTap: _nextOrFinish,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // زر تخطي أعلى اليمين
            Positioned(
              top: 14,
              right: isRtl ? null : 8,
              left: isRtl ? 8 : null,
              child: SafeArea(
                bottom: false,
                child: TextButton(
                  onPressed: () => Get.offAllNamed('/login-glass'),
                  child: const Text(
                    'تخطي',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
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

class _OnboardingPage extends StatelessWidget {
  final _OnbPageData data;
  final bool showTopIndex;
  final String indexText;

  const _OnboardingPage({
    required this.data,
    required this.showTopIndex,
    required this.indexText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: data.bgColor,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            children: [
              // رقم الصفحة أعلى
              Row(
                children: [
                  if (showTopIndex)
                    Text(
                      indexText,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),

              const Spacer(flex: 1),

              // الأنيميشن (Lottie)
              Flexible(
                flex: 8,
                child: Center(
                  child: Lottie.asset(
                    data.lottieAsset,
                    fit: BoxFit.contain,
                    frameRate: FrameRate.max,
                    repeat: true, // يمكنك جعلها false للمرّة الأولى فقط
                  ),
                ),
              ),

              const Spacer(flex: 1),

              // العنوان
              Text(
                data.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                  letterSpacing: .2,
                ),
              ),
              const SizedBox(height: 8),

              // الوصف
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  data.subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14.5,
                    height: 1.5,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // السهم الصغير في الأسفل (ديكور فقط)
              Icon(Icons.keyboard_arrow_down,
                  color: Colors.white.withOpacity(.9), size: 28),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnbPageData {
  final Color bgColor;
  final String title;
  final String subtitle;
  final String lottieAsset;
  const _OnbPageData({
    required this.bgColor,
    required this.title,
    required this.subtitle,
    required this.lottieAsset,
  });
}

// زر دائري صغير للتحكم
class _RoundBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool disabled;
  const _RoundBtn(
      {required this.icon, this.onTap, this.disabled = false, super.key});

  @override
  Widget build(BuildContext context) {
    final Color bg = Colors.white.withOpacity(disabled ? .25 : .35);
    return InkWell(
      onTap: disabled ? null : onTap,
      borderRadius: BorderRadius.circular(26),
      child: Container(
        height: 44,
        width: 44,
        decoration: BoxDecoration(
          gradient: Theme.of(context).onboardingGradient,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Icon(icon, color: Colors.white, size: 26),
      ),
    );
  }
}
