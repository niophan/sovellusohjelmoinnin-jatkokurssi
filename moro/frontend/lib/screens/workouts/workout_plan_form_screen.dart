import 'package:material_ui/material_ui.dart';
import '../../models/workout.dart';
import 'workout_day_form_screen.dart';

class WorkoutPlanFormScreen extends StatefulWidget {
  const WorkoutPlanFormScreen({
    super.key,
    required this.planId,
  });

  final int planId;

  @override
  State<WorkoutPlanFormScreen> createState() =>
      _WorkoutPlanFormScreenState();
}

class _WorkoutPlanFormScreenState extends State<WorkoutPlanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _noteController = TextEditingController();
  final List<WorkoutDay> _workouts = [];

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _addWorkout() async {
    final workout = await Navigator.push<WorkoutDay>(
      context,
      MaterialPageRoute(
        builder: (context) => WorkoutDayFormScreen(
          workoutId: _workouts.length + 1,
        ),
      ),
    );

    if (!mounted) return;

    if (workout != null) {
      setState(() {
        _workouts.add(workout);
      });
    }
  }

  void _savePlan() {
    if (!_formKey.currentState!.validate()) return;

    final notes = _noteController.text
        .split('\n')
        .map((note) => note.trim())
        .where((note) => note.isNotEmpty)
        .toList();

    final plan = WorkoutPlan(
      id: widget.planId,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      note: notes.isEmpty ? null : notes,
      workouts: _workouts,
    );

    Navigator.pop(context, plan);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New workout plan')),
      body: 
      Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Plan name'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a plan name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes (optional, one note per line)',
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Workouts',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            ..._workouts.map((workout) {
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.fitness_center),
                  title: Text(workout.name),
                  subtitle: Text(
                    '${workout.exercises.length} exercises',
                  ),
                ),
              );
            }),

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: _addWorkout,
              icon: const Icon(Icons.add),
              label: const Text('Add Workout'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _savePlan,
            child: const Text('Save plan'),
          ),
        ),
      ),
    );
  }
}