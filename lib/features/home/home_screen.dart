import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/controllers/config_controller.dart';
import '../../core/utils/color_utils.dart';
import 'home_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl   = Get.find<HomeController>();
    final config = ConfigController.to;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Obx(() {
          if (ctrl.isLoading.value) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.accent));
          }
          return RefreshIndicator(
            color: AppColors.accent,
            backgroundColor: AppColors.cardBackground,
            onRefresh: ctrl.refresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Header(ctrl: ctrl),
                  const SizedBox(height: 16),
                  _StreakRow(ctrl: ctrl),
                  const SizedBox(height: 16),
                  _WeeklyChart(ctrl: ctrl),
                  const SizedBox(height: 20),

                  // Section title + Manage button
                  Row(
                    children: [
                      const Expanded(
                        child: Text('CHOOSE YOUR DAY',
                            style: TextStyle(fontSize: 10, letterSpacing: 3,
                                color: Color(0xFF555555),
                                fontWeight: FontWeight.w600)),
                      ),
                      GestureDetector(
                        onTap: () => Get.toNamed('/manage-days'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.1)),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.tune_rounded,
                                  size: 12,
                                  color: AppColors.textSecondary),
                              SizedBox(width: 4),
                              Text('Manage',
                                  style: TextStyle(
                                      fontSize: 10,
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Dynamic workout day cards
                  Obx(() => Column(
                        children: config.days.asMap().entries.map((e) {
                          final day = e.value;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _WorkoutDayCard(day: day),
                          );
                        }).toList(),
                      )),

                  const SizedBox(height: 6),
                  _LastWorkoutChip(ctrl: ctrl),
                  const SizedBox(height: 16),
                  _QuoteCard(quote: ctrl.dailyQuote),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          );
        }),
      ),
      bottomNavigationBar: const _BottomNav(),
    );
  }
}

// ════════════════════════════════════════════════════════
// Dynamic Workout Day Card
// ════════════════════════════════════════════════════════
class _WorkoutDayCard extends StatelessWidget {
  final WorkoutDay day;
  const _WorkoutDayCard({required this.day});

  @override
  Widget build(BuildContext context) {
    final color    = hexToColor(day.colorHex);
    final darkText = color.computeLuminance() > 0.3;

    return GestureDetector(
      onTap: () => Get.toNamed('/workout-selection', arguments: day.id),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Stack(
          children: [
            // Color wash
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        color.withOpacity(0.07),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  // Icon bubble
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(_iconFor(day.name),
                        color: color, size: 22),
                  ),
                  const SizedBox(width: 14),

                  // Text
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(day.name.toUpperCase(),
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: color,
                                letterSpacing: 2,
                                height: 1)),
                        const SizedBox(height: 3),
                        Text(
                          day.exercises.isEmpty
                              ? 'No exercises yet — tap Manage'
                              : '${day.exercises.length} exercises',
                          style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),

                  // Start button
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('START',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: darkText ? Colors.black : Colors.white,
                            letterSpacing: 1)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconFor(String name) {
    final n = name.toLowerCase();
    if (n.contains('push') || n.contains('chest') || n.contains('upper'))
      return Icons.fitness_center_rounded;
    if (n.contains('pull') || n.contains('back') || n.contains('row'))
      return Icons.arrow_upward_rounded;
    if (n.contains('leg') || n.contains('squat') || n.contains('lower'))
      return Icons.directions_run_rounded;
    if (n.contains('core') || n.contains('abs'))
      return Icons.rotate_right_rounded;
    if (n.contains('cardio') || n.contains('run'))
      return Icons.favorite_rounded;
    if (n.contains('shoulder') || n.contains('delt'))
      return Icons.accessibility_new_rounded;
    return Icons.sports_gymnastics_rounded;
  }
}

// ════════════════════════════════════════════════════════
// Header
// ════════════════════════════════════════════════════════
class _Header extends StatelessWidget {
  final HomeController ctrl;
  const _Header({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${ctrl.greeting},',
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textSecondary)),
              const SizedBox(height: 2),
              Obx(() => RichText(
                    text: TextSpan(
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary),
                      children: [
                        const TextSpan(text: 'Hey '),
                        TextSpan(
                          text: ctrl.userName.value.isEmpty
                              ? 'Champ'
                              : ctrl.userName.value,
                          style: const TextStyle(
                              color: AppColors.pushColor),
                        ),
                        const TextSpan(text: ' 👊'),
                      ],
                    ),
                  )),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: Colors.white.withOpacity(0.08)),
                ),
                child: Text(ctrl.todayFormatted,
                    style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                        letterSpacing: 1.5)),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: () => Get.toNamed('/profile'),
          child: Obx(() => CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.pushColor.withOpacity(0.15),
                backgroundImage: ctrl.userPhoto.value.isNotEmpty
                    ? NetworkImage(ctrl.userPhoto.value)
                    : null,
                child: ctrl.userPhoto.value.isEmpty
                    ? Text(
                        ctrl.userName.value.isNotEmpty
                            ? ctrl.userName.value[0].toUpperCase()
                            : 'G',
                        style: const TextStyle(
                            color: AppColors.pushColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 18))
                    : null,
              )),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════
