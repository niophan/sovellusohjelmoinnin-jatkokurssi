import 'package:material_ui/material_ui.dart';

import '../../models/workout.dart';
import 'workout_exercise_form_screen.dart';

class WorkoutDayFormScreen extends StatefulWidget {
  final int workoutId;

  const WorkoutDayFormScreen({super.key, required this.workoutId});

  @override
  State<WorkoutDayFormScreen> createState() => _WorkoutDayFormScreenState();
}

class _WorkoutDayFormScreenState extends State<WorkoutDayFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();

  final List<String> _selectedMuscles = [];
  final List<WorkoutExercise> _exercises = [];

  final List<String> _availableMuscles = [
    'Chest',
    'Back',
    'Legs',
    'Shoulders',
    'Arms',
    'Core',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _addExercises() async {
    final exercise = await Navigator.push<WorkoutExercise>(
      context,
      MaterialPageRoute(
        builder: (context) => WorkoutExerciseFormScreen(
          exerciseId: _exercises.length + 1,
        ),
      ),
    );

    if (!mounted) return;

    if (exercise != null) {
      setState(() {
        _exercises.add(exercise);
      });
    }
  }


  void _saveWorkout() {
    if (!_formKey.currentState!.validate()) return;

    final workout = WorkoutDay(
      id: widget.workoutId,
      name: _nameController.text.trim(),
      muscleGroups: _selectedMuscles,
      exercises: _exercises,
    );

    Navigator.pop(context, workout);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Workout')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Workout name',
                hintText: 'Workout A',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter workout name';
                }
                return null;
              },
            ),

            const SizedBox(height: 24),

            const Text('Muscle Groups'),

            const SizedBox(height: 8),

            Wrap(
              spacing: 8,
              children: _availableMuscles.map((muscle) {
                return FilterChip(
                  label: Text(muscle),
                  selected: _selectedMuscles.contains(muscle),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedMuscles.add(muscle);
                      } else {
                        _selectedMuscles.remove(muscle);
                      }
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            const Text('Exercises'),

            ..._exercises.map(
              (exercise) => ListTile(
                title: Text(exercise.exercise.name),
                subtitle: Text('${exercise.sets} sets x ${exercise.reps} reps'),
              ),
            ),

            OutlinedButton.icon(
              onPressed: _addExercises,
              icon: const Icon(Icons.add),
              label: const Text('Add Exercise'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _saveWorkout,
            child: const Text('Save Workout'),
          ),
        ),
      ),
    );
  }
}
