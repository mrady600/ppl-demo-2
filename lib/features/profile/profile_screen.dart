import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // مش بنستخدم AuthController هنا خالص — بنتعامل مع Firebase مباشرة
  Future<void> _signOut() async {
    await GoogleSignIn().signOut();
    await FirebaseAuth.instance.signOut();
    Get.offAllNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    final user  = FirebaseAuth.instance.currentUser;
    final name  = user?.displayName ?? user?.email?.split('@').first ?? 'Champ';
    final email = user?.email ?? '';
    final photo = user?.photoURL ?? '';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──────────────────────────────
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.08)),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: AppColors.textPrimary, size: 16),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('YOUR',
                          style: TextStyle(fontSize: 10, letterSpacing: 3,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600)),
                      Text('PROFILE',
                          style: TextStyle(fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                              letterSpacing: 2)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // ── Avatar + name ─────────────────────
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 90, height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: AppColors.pushColor.withOpacity(0.4),
                            width: 2),
                      ),
                      child: ClipOval(
                        child: photo.isNotEmpty
                            ? Image.network(
                                photo,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    _InitialAvatar(name: name),
                              )
                            : _InitialAvatar(name: name),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(name,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary)),
                    if (email.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(email,
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary)),
                    ],
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.pushColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: AppColors.pushColor.withOpacity(0.3)),
                      ),
                      child: const Text('PPL ATHLETE 💪',
                          style: TextStyle(
                              fontSize: 10, fontWeight: FontWeight.w700,
                              color: AppColors.pushColor,
                              letterSpacing: 1)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // ── Account info ─────────────────────
              const _SectionLabel('ACCOUNT'),
              const SizedBox(height: 8),
              _InfoTile(
                  icon: Icons.person_outline_rounded,
                  label: 'Name',
                  value: name),
              const SizedBox(height: 6),
              _InfoTile(
                  icon: Icons.mail_outline_rounded,
                  label: 'Email',
                  value: email.isEmpty ? 'Not set' : email),
              const SizedBox(height: 6),
              _InfoTile(
                  icon: Icons.shield_outlined,
                  label: 'Auth Provider',
                  value: user?.providerData.isNotEmpty == true
                      ? _providerName(user!.providerData.first.providerId)
                      : 'Unknown'),
              const SizedBox(height: 20),

              // ── App info ─────────────────────────
              const _SectionLabel('APP'),
              const SizedBox(height: 8),
              const _InfoTile(
                  icon: Icons.info_outline_rounded,
                  label: 'Version',
                  value: '1.0.0'),
              const SizedBox(height: 6),
              const _InfoTile(
                  icon: Icons.fitness_center_rounded,
                  label: 'Program',
                  value: 'Push · Pull · Legs',
                  valueColor: AppColors.pushColor),
              const SizedBox(height: 28),

              // ── Logout ───────────────────────────
              GestureDetector(
                onTap: () => _confirmLogout(),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  decoration: BoxDecoration(
                    color: AppColors.pushColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.pushColor.withOpacity(0.3)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.logout_rounded,
                          color: AppColors.pushColor, size: 18),
                      SizedBox(width: 8),
                      Text('LOG OUT',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w800,
                              color: AppColors.pushColor,
                              letterSpacing: 1.5)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _providerName(String id) {
    switch (id) {
      case 'google.com': return 'Google';
      case 'password':   return 'Email / Password';
      default:           return id;
    }
  }

  void _confirmLogout() {
    Get.dialog(
      Dialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Log Out?',
                  style: TextStyle(fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              const Text(
                  'Your data is saved. You can sign back in anytime.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12,
                      color: AppColors.textSecondary, height: 1.4)),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Get.back(),
                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.08)),
                        ),
                        child: const Text('Cancel',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Get.back();
                        _signOut();
                      },
                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.pushColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text('Log Out',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Widgets ───────────────────────────────────────────
class _InitialAvatar extends StatelessWidget {
  final String name;
  const _InitialAvatar({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.pushColor.withOpacity(0.15),
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : 'G',
          style: const TextStyle(fontSize: 36,
              fontWeight: FontWeight.w900, color: AppColors.pushColor),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(fontSize: 10, letterSpacing: 3,
            color: Color(0xFF555555), fontWeight: FontWeight.w600));
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String   label;
  final String   value;
  final Color    valueColor;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor = AppColors.textPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 18),
          const SizedBox(width: 12),
          Expanded(
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary))),
          Text(value,
              style: TextStyle(fontSize: 13,
                  fontWeight: FontWeight.w600, color: valueColor)),
        ],
      ),
    );
  }
}