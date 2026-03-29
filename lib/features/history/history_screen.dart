import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import 'history_controller.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.put(HistoryController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _Header(ctrl: ctrl),
            _StatsRow(ctrl: ctrl),
            _FilterBar(ctrl: ctrl),
            Expanded(child: _WorkoutList(ctrl: ctrl)),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// Header
// ════════════════════════════════════════════════════════
class _Header extends StatelessWidget {
  final HistoryController ctrl;
  const _Header({required this.ctrl});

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
                border: Border.all(color: Colors.white.withOpacity(0.08)),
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
                Text('WORKOUT',
                    style: TextStyle(fontSize: 10, letterSpacing: 3,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600)),
                Text('HISTORY',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary, letterSpacing: 2)),
              ],
            ),
          ),
          // Refresh button
          GestureDetector(
            onTap: ctrl.loadHistory,
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: const Icon(Icons.refresh_rounded,
                  color: AppColors.textSecondary, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// Stats Row
// ════════════════════════════════════════════════════════
class _StatsRow extends StatelessWidget {
  final HistoryController ctrl;
  const _StatsRow({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Obx(() => Container(
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: Row(
            children: [
              _StatItem(
                value: '${ctrl.totalWorkouts}',
                label: 'WORKOUTS',
                color: AppColors.pushColor,
              ),
              _divider(),
              _StatItem(
                value: ctrl.totalVolume >= 1000
                    ? '${(ctrl.totalVolume / 1000).toStringAsFixed(1)}k'
                    : '${ctrl.totalVolume}',
                label: 'TOTAL KG',
                color: AppColors.pullColor,
              ),
              _divider(),
              _StatItem(
                value: '${ctrl.totalSets}',
                label: 'TOTAL SETS',
                color: AppColors.legsColor,
              ),
            ],
          ),
        ));
  }

  Widget _divider() => Container(
        width: 1, height: 32,
        color: Colors.white.withOpacity(0.06),
      );
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final Color  color;
  const _StatItem(
      {required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  fontSize: 8, letterSpacing: 1.5,
                  color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// Filter Bar
// ════════════════════════════════════════════════════════
class _FilterBar extends StatelessWidget {
  final HistoryController ctrl;
  const _FilterBar({required this.ctrl});

  Color _color(String f) {
    switch (f) {
      case 'Push': return AppColors.pushColor;
      case 'Pull': return AppColors.pullColor;
      case 'Legs': return AppColors.legsColor;
      default:     return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() => Container(
          height: 44,
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: ctrl.filters.map((f) {
              final active = ctrl.selectedFilter.value == f;
              final color  = _color(f);
              return GestureDetector(
                onTap: () => ctrl.selectedFilter.value = f,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: active
                        ? (f == 'All'
                            ? AppColors.pushColor
                            : color.withOpacity(0.15))
                        : AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: active
                          ? (f == 'All' ? Colors.transparent : color.withOpacity(0.5))
                          : Colors.white.withOpacity(0.08),
                    ),
                  ),
                  child: Text(
                    f,
                    style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w700,
                      color: active
                          ? (f == 'All' ? Colors.white : color)
                          : AppColors.textSecondary,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ));
  }
}

// ════════════════════════════════════════════════════════
// Workout List
// ════════════════════════════════════════════════════════
class _WorkoutList extends StatelessWidget {
  final HistoryController ctrl;
  const _WorkoutList({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (ctrl.isLoading.value) {
        return const Center(
            child: CircularProgressIndicator(color: AppColors.accent));
      }

      final list = ctrl.filtered;

      if (list.isEmpty) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.fitness_center_rounded,
                  size: 48, color: Colors.white.withOpacity(0.1)),
              const SizedBox(height: 12),
              const Text('No workouts yet',
                  style: TextStyle(
                      fontSize: 14, color: AppColors.textSecondary)),
              const SizedBox(height: 6),
              const Text('Start training to see your history here!',
                  style: TextStyle(
                      fontSize: 11, color: Color(0xFF444444))),
            ],
          ),
        );
      }

      return RefreshIndicator(
        color: AppColors.accent,
        backgroundColor: AppColors.cardBackground,
        onRefresh: ctrl.loadHistory,
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (_, i) => _WorkoutCard(
            workout: list[i],
            ctrl: ctrl,
          ),
        ),
      );
    });
  }
}

// ════════════════════════════════════════════════════════
// Workout Card (expandable)
// ════════════════════════════════════════════════════════
class _WorkoutCard extends StatelessWidget {
  final WorkoutHistory    workout;
  final HistoryController ctrl;
  const _WorkoutCard({required this.workout, required this.ctrl});

  Color get _accent {
    switch (workout.type) {
      case 'Pull': return AppColors.pullColor;
      case 'Legs': return AppColors.legsColor;
      default:     return AppColors.pushColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final expanded = ctrl.isExpanded(workout.id);
      return GestureDetector(
        onTap: () => ctrl.toggleExpand(workout.id),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: expanded
                  ? _accent.withOpacity(0.35)
                  : Colors.white.withOpacity(0.06),
              width: expanded ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              // ── Card header (always visible) ─────────
              _CardHeader(workout: workout, accent: _accent,
                  expanded: expanded, ctrl: ctrl),

              // ── Expanded details ─────────────────────
              if (expanded) ...[
                Divider(height: 1,
                    color: Colors.white.withOpacity(0.06)),
                _CardDetails(workout: workout, accent: _accent),
              ],
            ],
          ),
        ),
      );
    });
  }
}

