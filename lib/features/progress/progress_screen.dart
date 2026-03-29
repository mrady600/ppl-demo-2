import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import 'progress_controller.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.put(ProgressController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _Header(ctrl: ctrl),
            Expanded(
              child: Obx(() {
                if (ctrl.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.accent),
                  );
                }
                return RefreshIndicator(
                  color: AppColors.accent,
                  backgroundColor: AppColors.cardBackground,
                  onRefresh: ctrl.refresh,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Overview stats
                        _OverviewStats(ctrl: ctrl),
                        const SizedBox(height: 16),

                        // 2. Streak + Month
                        _StreakSection(ctrl: ctrl),
                        const SizedBox(height: 16),

                        // 3. Volume chart
                        _VolumeChart(ctrl: ctrl),
                        const SizedBox(height: 16),

                        // 4. PPL Ratio
                        _PPLRatio(ctrl: ctrl),
                        const SizedBox(height: 16),

                        // 5. Personal Records
                        _PRSection(ctrl: ctrl),
                      ],
                    ),
                  ),
                );
              }),
            ),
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
  final ProgressController ctrl;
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
                Text('YOUR', style: TextStyle(fontSize: 10, letterSpacing: 3,
                    color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                Text('PROGRESS', style: TextStyle(fontSize: 22,
                    fontWeight: FontWeight.w900, color: AppColors.textPrimary,
                    letterSpacing: 2)),
              ],
            ),
          ),
          GestureDetector(
            onTap: ctrl.refresh,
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
// Overview Stats
// ════════════════════════════════════════════════════════
class _OverviewStats extends StatelessWidget {
  final ProgressController ctrl;
  const _OverviewStats({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Obx(() => Row(
          children: [
            _StatCard(
              value: '${ctrl.totalWorkouts.value}',
              label: 'WORKOUTS',
              color: AppColors.pushColor,
              icon: Icons.fitness_center_rounded,
            ),
            const SizedBox(width: 10),
            _StatCard(
              value: ctrl.totalVolume.value >= 1000
                  ? '${(ctrl.totalVolume.value / 1000).toStringAsFixed(1)}k'
                  : '${ctrl.totalVolume.value}',
              label: 'TOTAL KG',
              color: AppColors.pullColor,
              icon: Icons.monitor_weight_outlined,
            ),
            const SizedBox(width: 10),
            _StatCard(
              value: '${ctrl.totalSets.value}',
              label: 'TOTAL SETS',
              color: AppColors.legsColor,
              icon: Icons.repeat_rounded,
            ),
          ],
        ));
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color  color;
  final IconData icon;
  const _StatCard({required this.value, required this.label,
      required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(fontSize: 20,
                fontWeight: FontWeight.w900, color: color)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 8,
                letterSpacing: 1.5, color: AppColors.textSecondary,
                fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// Streak + Month
// ════════════════════════════════════════════════════════
class _StreakSection extends StatelessWidget {
  final ProgressController ctrl;
  const _StreakSection({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Obx(() => Row(
          children: [
            Expanded(
              child: _InfoTile(
                emoji: '🔥',
                value: '${ctrl.streakCount.value}',
                unit: 'days',
                label: 'Current Streak',
                color: AppColors.legsColor,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _InfoTile(
                emoji: '📅',
                value: '${ctrl.monthDays.value}',
                unit: 'days',
                label: 'This Month',
                color: AppColors.pullColor,
              ),
            ),
          ],
        ));
  }
}

class _InfoTile extends StatelessWidget {
  final String emoji;
  final String value;
  final String unit;
  final String label;
  final Color  color;
  const _InfoTile({required this.emoji, required this.value,
      required this.unit, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(value, style: TextStyle(fontSize: 24,
                      fontWeight: FontWeight.w900, color: color)),
                  const SizedBox(width: 3),
                  Text(unit, style: const TextStyle(fontSize: 10,
                      color: AppColors.textSecondary)),
                ],
              ),
              Text(label, style: const TextStyle(fontSize: 10,
                  color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// Volume Chart (custom bar chart)
// ════════════════════════════════════════════════════════
class _VolumeChart extends StatelessWidget {
  final ProgressController ctrl;
  const _VolumeChart({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + filter
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('VOLUME OVER TIME',
                        style: TextStyle(fontSize: 9, letterSpacing: 2.5,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600)),
                    SizedBox(height: 2),
                    Text('kg lifted per session',
                        style: TextStyle(fontSize: 11,
                            color: Color(0xFF555555))),
                  ],
                ),
              ),
              // Filter chips
              Obx(() => Row(
                    children: ctrl.chartFilters.map((f) {
                      final active = ctrl.chartFilter.value == f;
                      return GestureDetector(
                        onTap: () => ctrl.chartFilter.value = f,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          margin: const EdgeInsets.only(left: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.pushColor
                                : Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(f,
                              style: TextStyle(
                                  fontSize: 10, fontWeight: FontWeight.w700,
                                  color: active
                                      ? Colors.white
                                      : AppColors.textSecondary)),
                        ),
                      );
                    }).toList(),
                  )),
            ],
          ),
          const SizedBox(height: 16),

          // Chart
          Obx(() {
            final points = ctrl.volumeChart;
            if (points.isEmpty) {
              return const SizedBox(
                height: 100,
                child: Center(
                  child: Text('No data for this period',
                      style: TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
                ),
              );
            }
            final maxVol = points.map((p) => p.volume).reduce(
                (a, b) => a > b ? a : b);

            return SizedBox(
              height: 120,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: points.asMap().entries.map((e) {
                  final p      = e.value;
                  final ratio  = maxVol > 0 ? p.volume / maxVol : 0.0;
                  final isLast = e.key == points.length - 1;

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // Volume label on tallest bar
                          if (p.volume == maxVol)
                            Text(
                              p.volume >= 1000
                                  ? '${(p.volume / 1000).toStringAsFixed(1)}k'
                                  : '${p.volume}',
                              style: const TextStyle(
                                  fontSize: 8, color: AppColors.pushColor,
                                  fontWeight: FontWeight.w700),
                            ),
                          const SizedBox(height: 2),
                          // Bar
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 500),
                            height: 80 * ratio + (ratio > 0 ? 4 : 2),
                            decoration: BoxDecoration(
                              color: isLast
                                  ? AppColors.pushColor
                                  : AppColors.pushColor.withOpacity(0.4),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 4),
                          // Day label
                          Text(
                            DateFormat('d').format(p.date),
                            style: const TextStyle(
                                fontSize: 8, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// PPL Ratio
// ════════════════════════════════════════════════════════
class _PPLRatio extends StatelessWidget {
  final ProgressController ctrl;
  const _PPLRatio({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final total = ctrl.pushCount.value + ctrl.pullCount.value +
          ctrl.legsCount.value;
      if (total == 0) return const SizedBox.shrink();

      final pushR = ctrl.pushCount.value / total;
      final pullR = ctrl.pullCount.value / total;
      final legsR = ctrl.legsCount.value / total;

      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('WORKOUT SPLIT',
                style: TextStyle(fontSize: 9, letterSpacing: 2.5,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),

            // Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Row(
                children: [
                  _RatioBar(ratio: pushR, color: AppColors.pushColor),
                  _RatioBar(ratio: pullR, color: AppColors.pullColor),
                  _RatioBar(ratio: legsR, color: AppColors.legsColor),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Labels
            Row(
              children: [
                _RatioLabel('PUSH', ctrl.pushCount.value, pushR,
                    AppColors.pushColor),
                _RatioLabel('PULL', ctrl.pullCount.value, pullR,
                    AppColors.pullColor),
                _RatioLabel('LEGS', ctrl.legsCount.value, legsR,
                    AppColors.legsColor),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _RatioBar({required double ratio, required Color color}) {
    return Expanded(
      flex: (ratio * 100).round(),
      child: Container(height: 12, color: color),
    );
  }

  Widget _RatioLabel(
      String label, int count, double ratio, Color color) {
    return Expanded(
      child: Row(
        children: [
          Container(width: 8, height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 10,
                  fontWeight: FontWeight.w700, color: color)),
              Text('$count · ${(ratio * 100).round()}%',
                  style: const TextStyle(
                      fontSize: 9, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// Personal Records
// ════════════════════════════════════════════════════════
class _PRSection extends StatelessWidget {
  final ProgressController ctrl;
  const _PRSection({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (ctrl.prs.isEmpty) return const SizedBox.shrink();

      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Text('🏆', style: TextStyle(fontSize: 16)),
                SizedBox(width: 8),
                Text('PERSONAL RECORDS',
                    style: TextStyle(fontSize: 9, letterSpacing: 2.5,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 12),
            ...ctrl.prs.map((pr) => _PRRow(pr: pr)),
          ],
        ),
      );
    });
  }
}

class _PRRow extends StatelessWidget {
  final PersonalRecord pr;
  const _PRRow({required this.pr});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          // Trophy badge
          Container(
            width: 28, height: 28,
            decoration: BoxDecoration(
              color: AppColors.pushColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.emoji_events_rounded,
                color: AppColors.pushColor, size: 14),
          ),
          const SizedBox(width: 10),

          // Exercise name
          Expanded(
            child: Text(pr.exercise,
                style: const TextStyle(fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
          ),

          // Weight x reps
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(pr.display,
                  style: const TextStyle(fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: AppColors.pushColor)),
              Text(pr.dateStr,
                  style: const TextStyle(
                      fontSize: 9, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}