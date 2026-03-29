import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double>   _scale;
  late final Animation<double>   _fade;
  late final Map<String, dynamic> _args;

  @override
  void initState() {
    super.initState();
    _args = (Get.arguments as Map<String, dynamic>?) ?? {};

    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut)
        .drive(Tween(begin: 0.3, end: 1.0));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn)
        .drive(Tween(begin: 0.0, end: 1.0));

    Future.delayed(const Duration(milliseconds: 100), _ctrl.forward);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String get _type      => _args['type'] as String? ?? 'Push';
  int    get _totalSets => _args['totalSets'] as int? ?? 0;
  int    get _volume    => _args['totalVolume'] as int? ?? 0;
  int    get _duration  => _args['duration'] as int? ?? 0;
  List   get _exercises => _args['exercises'] as List? ?? [];

  String get _durationFormatted {
    final m = _duration ~/ 60;
    final s = _duration % 60;
    return m > 0 ? '${m}m ${s}s' : '${s}s';
  }

  Color get _accent {
    switch (_type) {
      case 'Pull': return AppColors.pullColor;
      case 'Legs': return AppColors.legsColor;
      default:     return AppColors.pushColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
          child: FadeTransition(
            opacity: _fade,
            child: Column(
              children: [
                // ── Check circle ───────────────────────
                ScaleTransition(
                  scale: _scale,
                  child: Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.legsColor.withOpacity(0.1),
                      border: Border.all(
                          color: AppColors.legsColor.withOpacity(0.4),
                          width: 2),
                    ),
                    child: const Icon(Icons.check_rounded,
                        color: AppColors.legsColor, size: 36),
                  ),
                ),
                const SizedBox(height: 20),

                // ── Title ──────────────────────────────
                Text(
                  '${_type.toUpperCase()} DAY',
                  style: TextStyle(
                    fontSize: 32, fontWeight: FontWeight.w900,
                    color: _accent, letterSpacing: 3,
                  ),
                ),
                const Text('COMPLETED! 🔥',
                    style: TextStyle(fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                        letterSpacing: 2)),
                const SizedBox(height: 6),
                Text(_durationFormatted,
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.textSecondary)),
                const SizedBox(height: 28),

                // ── Stats ──────────────────────────────
                Row(children: [
                  _StatCard(value: '$_totalSets',
                      label: 'SETS',    color: _accent),
                  const SizedBox(width: 10),
                  _StatCard(
                    value: _volume >= 1000
                        ? '${(_volume / 1000).toStringAsFixed(1)}k'
                        : '$_volume',
                    label: 'VOLUME KG', color: AppColors.pullColor,
                  ),
                  const SizedBox(width: 10),
                  _StatCard(value: '${_duration ~/ 60}m',
                      label: 'DURATION', color: AppColors.legsColor),
                ]),
                const SizedBox(height: 20),

                // ── Exercises ──────────────────────────
                if (_exercises.isNotEmpty) ...[
                  _ExerciseSummaryCard(
                      exercises: _exercises, accent: _accent),
                  const SizedBox(height: 20),
                ],

                // ── Offline notice ─────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.pullColor.withOpacity(0.07),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: AppColors.pullColor.withOpacity(0.2)),
                  ),
                  child: const Row(children: [
                    Icon(Icons.cloud_sync_rounded,
                        color: AppColors.pullColor, size: 16),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                          'Workout saved. Syncing to cloud...',
                          style: TextStyle(
                              fontSize: 11,
                              color: AppColors.pullColor,
                              height: 1.4)),
                    ),
                  ]),
                ),
                const SizedBox(height: 28),

                // ── Actions ────────────────────────────
                _ActionButton(
                  label: 'BACK TO HOME',
                  color: AppColors.pushColor,
                  onTap: () => Get.offAllNamed('/home'),
                ),
                const SizedBox(height: 10),
                _ActionButton(
                  label: 'View History',
                  color: Colors.transparent,
                  textColor: AppColors.textSecondary,
                  border: true,
                  // ✅ الحل: نروح للـ home أولاً وبعدين للـ history
                  onTap: () {
                    Get.offAllNamed('/home');
                    Future.delayed(
                      const Duration(milliseconds: 300),
                      () => Get.toNamed('/history'),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// Widgets
// ════════════════════════════════════════════════════════
class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color  color;
  const _StatCard(
      {required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Column(children: [
          Text(value, style: TextStyle(fontSize: 24,
              fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 9,
              letterSpacing: 1.5, color: AppColors.textSecondary,
              fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }
}

class _ExerciseSummaryCard extends StatelessWidget {
  final List  exercises;
  final Color accent;
  const _ExerciseSummaryCard(
      {required this.exercises, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('EXERCISES LOGGED',
              style: TextStyle(fontSize: 9, letterSpacing: 2.5,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          ...exercises.map((e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(children: [
                  Container(width: 6, height: 6,
                      decoration: BoxDecoration(
                          color: accent, shape: BoxShape.circle)),
                  const SizedBox(width: 10),
                  Text(e.toString(),
                      style: const TextStyle(fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary)),
                ]),
              )),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color  color;
  final Color  textColor;
  final bool   border;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label, required this.color, required this.onTap,
    this.textColor = Colors.white, this.border = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          border: border
              ? Border.all(color: Colors.white.withOpacity(0.1))
              : null,
          boxShadow: !border && color != Colors.transparent
              ? [BoxShadow(color: color.withOpacity(0.3),
                  blurRadius: 16, offset: const Offset(0, 4))]
              : null,
        ),
        child: Text(label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800,
                color: textColor, letterSpacing: 1)),
      ),
    );
  }
}