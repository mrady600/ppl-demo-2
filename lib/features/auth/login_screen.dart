import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import 'auth_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  // ── Get.find — controller موجود في main.dart ─────────
  final ctrl = AuthController.to;

  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();

  late final TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    ctrl.clearError();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(child: _BarbellBg()),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  const _Logo(),
                  const SizedBox(height: 40),
                  _TabBar(ctrl: _tabCtrl),
                  const SizedBox(height: 28),

                  // Email
                  _InputField(
                    controller: _emailCtrl,
                    hint: 'Email address',
                    icon: Icons.mail_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),

                  // Password
                  Obx(() => _InputField(
                        controller: _passwordCtrl,
                        hint: 'Password',
                        icon: Icons.lock_outline_rounded,
                        obscure: ctrl.obscurePassword.value,
                        suffixIcon: IconButton(
                          icon: Icon(
                            ctrl.obscurePassword.value
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: AppColors.textSecondary, size: 20,
                          ),
                          onPressed: ctrl.togglePassword,
                        ),
                      )),
                  const SizedBox(height: 20),

                  // Error
                  Obx(() => ctrl.errorMessage.value.isNotEmpty
                      ? _ErrorBanner(msg: ctrl.errorMessage.value)
                      : const SizedBox.shrink()),

                  // Main button
                  Obx(() => _MainButton(
                        tabIndex: _tabCtrl.index,
                        isLoading: ctrl.isLoading.value,
                        onTap: () {
                          if (_tabCtrl.index == 0) {
                            ctrl.signInWithEmail(
                                _emailCtrl.text, _passwordCtrl.text);
                          } else {
                            ctrl.registerWithEmail(
                                _emailCtrl.text, _passwordCtrl.text);
                          }
                        },
                      )),
                  const SizedBox(height: 20),
                  const _OrDivider(),
                  const SizedBox(height: 20),

                  // Google
                  Obx(() => _GoogleButton(
                        isLoading: ctrl.isLoading.value,
                        onTap: ctrl.signInWithGoogle,
                      )),

                  const SizedBox(height: 40),
                  const Center(
                    child: Text('Free · Synced · Private',
                        style: TextStyle(fontSize: 11,
                            color: Color(0xFF444444), letterSpacing: 1)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// Logo
// ════════════════════════════════════════════════════════
class _Logo extends StatelessWidget {
  const _Logo();
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          _dot(AppColors.pushColor),
          const SizedBox(width: 6),
          _dot(AppColors.pullColor),
          const SizedBox(width: 6),
          _dot(AppColors.legsColor),
        ]),
        const SizedBox(height: 10),
        RichText(
          text: const TextSpan(
            style: TextStyle(fontSize: 52, fontWeight: FontWeight.w900,
                letterSpacing: 4, height: 1),
            children: [
              TextSpan(text: 'MY ', style: TextStyle(color: Colors.white)),
              TextSpan(text: 'PPL',
                  style: TextStyle(color: AppColors.pushColor)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        const Text('Track your Push · Pull · Legs workouts',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
      ],
    );
  }
  Widget _dot(Color c) => Container(
      width: 8, height: 8,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle));
}

// ════════════════════════════════════════════════════════
// Tab Bar
// ════════════════════════════════════════════════════════
class _TabBar extends StatefulWidget {
  final TabController ctrl;
  const _TabBar({required this.ctrl});
  @override
  State<_TabBar> createState() => _TabBarState();
}

class _TabBarState extends State<_TabBar> {
  @override
  void initState() {
    super.initState();
    widget.ctrl.addListener(() => setState(() {}));
  }
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(children: [_tab('Sign In', 0), _tab('Register', 1)]),
    );
  }
  Widget _tab(String label, int index) {
    final active = widget.ctrl.index == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => widget.ctrl.animateTo(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? AppColors.pushColor : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(label, textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                  color: active ? Colors.white : AppColors.textSecondary)),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// Input Field
// ════════════════════════════════════════════════════════
class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;
  const _InputField({required this.controller, required this.hint,
      required this.icon, this.obscure = false,
      this.keyboardType, this.suffixIcon});
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 20),
        suffixIcon: suffixIcon,
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 14),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// Error Banner
// ════════════════════════════════════════════════════════
class _ErrorBanner extends StatelessWidget {
  final String msg;
  const _ErrorBanner({required this.msg});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.pushColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.pushColor.withOpacity(0.3)),
      ),
      child: Row(children: [
        const Icon(Icons.error_outline_rounded,
            color: AppColors.pushColor, size: 16),
        const SizedBox(width: 8),
        Expanded(child: Text(msg,
            style: const TextStyle(fontSize: 12, color: AppColors.pushColor))),
      ]),
    );
  }
}

// ════════════════════════════════════════════════════════
// Main Button
// ════════════════════════════════════════════════════════
class _MainButton extends StatelessWidget {
  final int tabIndex;
  final bool isLoading;
  final VoidCallback onTap;
  const _MainButton({required this.tabIndex, required this.isLoading,
      required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: AppColors.pushColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: AppColors.pushColor.withOpacity(0.3),
              blurRadius: 16, offset: const Offset(0, 4))],
        ),
        child: isLoading
            ? const Center(child: SizedBox(width: 20, height: 20,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2)))
            : Text(tabIndex == 0 ? 'SIGN IN' : 'CREATE ACCOUNT',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15,
                    fontWeight: FontWeight.w800, color: Colors.white,
                    letterSpacing: 1.5)),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// OR Divider
// ════════════════════════════════════════════════════════
class _OrDivider extends StatelessWidget {
  const _OrDivider();
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(child: Divider(color: Colors.white.withOpacity(0.08))),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 12),
        child: Text('OR', style: TextStyle(fontSize: 11,
            color: Color(0xFF444444), letterSpacing: 2,
            fontWeight: FontWeight.w600)),
      ),
      Expanded(child: Divider(color: Colors.white.withOpacity(0.08))),
    ]);
  }
}

// ════════════════════════════════════════════════════════
// Google Button
// ════════════════════════════════════════════════════════
class _GoogleButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onTap;
  const _GoogleButton({required this.isLoading, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.network(
              'https://www.google.com/favicon.ico',
              width: 20, height: 20,
              errorBuilder: (_, __, ___) => const Icon(
                  Icons.g_mobiledata, size: 24, color: Colors.blue),
            ),
            const SizedBox(width: 10),
            const Text('Continue with Google',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A1A))),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// Barbell Background
// ════════════════════════════════════════════════════════
class _BarbellBg extends StatelessWidget {
  const _BarbellBg();
  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.03,
      child: CustomPaint(
        painter: _BarbellPainter(),
        size: MediaQuery.of(context).size,
      ),
    );
  }
}

class _BarbellPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white..style = PaintingStyle.fill;
    final cx = size.width / 2;
    final cy = size.height * 0.38;
    canvas.drawRRect(RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy),
            width: size.width * 0.75, height: 18),
        const Radius.circular(9)), paint);
    for (final side in [-1.0, 1.0]) {
      canvas.drawRRect(RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx + side * size.width * 0.3, cy),
              width: 32, height: 80), const Radius.circular(7)), paint);
      canvas.drawRRect(RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx + side * size.width * 0.23, cy),
              width: 24, height: 64), const Radius.circular(5)), paint);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}