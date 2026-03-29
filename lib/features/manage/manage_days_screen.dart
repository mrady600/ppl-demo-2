import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/controllers/config_controller.dart';
import '../../core/utils/color_utils.dart';

class ManageDaysScreen extends StatelessWidget {
  const ManageDaysScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = ConfigController.to;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _Header(),
            Expanded(
              child: Obx(() {
                if (ctrl.isLoading.value) {
                  return const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.accent));
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  itemCount: ctrl.days.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) =>
                      _DayCard(day: ctrl.days[i], ctrl: ctrl),
                );
              }),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.pushColor,
        onPressed: () => _showAddDayDialog(context, ctrl),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Add Day',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.w700)),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// Header
// ════════════════════════════════════════════════════════
class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(
            bottom: BorderSide(color: Colors.white.withOpacity(0.06))),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(10),
                border:
                    Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: AppColors.textPrimary, size: 16),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('MANAGE',
                    style: TextStyle(
                        fontSize: 10, letterSpacing: 3,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600)),
                Text('MY DAYS',
                    style: TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary, letterSpacing: 2)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// Day Card
// ════════════════════════════════════════════════════════
class _DayCard extends StatelessWidget {
  final WorkoutDay        day;
  final ConfigController  ctrl;
  const _DayCard({required this.day, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final color = hexToColor(day.colorHex);
    final darkText = color.computeLuminance() > 0.3;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        children: [
          // ── Day header ──────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
            child: Row(
              children: [
                // Color dot
                Container(
                  width: 10, height: 10,
                  decoration: BoxDecoration(
                      color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 10),

                // Name
                Expanded(
                  child: Text(day.name,
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w800,
                          color: color, letterSpacing: 1)),
                ),

                // Exercise count
                Text('${day.exercises.length} exercises',
                    style: const TextStyle(
                        fontSize: 10, color: AppColors.textSecondary)),
                const SizedBox(width: 8),

                // Options menu
                PopupMenuButton<String>(
                  color: AppColors.cardBackground,
                  icon: const Icon(Icons.more_vert_rounded,
                      color: AppColors.textSecondary, size: 18),
                  onSelected: (val) async {
                    if (val == 'rename') {
                      _showRenameDialog(context, day, ctrl);
                    } else if (val == 'delete') {
                      _confirmDeleteDay(context, day, ctrl);
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'rename',
                        child: Text('Rename', style: TextStyle(
                            color: AppColors.textPrimary))),
                    if (!day.isDefault)
                      const PopupMenuItem(value: 'delete',
                          child: Text('Delete Day', style: TextStyle(
                              color: AppColors.pushColor))),
                  ],
                ),
              ],
            ),
          ),

          // ── Exercises list ─────────────────────────
          if (day.exercises.isNotEmpty) ...[
            Divider(height: 1, color: Colors.white.withOpacity(0.05)),
            ...day.exercises.map((ex) => _ExerciseTile(
                  exercise: ex, day: day, ctrl: ctrl, color: color)),
          ],

          // ── Add exercise button ────────────────────
          GestureDetector(
            onTap: () => _showAddExerciseDialog(context, day, ctrl),
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                border: Border.all(color: color.withOpacity(0.3),
                    style: BorderStyle.solid),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_rounded, size: 14, color: color),
                  const SizedBox(width: 4),
                  Text('Add Exercise',
                      style: TextStyle(fontSize: 12,
                          fontWeight: FontWeight.w600, color: color)),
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
// Exercise Tile
// ════════════════════════════════════════════════════════
class _ExerciseTile extends StatelessWidget {
  final String           exercise;
  final WorkoutDay       day;
  final ConfigController ctrl;
  final Color            color;
  const _ExerciseTile({required this.exercise, required this.day,
      required this.ctrl, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 1),
      child: Row(
        children: [
          Container(width: 5, height: 5,
              decoration: BoxDecoration(
                  color: color.withOpacity(0.5), shape: BoxShape.circle)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(exercise,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary)),
          ),
          // Edit
          GestureDetector(
            onTap: () =>
                _showRenameExerciseDialog(context, day, exercise, ctrl),
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(Icons.edit_outlined,
                  size: 14, color: AppColors.textSecondary),
            ),
          ),
          // Delete
          GestureDetector(
            onTap: () => _confirmDeleteExercise(context, day, exercise, ctrl),
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(Icons.close_rounded,
                  size: 14, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// Dialogs
// ════════════════════════════════════════════════════════

void _showAddDayDialog(BuildContext context, ConfigController ctrl) {
  final nameCtrl = TextEditingController();
  String selectedColor = ConfigController.colorPalette[
      ctrl.days.length % ConfigController.colorPalette.length];

  Get.dialog(
    StatefulBuilder(builder: (_, setState) {
      return Dialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('NEW DAY',
                  style: TextStyle(fontSize: 13,
                      fontWeight: FontWeight.w800, letterSpacing: 2,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 14),

              // Name input
              TextField(
                controller: nameCtrl,
                autofocus: true,
                style: const TextStyle(
                    color: AppColors.textPrimary, fontSize: 14),
                decoration: const InputDecoration(
                  hintText: 'e.g. Core, Upper Body, Cardio...',
                  contentPadding: EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                ),
              ),
              const SizedBox(height: 14),

              // Color picker
              const Text('COLOR',
                  style: TextStyle(fontSize: 9, letterSpacing: 2,
                      color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: ConfigController.colorPalette.map((hex) {
                  final selected = hex == selectedColor;
                  return GestureDetector(
                    onTap: () => setState(() => selectedColor = hex),
                    child: Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                        color: hexToColor(hex),
                        shape: BoxShape.circle,
                        border: selected
                            ? Border.all(color: Colors.white, width: 2)
                            : null,
                      ),
                      child: selected
                          ? const Icon(Icons.check_rounded,
                              color: Colors.white, size: 14)
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              Row(children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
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
                      if (nameCtrl.text.trim().isNotEmpty) {
                        ctrl.addDay(nameCtrl.text, selectedColor);
                        Get.back();
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: hexToColor(selectedColor),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text('Add',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700,
                              color: Colors.white)),
                    ),
                  ),
                ),
              ]),
            ],
          ),
        ),
      );
    }),
  );
}

void _showAddExerciseDialog(
    BuildContext context, WorkoutDay day, ConfigController ctrl) {
  final textCtrl = TextEditingController();
  final color    = hexToColor(day.colorHex);

  Get.dialog(Dialog(
    backgroundColor: AppColors.cardBackground,
    shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ADD TO ${day.name.toUpperCase()}',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800,
                  letterSpacing: 2, color: color)),
          const SizedBox(height: 14),
          TextField(
            controller: textCtrl,
            autofocus: true,
            style: const TextStyle(
                color: AppColors.textPrimary, fontSize: 14),
            decoration: const InputDecoration(
              hintText: 'e.g. Cable Crunch, Plank...',
              contentPadding: EdgeInsets.symmetric(
                  horizontal: 14, vertical: 12),
            ),
            onSubmitted: (v) {
              ctrl.addExercise(day.id, v);
              Get.back();
            },
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: Colors.white.withOpacity(0.08)),
                ),
                child: const Text('Cancel',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
              ),
            )),
            const SizedBox(width: 10),
            Expanded(child: GestureDetector(
              onTap: () {
                ctrl.addExercise(day.id, textCtrl.text);
                Get.back();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('Add',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: color.computeLuminance() > 0.3
                            ? Colors.black
                            : Colors.white)),
              ),
            )),
          ]),
        ],
      ),
    ),
  ));
}

