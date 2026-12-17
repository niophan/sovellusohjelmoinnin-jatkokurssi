import 'package:material_ui/material_ui.dart';

import 'dart:async';

import '../../models/workout.dart';
import '../../models/workout_history.dart';
import '../../services/workout_service.dart';

class ExerciseDetailsScreen extends StatefulWidget {
  final WorkoutDay workout;
  final int planId;

  const ExerciseDetailsScreen({
    super.key,
    required this.workout,
    required this.planId,
  });

  @override
  State<ExerciseDetailsScreen> createState() => _ExerciseDetailsScreenState();
}

class _ExerciseDetailsScreenState extends State<ExerciseDetailsScreen> {
  final _workoutService = WorkoutService();
  late List<WorkoutExercise> _exercises;

  final Stopwatch _stopwatch = Stopwatch();
  Timer? _displayTimer;
  DateTime? _startedAt;
  DateTime? _finishedAt;
  Duration _elapsed = Duration.zero;
  bool _isSavingHistory = false;

  @override
  void initState() {
    super.initState();
    _exercises = List.of(widget.workout.exercises);
  }

  Future<void> _editExercise(WorkoutExercise exercise) async {
    final setsController = TextEditingController(
      text: exercise.sets.toString(),
    );
    final repsController = TextEditingController(
      text: exercise.reps > 0 ? exercise.reps.toString() : '1',
    );
    final weightController = TextEditingController(
      text: exercise.weight.toString(),
    );

    try {
      var isMaxReps = exercise.repType == 'max';
      final values = await showDialog<Map<String, String>>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text('Edit ${exercise.exercise.name}'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: setsController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Sets'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Max reps'),
                  value: isMaxReps,
                  onChanged: (value) {
                    setDialogState(() {
                      isMaxReps = value;
                    });
                  },
                ),
                TextField(
                  controller: repsController,
                  enabled: !isMaxReps,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: isMaxReps ? 'Reps (max)' : 'Reps',
                  ),
                ),
                TextField(
                  controller: weightController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Weight (kg)'),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, {
                  'sets': setsController.text,
                  'reps': repsController.text,
                  'weight': weightController.text,
                  'repType': isMaxReps ? 'max' : 'fixed',
                }),
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      );

      if (values == null || !mounted) return;

      final sets = int.tryParse(values['sets']!.trim());
      final repType = values['repType']!;
      final reps = repType == 'max'
          ? null
          : int.tryParse(values['reps']!.trim());
      final weight = double.tryParse(values['weight']!.trim());

      if (sets == null ||
          sets < 1 ||
          weight == null ||
          !weight.isFinite ||
          weight < 0 ||
          (repType == 'fixed' && (reps == null || reps < 1))) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Enter valid sets, reps, and weight values.'),
          ),
        );
        return;
      }

      await _patchExercise(
        exercise,
        sets: sets,
        reps: reps,
        weight: weight,
        repType: repType,
      );
    } finally {
      setsController.dispose();
      repsController.dispose();
      weightController.dispose();
    }
  }

  Future<void> _patchExercise(
    WorkoutExercise exercise, {
    int? sets,
    int? reps,
    double? weight,
    String? repType,
  }) async {
    try {
      final updatedExercise = await _workoutService.updateWorkoutExercise(
        planId: widget.planId,
        workoutId: widget.workout.id,
        workoutExerciseId: exercise.id,
        sets: sets,
        reps: reps,
        weight: weight,
        repType: repType,
      );

      if (!mounted) return;

      final index = _exercises.indexWhere((item) => item.id == exercise.id);
      if (index != -1) {
        setState(() {
          _exercises[index] = updatedExercise;
        });
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update exercise: $error')),
      );
    }
  }

  void _startWorkout() {
    if (_startedAt != null) return;

    setState(() {
      _startedAt = DateTime.now().toUtc();
      _stopwatch.start();
    });

    _displayTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _elapsed = _stopwatch.elapsed;
      });
    });
  }

  Future<void> _stopWorkout() async {
    if (_startedAt == null || _finishedAt != null || _isSavingHistory) return;

    _stopwatch.stop();
    _displayTimer?.cancel();

    final finishedAt = DateTime.now().toUtc();
    final duration = _stopwatch.elapsed;
    final session = WorkoutHistory(
      workoutPlanId: widget.planId,
      workoutDayId: widget.workout.id,
      workoutName: widget.workout.name,
      startedAt: _startedAt!,
      finishedAt: finishedAt,
      duration: duration,
      exercises: _exercises
          .map(
            (exercise) => WorkoutHistoryExercise(
              id: exercise.id,
              name: exercise.exercise.name,
              sets: exercise.sets,
              reps: exercise.reps,
              weight: exercise.weight,
              repType: exercise.repType,
            ),
          )
          .toList(),
    );

    setState(() {
      _elapsed = duration;
      _finishedAt = finishedAt;
      _isSavingHistory = true;
    });

    try {
      await _workoutService.addWorkoutHistory(session);
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Workout history saved.')));
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _finishedAt = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save workout history: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSavingHistory = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _displayTimer?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minutes = _elapsed.inMinutes;
    final seconds = _elapsed.inSeconds % 60;
    return Scaffold(
      appBar: AppBar(title: Text(widget.workout.name)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _isSavingHistory
                  ? null
                  : _startedAt == null
                  ? _startWorkout
                  : _finishedAt == null
                  ? _stopWorkout
                  : null,
              child: Text(
                _isSavingHistory
                    ? 'Saving Workout...'
                    : _startedAt == null
                    ? 'Start Workout'
                    : _finishedAt == null
                    ? 'Stop Workout'
                    : 'Workout Complete',
              ),
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Center(
              child: Text(
                '${minutes.toString().padLeft(2, '0')}:'
                '${seconds.toString().padLeft(2, '0')}',
                style: const TextStyle(fontSize: 32),
              ),
            ),

            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: [
                  for (final exercises in _exercises)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: SizedBox(
                        width: double.infinity,
                        height: exercises.sets > 3 ? 200 : 150,
                        child: Card(
                          color: const Color(0xFF51413F),
                          clipBehavior: Clip.antiAlias,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  title: Text(
                                    exercises.exercise.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Text(
                                    exercises.repType == 'max'
                                        ? '${exercises.sets} SETS X MAX REPS'
                                        : '${exercises.sets} SETS X ${exercises.reps} REPS',
                                    style: const TextStyle(
                                      color: Colors.white54,
                                      fontSize: 11,
                                    ),
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.white70,
                                    ),
                                    tooltip: 'Edit exercise',
                                    onPressed: () => _editExercise(exercises),
                                  ),
                                ),

                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  child: Column(
                                    children: List.generate(exercises.sets, (
                                      index,
                                    ) {
                                      return Row(
                                        children: [
                                          // Set number
                                          SizedBox(
                                            width: 30,
                                            child: Text(
                                              '${index + 1}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ),

                                          // Weight
                                          Expanded(
                                            child: Center(
                                              child: Text(
                                                '${exercises.weight}kg',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ),
                                          ),

                                          // Reps
                                          SizedBox(
                                            width: 55,
                                            child: Text(
                                              exercises.repType == 'max'
                                                  ? 'Max'
                                                  : '${exercises.reps}reps',
                                              textAlign: TextAlign.end,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    }),
                                  ),
                                ),
                              ],
                            ),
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
