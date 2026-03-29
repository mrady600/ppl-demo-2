import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // ── Animation controllers ──────────────────────────────
  late final AnimationController _logoCtrl;
  late final AnimationController _dotsCtrl;
  late final AnimationController _textCtrl;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _dotsOpacity;

  @override
  void initState() {
    super.initState();

    // Logo: scale + fade in
    _logoCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _logoScale = CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut)
        .drive(Tween(begin: 0.4, end: 1.0));
    _logoOpacity = CurvedAnimation(parent: _logoCtrl, curve: Curves.easeIn)
        .drive(Tween(begin: 0.0, end: 1.0));

    // Subtitle text: slide up + fade
    _textCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _textOpacity = CurvedAnimation(parent: _textCtrl, curve: Curves.easeIn)
        .drive(Tween(begin: 0.0, end: 1.0));
    _textSlide = CurvedAnimation(parent: _textCtrl, curve: Curves.easeOut)
        .drive(Tween(begin: const Offset(0, 0.4), end: Offset.zero));

    // Dots: fade in
    _dotsCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _dotsOpacity = CurvedAnimation(parent: _dotsCtrl, curve: Curves.easeIn)
        .drive(Tween(begin: 0.0, end: 1.0));

    _runSequence();
  }

  Future<void> _runSequence() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _logoCtrl.forward();

    await Future.delayed(const Duration(milliseconds: 500));
    _dotsCtrl.forward();

    await Future.delayed(const Duration(milliseconds: 300));
    _textCtrl.forward();

    // Wait then navigate
    await Future.delayed(const Duration(milliseconds: 1400));
    _navigate();
  }

  void _navigate() {
    if (!mounted) return;
    final user = FirebaseAuth.instance.currentUser;
    Navigator.of(context).pushReplacementNamed(
      user != null ? '/home' : '/login',
    );
  }

  @override
  void dispose() {
    _logoCtrl.dispose();
    _textCtrl.dispose();
    _dotsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Stack(
        children: [
          // ── Faint barbell background ───────────────────
          const Positioned.fill(child: _BarbellBg()),

          // ── Center content ─────────────────────────────
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Dots (P · P · L colors)
                FadeTransition(
                  opacity: _dotsOpacity,
                  child: const _PPLDots(),
                ),
                const SizedBox(height: 16),

                // MY PPL logo
                ScaleTransition(
                  scale: _logoScale,
                  child: FadeTransition(
                    opacity: _logoOpacity,
                    child: const _LogoText(),
                  ),
                ),
                const SizedBox(height: 12),

                // Subtitle
                SlideTransition(
                  position: _textSlide,
                  child: FadeTransition(
                    opacity: _textOpacity,
                    child: const _Subtitle(),
                  ),
                ),
              ],
            ),
          ),

          // ── Bottom version ─────────────────────────────
          const Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: _BottomTag(),
          ),
        ],
      ),
    );
  }
}

// ── Logo text ──────────────────────────────────────────
class _LogoText extends StatelessWidget {
  const _LogoText();

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: TextAlign.center,
      text: const TextSpan(
        style: TextStyle(
          fontSize: 72,
          fontWeight: FontWeight.w900,
          letterSpacing: 6,
          height: 1,
        ),
        children: [
          TextSpan(text: 'MY', style: TextStyle(color: Colors.white)),
          TextSpan(text: '\nPPL', style: TextStyle(color: Color(0xFFFF2D55))),
        ],
      ),
    );
  }
}

// ── P · P · L colored dots ─────────────────────────────
class _PPLDots extends StatelessWidget {
  const _PPLDots();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _dot(const Color(0xFFFF2D55)),
        const SizedBox(width: 8),
        _dot(const Color(0xFF00BFFF)),
        const SizedBox(width: 8),
        _dot(const Color(0xFF00FF7F)),
      ],
    );
  }

  Widget _dot(Color c) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      );
}

// ── Subtitle ───────────────────────────────────────────
class _Subtitle extends StatelessWidget {
  const _Subtitle();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'Track your workouts',
          style: TextStyle(
            fontSize: 14,
            color: Color(0xFFAAAAAA),
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text('PUSH',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFFF2D55),
                    letterSpacing: 2)),
            Text('  ·  ',
                style: TextStyle(color: Color(0xFF333333), fontSize: 11)),
            Text('PULL',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF00BFFF),
                    letterSpacing: 2)),
            Text('  ·  ',
                style: TextStyle(color: Color(0xFF333333), fontSize: 11)),
            Text('LEGS',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF00FF7F),
                    letterSpacing: 2)),
          ],
        ),
      ],
    );
  }
}

// ── Bottom tag ─────────────────────────────────────────
class _BottomTag extends StatelessWidget {
  const _BottomTag();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'BY RADY',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 10,
        letterSpacing: 4,
        color: Color(0xFF333333),
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

// ── Faint barbell SVG background ──────────────────────
class _BarbellBg extends StatelessWidget {
  const _BarbellBg();

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.03,
      child: CustomPaint(
        painter: _BarbellPainter(),
      ),
    );
  }
}

class _BarbellPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final cx = size.width / 2;
    final cy = size.height / 2;

    // Bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: size.width * 0.8, height: 20),
        const Radius.circular(10),
      ),
      paint,
    );

    // Left weight plates
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(cx - size.width * 0.32, cy),
            width: 36,
            height: 90),
        const Radius.circular(8),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(cx - size.width * 0.25, cy),
            width: 28,
            height: 70),
        const Radius.circular(6),
      ),
      paint,
    );

    // Right weight plates
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(cx + size.width * 0.32, cy),
            width: 36,
            height: 90),
        const Radius.circular(8),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(cx + size.width * 0.25, cy),
            width: 28,
            height: 70),
        const Radius.circular(6),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}