void _showRenameExerciseDialog(BuildContext context, WorkoutDay day,
    String exercise, ConfigController ctrl) {
  final textCtrl = TextEditingController(text: exercise);
  Get.dialog(Dialog(
    backgroundColor: AppColors.cardBackground,
    shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('RENAME EXERCISE',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800,
                  letterSpacing: 2, color: AppColors.textPrimary)),
          const SizedBox(height: 14),
          TextField(
            controller: textCtrl,
            autofocus: true,
            style: const TextStyle(
                color: AppColors.textPrimary, fontSize: 14),
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(
                  horizontal: 14, vertical: 12),
            ),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: Colors.white.withOpacity(0.08)),
                ),
                child: const Text('Cancel',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
              ),
            )),
            const SizedBox(width: 10),
            Expanded(child: GestureDetector(
              onTap: () {
                ctrl.renameExercise(day.id, exercise, textCtrl.text);
                Get.back();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.pushColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('Save',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13,
                        fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            )),
          ]),
        ],
      ),
    ),
  ));
}

void _showRenameDialog(
    BuildContext context, WorkoutDay day, ConfigController ctrl) {
  final textCtrl = TextEditingController(text: day.name);
  Get.dialog(Dialog(
    backgroundColor: AppColors.cardBackground,
    shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('RENAME DAY',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800,
                  letterSpacing: 2, color: AppColors.textPrimary)),
          const SizedBox(height: 14),
          TextField(
            controller: textCtrl,
            autofocus: true,
            style: const TextStyle(
                color: AppColors.textPrimary, fontSize: 14),
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(
                  horizontal: 14, vertical: 12),
            ),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: Colors.white.withOpacity(0.08)),
                ),
                child: const Text('Cancel',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
              ),
            )),
            const SizedBox(width: 10),
            Expanded(child: GestureDetector(
              onTap: () {
                ctrl.renameDay(day.id, textCtrl.text);
                Get.back();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.pushColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('Save',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13,
                        fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            )),
          ]),
        ],
      ),
    ),
  ));
}

void _confirmDeleteDay(
    BuildContext context, WorkoutDay day, ConfigController ctrl) {
  Get.dialog(Dialog(
    backgroundColor: AppColors.cardBackground,
    shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Delete "${day.name}"?',
              style: const TextStyle(fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          const Text('All exercises in this day will be removed.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: Colors.white.withOpacity(0.08)),
                ),
                child: const Text('Cancel',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
              ),
            )),
            const SizedBox(width: 10),
            Expanded(child: GestureDetector(
              onTap: () {
                Get.back();
                ctrl.deleteDay(day.id);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.pushColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('Delete',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white,
                        fontSize: 13, fontWeight: FontWeight.w700)),
              ),
            )),
          ]),
        ],
      ),
    ),
  ));
}

void _confirmDeleteExercise(BuildContext context, WorkoutDay day,
    String exercise, ConfigController ctrl) {
  Get.dialog(Dialog(
    backgroundColor: AppColors.cardBackground,
    shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Delete "$exercise"?',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: Colors.white.withOpacity(0.08)),
                ),
                child: const Text('Cancel',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
              ),
            )),
            const SizedBox(width: 10),
            Expanded(child: GestureDetector(
              onTap: () {
                Get.back();
                ctrl.deleteExercise(day.id, exercise);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.pushColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('Delete',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white,
                        fontSize: 13, fontWeight: FontWeight.w700)),
              ),
            )),
          ]),
        ],
      ),
    ),
  ));
}