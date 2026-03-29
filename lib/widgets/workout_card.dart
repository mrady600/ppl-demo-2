import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class WorkoutCard extends StatelessWidget {
  final String type;
  final String dayLabel;
  final String muscles;
  final Color accentColor;
  final VoidCallback onTap;

  const WorkoutCard({
    super.key,
    required this.type,
    required this.dayLabel,
    required this.muscles,
    required this.accentColor,
    required this.onTap,
  });

  factory WorkoutCard.push({required VoidCallback onTap}) => WorkoutCard(
        type: 'Push',
        dayLabel: 'DAY A',
        muscles: 'Chest · Shoulders · Triceps',
        accentColor: AppColors.pushColor,
        onTap: onTap,
      );

  factory WorkoutCard.pull({required VoidCallback onTap}) => WorkoutCard(
        type: 'Pull',
        dayLabel: 'DAY B',
        muscles: 'Back · Biceps · Rear Delts',
        accentColor: AppColors.pullColor,
        onTap: onTap,
      );

  factory WorkoutCard.legs({required VoidCallback onTap}) => WorkoutCard(
        type: 'Legs',
        dayLabel: 'DAY C',
        muscles: 'Quads · Hamstrings · Calves',
        accentColor: AppColors.legsColor,
        onTap: onTap,
      );

  IconData get _icon {
    switch (type) {
      case 'Push': return Icons.fitness_center_rounded;
      case 'Pull': return Icons.arrow_upward_rounded;
      case 'Legs': return Icons.directions_run_rounded;
      default:     return Icons.fitness_center_rounded;
    }
  }

  // Green & Blue are bright → black text; Red → white
  bool get _darkText => accentColor.computeLuminance() > 0.3;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accentColor.withOpacity(0.25)),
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
                        accentColor.withOpacity(0.07),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  // Icon bubble
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(_icon, color: accentColor, size: 22),
                  ),
                  const SizedBox(width: 14),

                  // Text
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dayLabel,
                          style: const TextStyle(
                            fontSize: 10,
                            letterSpacing: 2,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          type.toUpperCase(),
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: accentColor,
                            letterSpacing: 2,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          muscles,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Start button
                  GestureDetector(
                    onTap: onTap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: accentColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'START',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: _darkText ? Colors.black : Colors.white,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}