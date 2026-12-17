import 'package:material_ui/material_ui.dart';

import '../../models/workout.dart';

class WorkoutExerciseFormScreen extends StatefulWidget {
  final int exerciseId;

  const WorkoutExerciseFormScreen({
    super.key,
    required this.exerciseId,
  });

  @override
  State<WorkoutExerciseFormScreen> createState() =>
      _WorkoutExerciseFormScreenState();
}

class _WorkoutExerciseFormScreenState extends State<WorkoutExerciseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _exerciseIdController = TextEditingController();
  final _exerciseNameController = TextEditingController();
  final _setsController = TextEditingController(text: '3');
  final _repsController = TextEditingController(text: '8');
  final _weightController = TextEditingController(text: '0');
  bool _isMaxReps = false;

  @override
  void dispose() {
    _exerciseIdController.dispose();
    _exerciseNameController.dispose();
    _setsController.dispose();
    _repsController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _saveExercise() {
    if (!_formKey.currentState!.validate()) return;

    final sets = int.tryParse(_setsController.text.trim());
    final reps = _isMaxReps
        ? 1
        : int.tryParse(_repsController.text.trim()) ?? 0;
    final weight = double.tryParse(_weightController.text.trim());

    if (sets == null ||
        sets < 1 ||
        weight == null ||
        !weight.isFinite ||
        weight < 0 ||
        (!_isMaxReps && reps < 1)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter valid sets, reps, and weight values.'),
        ),
      );
      return;
    }

    final workoutExercise = WorkoutExercise(
      id: widget.exerciseId,
      exercise: Exercise(
        id: _exerciseIdController.text.trim(),
        name: _exerciseNameController.text.trim(),
      ),
      sets: sets,
      reps: reps,
      weight: weight,
      repType: _isMaxReps ? 'max' : 'fixed',
    );

    Navigator.pop(context, workoutExercise);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add exercise')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _exerciseNameController,
              decoration: const InputDecoration(labelText: 'Exercise name'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter an exercise name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _exerciseIdController,
              decoration: const InputDecoration(
                labelText: 'Exercise ID',
                hintText: 'e.g. bench_press',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter an exercise ID';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _setsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Sets'),
              validator: (value) {
                final sets = int.tryParse(value?.trim() ?? '');
                if (sets == null || sets < 1) {
                  return 'Enter at least 1 set';
                }
                return null;
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Max reps'),
              value: _isMaxReps,
              onChanged: (value) {
                setState(() {
                  _isMaxReps = value;
                });
              },
            ),
            if (!_isMaxReps)
              TextFormField(
                controller: _repsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Reps'),
                validator: (value) {
                  final reps = int.tryParse(value?.trim() ?? '');
                  if (reps == null || reps < 1) {
                    return 'Enter at least 1 rep';
                  }
                  return null;
                },
              ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _weightController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Weight (kg)'),
              validator: (value) {
                final weight = double.tryParse(value?.trim() ?? '');
                if (weight == null || !weight.isFinite || weight < 0) {
                  return 'Enter a valid weight of 0 or more';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _saveExercise,
            child: const Text('Save exercise'),
          ),
        ),
      ),
    );
  }
}