// Streak Row
// ════════════════════════════════════════════════════════
class _StreakRow extends StatelessWidget {
  final HomeController ctrl;
  const _StreakRow({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          const Text('🔥', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Current Streak',
                    style: TextStyle(fontSize: 11,
                        color: AppColors.textSecondary, letterSpacing: 1)),
                SizedBox(height: 1),
                Text('Keep crushing it!',
                    style: TextStyle(
                        fontSize: 10, color: Color(0xFF555555))),
              ],
            ),
          ),
          Obx(() => RichText(
                text: TextSpan(
                  style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppColors.legsColor),
                  children: [
                    TextSpan(
                        text: '${ctrl.streakCount.value}',
                        style: const TextStyle(fontSize: 28)),
                    const TextSpan(
                        text: ' DAYS',
                        style: TextStyle(fontSize: 11, letterSpacing: 1)),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// Weekly Chart
// ════════════════════════════════════════════════════════
class _WeeklyChart extends StatelessWidget {
  final HomeController ctrl;
  const _WeeklyChart({required this.ctrl});

  static const _days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('THIS WEEK',
              style: TextStyle(fontSize: 10, letterSpacing: 3,
                  color: Color(0xFF555555), fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Obx(() {
            final week  = ctrl.weeklyWorkouts;
            final today = DateTime.now().weekday - 1;
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(7, (i) {
                final worked  = week.length > i && week[i] == 1;
                final isToday = i == today;
                return Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      width: 28,
                      height: worked ? 36 : 12,
                      decoration: BoxDecoration(
                        color: worked
                            ? AppColors.pushColor
                            : Colors.white.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(6),
                        border: isToday
                            ? Border.all(
                                color: AppColors.pullColor, width: 1.5)
                            : null,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(_days[i],
                        style: TextStyle(
                            fontSize: 10, fontWeight: FontWeight.w600,
                            color: isToday
                                ? AppColors.pullColor
                                : AppColors.textSecondary,
                            letterSpacing: 1)),
                  ],
                );
              }),
            );
          }),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// Last Workout Chip
// ════════════════════════════════════════════════════════
class _LastWorkoutChip extends StatelessWidget {
  final HomeController ctrl;
  const _LastWorkoutChip({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (ctrl.lastWorkoutType.value.isEmpty) return const SizedBox.shrink();
      final config = ConfigController.to;
      final day    = config.days.firstWhereOrNull(
          (d) => d.name == ctrl.lastWorkoutType.value);
      final color  = day != null
          ? hexToColor(day.colorHex)
          : AppColors.pushColor;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Row(
          children: [
            Container(width: 8, height: 8,
                decoration: BoxDecoration(
                    color: color, shape: BoxShape.circle)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('LAST WORKOUT',
                      style: TextStyle(fontSize: 9, letterSpacing: 2,
                          color: AppColors.textSecondary)),
                  const SizedBox(height: 2),
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary),
                      children: [
                        TextSpan(
                            text: '${ctrl.lastWorkoutType.value} Day ',
                            style: TextStyle(color: color)),
                        TextSpan(
                            text: '· ${ctrl.lastWorkoutDate.value}',
                            style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w400)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Text('${ctrl.lastWorkoutSets.value} sets',
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
      );
    });
  }
}

// ════════════════════════════════════════════════════════
// Quote Card
// ════════════════════════════════════════════════════════
class _QuoteCard extends StatelessWidget {
  final String quote;
  const _QuoteCard({required this.quote});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.pushColor.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('DAILY MOTIVATION',
              style: TextStyle(fontSize: 9, letterSpacing: 2.5,
                  color: AppColors.pushColor, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text('"$quote"',
              style: const TextStyle(fontSize: 13,
                  color: AppColors.textSecondary,
                  fontStyle: FontStyle.italic, height: 1.5)),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// Bottom Nav
// ════════════════════════════════════════════════════════
class _BottomNav extends StatelessWidget {
  const _BottomNav();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        border: Border(
            top: BorderSide(color: Colors.white.withOpacity(0.08))),
      ),
      padding: const EdgeInsets.only(bottom: 16, top: 10),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(icon: Icons.grid_view_rounded,
              label: 'Home', active: true),
          _NavItem(icon: Icons.bar_chart_rounded,    label: 'History'),
          _NavItem(icon: Icons.trending_up_rounded,  label: 'Progress'),
          _NavItem(icon: Icons.person_outline_rounded, label: 'Profile'),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String   label;
  final bool     active;
  const _NavItem(
      {required this.icon, required this.label, this.active = false});

  @override
  Widget build(BuildContext context) {
    final color =
        active ? AppColors.pushColor : AppColors.textSecondary;
    return GestureDetector(
      onTap: () {
        if (label == 'Profile') {
          Get.toNamed('/profile');
        } else if (label == 'History') {
          Get.toNamed('/history');
        } else if (label == 'Progress') {
          Get.toNamed('/progress');
        }
      },
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 3),
          Text(label,
              style: TextStyle(
                  fontSize: 9, letterSpacing: 1,
                  color: color,
                  fontWeight: active
                      ? FontWeight.w700
                      : FontWeight.w400)),
          const SizedBox(height: 2),
          if (active)
            Container(
                width: 4, height: 4,
                decoration: const BoxDecoration(
                    color: AppColors.pushColor,
                    shape: BoxShape.circle)),
        ],
      ),
    );
  }
}