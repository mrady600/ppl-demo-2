import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import 'logging_controller.dart';

class LoggingScreen extends StatelessWidget {
  const LoggingScreen({super.key});

  static Color accentFor(String type) {
    switch (type) {
      case 'Pull': return AppColors.pullColor;
      case 'Legs': return AppColors.legsColor;
      default:     return AppColors.pushColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl   = Get.put(LoggingController());
    final accent = accentFor(ctrl.workoutType);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header with timer ────────────────────
            _Header(ctrl: ctrl, accent: accent),

            // ── Scrollable exercise cards ─────────────
            Expanded(
              child: Obx(() => ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
                    itemCount: ctrl.exercises.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _ExerciseCard(
                      ex:     ctrl.exercises[i],
                      accent: accent,
                      ctrl:   ctrl,
                    ),
                  )),
            ),
          ],
        ),
      ),

      // ── Finish button ────────────────────────────
      bottomNavigationBar: _FinishBar(ctrl: ctrl, accent: accent),
    );
  }
}

// ════════════════════════════════════════════════════════
// Header
// ════════════════════════════════════════════════════════
class _Header extends StatelessWidget {
  final LoggingController ctrl;
  final Color accent;
  const _Header({required this.ctrl, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.06))),
      ),
      child: Row(
        children: [
          // Back
          GestureDetector(
            onTap: () => _confirmExit(ctrl),
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: AppColors.textPrimary, size: 16),
            ),
          ),
          const SizedBox(width: 12),

          // Title
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('LOGGING',
                    style: TextStyle(fontSize: 10, letterSpacing: 2,
                        color: AppColors.textSecondary)),
                Text(
                  '${ctrl.workoutType.toUpperCase()} DAY',
                  style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w900,
                    color: accent, letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),

          // Live timer
          Obx(() => Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.legsColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.legsColor.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                        width: 6, height: 6,
                        decoration: const BoxDecoration(
                            color: AppColors.legsColor, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text(
                      ctrl.timerFormatted,
                      style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700,
                        color: AppColors.legsColor, letterSpacing: 1,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  void _confirmExit(LoggingController ctrl) {
    Get.dialog(
      Dialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Quit Workout?',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              const Text('Your progress will be lost.',
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Get.back(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white.withOpacity(0.08)),
                        ),
                        child: const Text('Keep Going',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.textPrimary,
                                fontSize: 13, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Get.back();
                        Get.back();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.pushColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: AppColors.pushColor.withOpacity(0.3)),
                        ),
                        child: const Text('Quit',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.pushColor,
                                fontSize: 13, fontWeight: FontWeight.w700)),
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

// ════════════════════════════════════════════════════════
// Exercise Card
// ════════════════════════════════════════════════════════
class _ExerciseCard extends StatelessWidget {
  final ExerciseLog ex;
  final Color accent;
  final LoggingController ctrl;

  const _ExerciseCard({
    required this.ex,
    required this.accent,
    required this.ctrl,
  });

  bool get _darkText => accent.computeLuminance() > 0.3;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Card header ─────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                Container(
                  width: 8, height: 8,
                  decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(ex.name,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                ),
              ],
            ),
          ),

          // ── Column headers ───────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
            child: Row(
              children: const [
                SizedBox(width: 28,
                    child: Text('SET', style: _colStyle)),
                SizedBox(width: 12),
                Expanded(child: Text('KG', style: _colStyle, textAlign: TextAlign.center)),
                SizedBox(width: 8),
                Expanded(child: Text('REPS', style: _colStyle, textAlign: TextAlign.center)),
                SizedBox(width: 32),
              ],
            ),
          ),

          // ── Sets ─────────────────────────────────────
          Obx(() => Column(
                children: ex.sets.asMap().entries.map((entry) {
                  final i = entry.key;
                  final set = entry.value;
                  return _SetRow(
                    index: i + 1,
                    set: set,
                    accent: accent,
                    onDelete: () => ctrl.removeSet(ex, set.id),
                  );
                }).toList(),
              )),

          // ── Add set button ───────────────────────────
          GestureDetector(
            onTap: () => ctrl.addSet(ex),
            child: Container(
              margin: const EdgeInsets.fromLTRB(14, 4, 14, 12),
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                border: Border.all(
                    color: accent.withOpacity(0.25), style: BorderStyle.solid),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_rounded, size: 14, color: accent),
                  const SizedBox(width: 4),
                  Text('Add Set',
                      style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600,
                          color: accent)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static const TextStyle _colStyle = TextStyle(
    fontSize: 9, letterSpacing: 2, color: AppColors.textSecondary,
    fontWeight: FontWeight.w600,
  );
}

