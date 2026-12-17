import 'package:material_ui/material_ui.dart';

import '../../models/workout.dart';
import '../../services/workout_service.dart';
import 'workout_details_screen.dart';
import 'workout_plan_form_screen.dart';

class SessionsScreen extends StatefulWidget {
  const SessionsScreen({super.key});

  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  final List<WorkoutPlan> _workoutPlans = [];
  final _workoutService = WorkoutService();
  final _searchController = TextEditingController();
  String _searchQuery = '';
  int _nextWorkoutId = 1;
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _fetchWorkoutPlans();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
    });
  }

  Future<void> _fetchWorkoutPlans() async {
    try {
      final plans = await _workoutService.getWorkoutPlans();
      if (!mounted) return;

      setState(() {
        _workoutPlans
          ..clear()
          ..addAll(plans);
        _nextWorkoutId =
            plans.fold<int>(0, (highestId, plan) {
              return plan.id > highestId ? plan.id : highestId;
            }) +1;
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

  void _retryFetchingWorkoutPlans() {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    _fetchWorkoutPlans();
  }

  Future<void> _addWorkoutPlan() async {
    final plan = await Navigator.push<WorkoutPlan>(
      context,
      MaterialPageRoute(
        builder: (_) => WorkoutPlanFormScreen(planId: _nextWorkoutId),
      ),
    );

    if (!mounted || plan == null) return;

    try {
      final savedPlan = await _workoutService.addWorkoutPlan(plan);
      setState(() {
        _workoutPlans.add(savedPlan);
        _nextWorkoutId++;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not add workout plan: $error')),
      );
    }
  }

  Future<void> _deleteWorkoutPlan(WorkoutPlan plan) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete workout plan?'),
        content: Text('Are you sure you want to delete "${plan.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;

    try {
      await _workoutService.deleteWorkoutPlan(plan.id);
      if (!mounted) return;
      setState(() {
        _workoutPlans.removeWhere((workoutPlan) => workoutPlan.id == plan.id);
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete workout plan: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchQuery.trim().toLowerCase();
    final matchingWorkouts = _workoutPlans
        .where((plan) => plan.name.toLowerCase().contains(query))
        .toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _addWorkoutPlan,
        tooltip: 'Add workout plan',
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Workouts',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search plans',
                prefixIcon: Icon(Icons.search),
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSearch,
                        tooltip: 'Empty search',
                      ),
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
            ),
            const SizedBox(height: 24),
            Text(
              'General Plans',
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
                            'Could not load workout plans: $_loadError',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: _retryFetchingWorkoutPlans,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    )
                  : matchingWorkouts.isEmpty
                  ? Center(
                      child: Text(
                        _workoutPlans.isEmpty
                            ? 'Tap + to add your first workout'
                            : 'No workouts match your search',
                      ),
                    )
                  : ListView.builder(
                      itemCount: matchingWorkouts.length,
                      itemBuilder: (context, index) {
                        final workoutPlan = matchingWorkouts[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: SizedBox(
                            width: double.infinity,
                            height: 100,
                            child: Card(
                              color: const Color(0xFF51413F),
                              clipBehavior: Clip.antiAlias,
                              child: ListTile(
                                leading: CircleAvatar(
                                  radius: 30,
                                  backgroundColor: const Color (0xFFC65A28),
                                  child: Icon(Icons.track_changes, size: 40),
                                ),
                                title: 
                                  Text(
                                    workoutPlan.name,
                                    style: const TextStyle(
                                      color: Colors.white                        )
                                  ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (workoutPlan.description.isNotEmpty)
                                      Text(
                                        workoutPlan.description,
                                        style: TextStyle(
                                          color: Colors.white.withValues(alpha: 0.7),                      )
                                      ),
                                  ],
                                ),
                                isThreeLine: true,
                                trailing: IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,     
                                    color: Colors.white70,
                                  ),
                                  tooltip: 'Delete workout plan',
                                  onPressed: () =>
                                      _deleteWorkoutPlan(workoutPlan),
                                ),
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => WorkoutDetailsScreen(
                                      workoutPlan: workoutPlan,
                                    ),
                                  ),
                                ),
                              ),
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
