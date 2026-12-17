import 'package:material_ui/material_ui.dart';
import 'package:moro/utils/helper_functions.dart';
import '../../models/workout.dart';
import 'exercise_details_screen.dart';

class WorkoutDetailsScreen extends StatelessWidget {
  final WorkoutPlan workoutPlan;

  const WorkoutDetailsScreen({super.key, required this.workoutPlan});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(workoutPlan.name)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for(final workout in workoutPlan.workouts)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: 
                SizedBox(
                  width: double.infinity,
                  height: 100,
                  child: 
                    Card(
                      clipBehavior: Clip.antiAlias,
                      color: const Color(0xFF51413F),
                      child: ListTile(
                        leading: CircleAvatar(
                          radius: 30,
                          backgroundColor: const Color (0xFFC65A28),
                          child: Icon(getWorkoutIcon(workout.name), size: 40),
                        ),
                        title: 
                          Text(
                            workout.name,
                            style: const TextStyle(
                              color: Colors.white                        )
                          ),
                        
                        subtitle: Wrap(
                          spacing: 10,
                          children: [
                            if (workout.muscleGroups.isNotEmpty)
                            for (final muscleGroup in workout.muscleGroups)
                              Chip(
                                backgroundColor: getMuscleColor(muscleGroup),
                                label: Text(muscleGroup))
                          ],
                        ),
                        isThreeLine: true,
                        trailing: const Icon(
                          Icons.chevron_right,
                          color: Colors.white70,
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ExerciseDetailsScreen(
                              planId: workoutPlan.id,
                              workout: workout,
                            ),
                          ),
                        ),
                      ),
                    ),
                ),
              ),
            if (workoutPlan.note != null && workoutPlan.note!.isNotEmpty) ...[
              const SizedBox(height: 16),
              for (final note in workoutPlan.note!)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('\u2022 '),
                      Expanded(
                        child: Text(
                          note,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