// ════════════════════════════════════════════════════════
// Set Row
// ════════════════════════════════════════════════════════
class _SetRow extends StatelessWidget {
  final int index;
  final SetData set;
  final Color accent;
  final VoidCallback onDelete;

  const _SetRow({
    required this.index,
    required this.set,
    required this.accent,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final filled = set.weight.value.isNotEmpty && set.reps.value.isNotEmpty;
      return Container(
        margin: const EdgeInsets.fromLTRB(14, 0, 14, 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: filled ? accent.withOpacity(0.06) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: filled
                ? accent.withOpacity(0.2)
                : Colors.white.withOpacity(0.05),
          ),
        ),
        child: Row(
          children: [
            // Set number
            SizedBox(
              width: 28,
              child: Text(
                '$index',
                style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w700,
                  color: filled ? accent : AppColors.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(width: 8),

            // Weight input
            Expanded(
              child: _NumberInput(
                hint: '—',
                value: set.weight.value,
                accent: accent,
                onChanged: (v) => set.weight.value = v,
              ),
            ),
            const SizedBox(width: 8),

            // Reps input
            Expanded(
              child: _NumberInput(
                hint: '—',
                value: set.reps.value,
                accent: accent,
                onChanged: (v) => set.reps.value = v,
              ),
            ),

            // Delete
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onDelete,
              child: const SizedBox(
                width: 24,
                child: Icon(Icons.close_rounded,
                    size: 16, color: Color(0xFF444444)),
              ),
            ),
          ],
        ),
      );
    });
  }
}

// ════════════════════════════════════════════════════════
// Number Input
// ════════════════════════════════════════════════════════
class _NumberInput extends StatefulWidget {
  final String hint;
  final String value;
  final Color accent;
  final ValueChanged<String> onChanged;

  const _NumberInput({
    required this.hint,
    required this.value,
    required this.accent,
    required this.onChanged,
  });

  @override
  State<_NumberInput> createState() => _NumberInputState();
}

class _NumberInputState extends State<_NumberInput> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.value);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 14, fontWeight: FontWeight.w700,
        color: widget.value.isNotEmpty ? AppColors.textPrimary : AppColors.textSecondary,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: const TextStyle(color: Color(0xFF444444), fontSize: 14),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        filled: true,
        fillColor: Colors.white.withOpacity(0.04),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: widget.accent.withOpacity(0.6), width: 1.5),
        ),
      ),
      onChanged: widget.onChanged,
    );
  }
}

// ════════════════════════════════════════════════════════
// Finish Bar
// ════════════════════════════════════════════════════════
class _FinishBar extends StatelessWidget {
  final LoggingController ctrl;
  final Color accent;
  const _FinishBar({required this.ctrl, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.06))),
      ),
      child: Obx(() => GestureDetector(
            onTap: ctrl.isSaving.value ? null : ctrl.finishWorkout,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 15),
              decoration: BoxDecoration(
                color: AppColors.pushColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.pushColor.withOpacity(0.3),
                    blurRadius: 16, offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ctrl.isSaving.value
                  ? const Center(
                      child: SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      ),
                    )
                  : const Text(
                      'FINISH WORKOUT  ✓',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800,
                        color: Colors.white, letterSpacing: 1.5,
                      ),
                    ),
            ),
          )),
    );
  }
}