// ── Card header ───────────────────────────────────────
class _CardHeader extends StatelessWidget {
  final WorkoutHistory    workout;
  final Color             accent;
  final bool              expanded;
  final HistoryController ctrl;
  const _CardHeader({
    required this.workout, required this.accent,
    required this.expanded, required this.ctrl,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        children: [
          // Type icon bubble
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: accent.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_icon, color: accent, size: 20),
          ),
          const SizedBox(width: 12),

          // Date + type
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      workout.type.toUpperCase(),
                      style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w900,
                        color: accent, letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text('DAY',
                        style: const TextStyle(
                            fontSize: 10, color: AppColors.textSecondary,
                            letterSpacing: 1)),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(workout.dateFormatted,
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textSecondary)),
                    const Text('  ·  ',
                        style: TextStyle(
                            fontSize: 11, color: Color(0xFF333333))),
                    Text(workout.timeFormatted,
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
              ],
            ),
          ),

          // Quick stats
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(workout.durationFormatted,
                  style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w700,
                      color: accent)),
              const SizedBox(height: 2),
              Text('${workout.totalSets} sets',
                  style: const TextStyle(
                      fontSize: 10, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(width: 8),

          // Chevron
          Icon(
            expanded
                ? Icons.keyboard_arrow_up_rounded
                : Icons.keyboard_arrow_down_rounded,
            color: AppColors.textSecondary, size: 20,
          ),
        ],
      ),
    );
  }

  IconData get _icon {
    switch (workout.type) {
      case 'Pull': return Icons.arrow_upward_rounded;
      case 'Legs': return Icons.directions_run_rounded;
      default:     return Icons.fitness_center_rounded;
    }
  }
}

// ── Card details (expanded) ───────────────────────────
class _CardDetails extends StatelessWidget {
  final WorkoutHistory workout;
  final Color          accent;
  const _CardDetails({required this.workout, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Volume chip row
          Row(
            children: [
              _chip(
                '${workout.totalVolume} kg total volume',
                Icons.monitor_weight_outlined,
                accent,
              ),
              const SizedBox(width: 8),
              _chip(
                workout.durationFormatted,
                Icons.timer_outlined,
                AppColors.legsColor,
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Exercise breakdown
          ...workout.exercises.map((ex) => _ExerciseDetail(
                ex: ex, accent: accent)),

          // Delete button
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => _confirmDelete(context),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.pushColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: AppColors.pushColor.withOpacity(0.2)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.delete_outline_rounded,
                      color: AppColors.pushColor, size: 14),
                  SizedBox(width: 6),
                  Text('Delete Workout',
                      style: TextStyle(
                          fontSize: 11, color: AppColors.pushColor,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 5),
          Text(label,
              style: TextStyle(
                  fontSize: 10, color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    Get.dialog(
      Dialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Delete Workout?',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              const Text('This action cannot be undone.',
                  style: TextStyle(
                      fontSize: 12, color: AppColors.textSecondary)),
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
                        Get.find<HistoryController>()
                            .deleteWorkout(workout.id);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.pushColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text('Delete',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.white, fontSize: 13,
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

// ── Exercise detail row ───────────────────────────────
class _ExerciseDetail extends StatelessWidget {
  final Map<String, dynamic> ex;
  final Color                accent;
  const _ExerciseDetail({required this.ex, required this.accent});

  @override
  Widget build(BuildContext context) {
    final sets = List<Map<String, dynamic>>.from(ex['sets'] ?? []);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Exercise name
          Row(
            children: [
              Container(width: 6, height: 6,
                  decoration: BoxDecoration(
                      color: accent, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Text(ex['name'] as String? ?? '',
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
            ],
          ),
          if (sets.isNotEmpty) ...[
            const SizedBox(height: 8),
            // Sets header
            Row(
              children: const [
                SizedBox(width: 14),
                Expanded(
                    child: Text('SET',
                        style: TextStyle(fontSize: 8, letterSpacing: 2,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600))),
                Expanded(
                    child: Text('KG',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 8, letterSpacing: 2,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600))),
                Expanded(
                    child: Text('REPS',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 8, letterSpacing: 2,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600))),
              ],
            ),
            const SizedBox(height: 4),
            // Sets rows
            ...sets.asMap().entries.map((e) {
              final i   = e.key;
              final set = e.value;
              final w   = set['weight'] as String? ?? '-';
              final r   = set['reps'] as String? ?? '-';
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    SizedBox(
                      width: 14,
                      child: Text('${i + 1}',
                          style: TextStyle(
                              fontSize: 10, color: accent,
                              fontWeight: FontWeight.w700)),
                    ),
                    Expanded(
                        child: Text(w.isEmpty ? '-' : '$w kg',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary))),
                    Expanded(
                        child: Text(r.isEmpty ? '-' : '$r reps',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary))),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}