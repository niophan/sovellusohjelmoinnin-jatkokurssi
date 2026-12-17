import 'package:material_ui/material_ui.dart';

import '../../models/workout_history.dart';
import '../../services/workout_service.dart';
import '../../utils/helper_functions.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => HistoryScreenState();
}

class HistoryScreenState extends State<HistoryScreen> {
  final List<WorkoutHistory> _workoutHistory = [];
  final _workoutService = WorkoutService();
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _fetchWorkoutHistory();
  }

  Future<void> _fetchWorkoutHistory() async {
    try {
      final sessions = await _workoutService.getWorkoutHistory();
      if (!mounted) return;

      sessions.sort((a, b) => b.startedAt.compareTo(a.startedAt));
      setState(() {
        _workoutHistory
          ..clear()
          ..addAll(sessions);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _retryFetchingWorkoutHistory() {
    refresh();
  }

  Future<void> refresh() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    await _fetchWorkoutHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Progress',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              'Workout History',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _loadError != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Could not load workout history: $_loadError',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: _retryFetchingWorkoutHistory,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    )
                  : _workoutHistory.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.history,
                            size: 48,
                            color: Theme.of(context).colorScheme.outline,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No workout sessions yet',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Completed workouts will show up here.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _workoutHistory.length,
                      itemBuilder: (context, index) {
                        final session = _workoutHistory[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Card(
                            color: const Color(0xFF51413F),
                            clipBehavior: Clip.antiAlias,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: ExpansionTile(
                              iconColor: Colors.white70,
                              collapsedIconColor: Colors.white70,
                              tilePadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              childrenPadding: const EdgeInsets.fromLTRB(
                                16,
                                0,
                                16,
                                16,
                              ),
                              leading: const CircleAvatar(
                                radius: 26,
                                backgroundColor: Color(0xFFC65A28),
                                child: Icon(
                                  Icons.fitness_center,
                                  color: Colors.white,
                                ),
                              ),
                              title: Text(
                                session.workoutName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Plan: ${session.workoutPlanName ?? 'Workout plan #${session.workoutPlanId}'}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Color(0xFFC65A28),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      formatDateTime(session.startedAt),
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.72,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        buildMetric(
                                          Icons.timer_outlined,
                                          formatDuration(session.duration),
                                        ),
                                        buildMetric(
                                          Icons.fitness_center,
                                          '${session.exercises.length} exercises',
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              children: [
                                const Divider(color: Colors.white70),
                                if (session.exercises.isEmpty)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    child: Text(
                                      'No exercises recorded.',
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.72,
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  for (final exercise in session.exercises)
                                    buildExerciseRow(exercise),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
