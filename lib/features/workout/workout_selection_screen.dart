import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import 'workout_selection_controller.dart';

class WorkoutSelectionScreen extends StatelessWidget {
  const WorkoutSelectionScreen({super.key});

  static Color accentFor(String type) {
    switch (type) {
      case 'Pull': return AppColors.pullColor;
      case 'Legs': return AppColors.legsColor;
      default:     return AppColors.pushColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.put(WorkoutSelectionController());
    final accent = accentFor(ctrl.workoutType);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _Header(ctrl: ctrl, accent: accent),
            Expanded(
              child: Obx(() => ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
                    itemCount: ctrl.allExercises.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (_, i) {
                      final ex = ctrl.allExercises[i];
                      // ← Obx هنا على كل item عشان يتحدث لوحده
                      return Obx(() => _ExerciseItem(
                            name: ex,
                            isSelected: ctrl.isSelected(ex),
                            accent: accent,
                            onTap: () => ctrl.toggle(ex),
                          ));
                    },
                  )),
            ),
          ],
        ),
      ),
      floatingActionButton: _AddFAB(accent: accent, ctrl: ctrl),
      bottomNavigationBar: _BottomStartBar(ctrl: ctrl, accent: accent),
    );
  }
}

// ════════════════════════════════════════════════════════
// Header
// ════════════════════════════════════════════════════════
class _Header extends StatelessWidget {
  final WorkoutSelectionController ctrl;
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
            onTap: () => Get.back(),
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
                Text(
                  '${ctrl.workoutType.toUpperCase()} DAY',
                  style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w900,
                    color: accent, letterSpacing: 2,
                  ),
                ),
                const Text('Select exercises',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),

          // Count badge
          Obx(() => AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: ctrl.selected.isEmpty
                      ? AppColors.cardBackground
                      : accent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: ctrl.selected.isEmpty
                        ? Colors.white.withOpacity(0.08)
                        : accent.withOpacity(0.4),
                  ),
                ),
                child: Text(
                  '${ctrl.selected.length} selected',
                  style: TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w600,
                    color: ctrl.selected.isEmpty ? AppColors.textSecondary : accent,
                  ),
                ),
              )),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// Exercise Item
// ════════════════════════════════════════════════════════
class _ExerciseItem extends StatelessWidget {
  final String name;
  final bool isSelected;
  final Color accent;
  final VoidCallback onTap;

  const _ExerciseItem({
    required this.name,
    required this.isSelected,
    required this.accent,
    required this.onTap,
  });

  String get _tag {
    final n = name.toLowerCase();
    if (n.contains('bench') || n.contains('fly') || n.contains('dip')) return 'CHEST';
    if (n.contains('lateral') || n.contains('overhead')) return 'SHOULDERS';
    if (n.contains('tricep') || n.contains('pushdown')) return 'TRICEPS';
    if (n.contains('pull-up') || n.contains('pulldown') || n.contains('row') || n.contains('lat')) return 'BACK';
    if (n.contains('deadlift') && !n.contains('romanian')) return 'BACK';
    if (n.contains('bicep') || n.contains('curl')) return 'BICEPS';
    if (n.contains('face')) return 'REAR DELT';
    if (n.contains('squat') || n.contains('leg press') || n.contains('extension')) return 'QUADS';
    if (n.contains('romanian') || n.contains('leg curl') || n.contains('hamstring')) return 'HAMSTRINGS';
    if (n.contains('calf')) return 'CALVES';
    if (n.contains('bulgarian')) return 'GLUTES';
    return 'COMPOUND';
  }

  bool get _darkText => accent.computeLuminance() > 0.3;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: isSelected ? accent.withOpacity(0.07) : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? accent.withOpacity(0.45) : Colors.white.withOpacity(0.06),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            // ── Checkbox ───────────────────────────────
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 22, height: 22,
              decoration: BoxDecoration(
                color: isSelected ? accent : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: isSelected ? accent : Colors.white.withOpacity(0.25),
                  width: 1.5,
                ),
              ),
              child: isSelected
                  ? Icon(Icons.check_rounded,
                      size: 14,
                      color: _darkText ? Colors.black : Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),

            // ── Name ───────────────────────────────────
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                ),
              ),
            ),

            // ── Tag ────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Text(_tag,
                  style: const TextStyle(
                      fontSize: 9, letterSpacing: 1,
                      color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// FAB
// ════════════════════════════════════════════════════════
class _AddFAB extends StatelessWidget {
  final Color accent;
  final WorkoutSelectionController ctrl;
  const _AddFAB({required this.accent, required this.ctrl});

  bool get _darkText => accent.computeLuminance() > 0.3;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      backgroundColor: accent,
      onPressed: () => _showDialog(context),
      child: Icon(Icons.add_rounded, color: _darkText ? Colors.black : Colors.white),
    );
  }

  void _showDialog(BuildContext context) {
    final textCtrl = TextEditingController();
    Get.dialog(
      Dialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ADD EXERCISE',
                  style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w800,
                      letterSpacing: 2, color: accent)),
              const SizedBox(height: 14),
              TextField(
                controller: textCtrl,
                autofocus: true,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                decoration: const InputDecoration(
                  hintText: 'e.g. Cable Crossover',
                  contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
                onSubmitted: (v) {
                  ctrl.addCustomExercise(v);
                  Get.back();
                },
              ),
              const SizedBox(height: 16),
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
                        child: const Text('Cancel',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        ctrl.addCustomExercise(textCtrl.text);
                        Get.back();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text('Add',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700,
                                color: _darkText ? Colors.black : Colors.white)),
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
// Bottom Start Bar
// ════════════════════════════════════════════════════════
class _BottomStartBar extends StatelessWidget {
  final WorkoutSelectionController ctrl;
  final Color accent;
  const _BottomStartBar({required this.ctrl, required this.accent});

  bool get _darkText => accent.computeLuminance() > 0.3;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.06))),
      ),
      child: Obx(() {
        final active = ctrl.canStart;
        return GestureDetector(
          onTap: active ? ctrl.startLogging : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 15),
            decoration: BoxDecoration(
              color: active ? accent : AppColors.cardBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: active ? Colors.transparent : Colors.white.withOpacity(0.08),
              ),
              boxShadow: active
                  ? [BoxShadow(color: accent.withOpacity(0.25), blurRadius: 16, offset: const Offset(0, 4))]
                  : [],
            ),
            child: Text(
              active
                  ? 'START LOGGING  (${ctrl.selected.length})  →'
                  : 'Select at least 1 exercise',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 1,
                color: active
                    ? (_darkText ? Colors.black : Colors.white)
                    : AppColors.textSecondary,
              ),
            ),
          ),
        );
      }),
    );
  }
}