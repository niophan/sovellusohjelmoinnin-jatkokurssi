import 'package:material_ui/material_ui.dart';
import '../models/workout_history.dart';

Color getMuscleColor(String muscleGroup) {
  switch (muscleGroup.toLowerCase()) {
    case 'chest':
      return Colors.red.shade100;
    case 'back':
      return Colors.blue.shade100;
    case 'legs':
      return Colors.green.shade100;
    case 'shoulders':
      return Colors.orange.shade100;
    case 'arms':
      return Colors.purple.shade100;
    case 'core':
      return Colors.teal.shade100;
    default:
      return Colors.grey.shade200;
  }
}

IconData getWorkoutIcon(String workoutName) {
  switch (workoutName.toLowerCase()) {
    case 'workout a':
      return Icons.fitness_center;
    case 'workout b':
      return Icons.sports_gymnastics;
    case 'workout c':
      return Icons.directions_run;
    case 'workout d':
      return Icons.pool;
    default:
      return Icons.sports;
  }
}

Widget buildMetric(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: const Color(0xFFE9A37D)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget buildExerciseRow(WorkoutHistoryExercise exercise) {
    final effort = exercise.repType == 'max'
        ? 'max reps'
        : '${exercise.reps} reps';
    final weight = exercise.weight == 0
        ? 'Bodyweight'
        : '${exercise.weight} kg';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 20,
            color: Color(0xFFE9A37D),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${exercise.sets} sets | $effort | $weight',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String formatDateTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/${local.year} '
        'at ${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
    }
    if (duration.inMinutes > 0) {
      return '${duration.inMinutes}m ${seconds.toString().padLeft(2, '0')}s';
    }
    return '${seconds}s';
  }