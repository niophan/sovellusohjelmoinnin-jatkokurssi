import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:moro/models/workout_history.dart';

import '../models/workout.dart';

class WorkoutService {
  final String baseUrl;

  WorkoutService({this.baseUrl = 'http://localhost:3000'});

  Future<List<WorkoutPlan>> getWorkoutPlans() async {
    final res = await http.get(Uri.parse('$baseUrl/workout-plans'));

    if (res.statusCode != 200) throw Exception('Failed to load workout plans');
    final List<dynamic> data = jsonDecode(res.body);

    return data
        .map((item) => WorkoutPlan.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<WorkoutPlan> addWorkoutPlan(WorkoutPlan plan) async {
    final res = await http.post(
      Uri.parse('$baseUrl/workout-plans'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(plan.toJson()),
    );

    if (res.statusCode == 201) {
      return WorkoutPlan.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to create workout plan');
  }

  Future<WorkoutPlan> updateWorkoutPlan(WorkoutPlan plan) async {
    final res = await http.put(
      Uri.parse('$baseUrl/workout-plans/${plan.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(plan.toJson()),
    );

    if (res.statusCode == 200) {
      return WorkoutPlan.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    }

    throw Exception('Failed to update workout plan');
  }

  Future<WorkoutExercise> updateWorkoutExercise({
    required int planId,
    required int workoutId,
    required int workoutExerciseId,
    int? sets,
    int? reps,
    double? weight,
    String? repType,
  }) async {
    if (sets == null && reps == null && weight == null && repType == null) {
      throw ArgumentError('Provide at least one exercise field to update');
    }

    final updates = <String, dynamic>{
      'sets': ?sets,
      'reps': ?reps,
      'weight': ?weight,
      'repType': ?repType,
    };

    final res = await http.patch(
      Uri.parse(
        '$baseUrl/workout-plans/$planId/workouts/$workoutId/'
        'exercises/$workoutExerciseId',
      ),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(updates),
    );

    if (res.statusCode == 200) {
      return WorkoutExercise.fromJson(
        jsonDecode(res.body) as Map<String, dynamic>,
      );
    }

    throw Exception('Failed to update workout exercise');
  }

  Future<void> deleteWorkoutPlan(int id) async {
    final res = await http.delete(Uri.parse('$baseUrl/workout-plans/$id'));

    if (res.statusCode != 200 && res.statusCode != 204) {
      throw Exception('Failed to delete workout plan');
    }
  }

  Future<List<WorkoutHistory>> getWorkoutHistory() async {
    final res = await http.get(Uri.parse('$baseUrl/workout-sessions'));

    if (res.statusCode != 200) {
      throw Exception('Failed to load workout sessions');
    }
    
    final List<dynamic> data = jsonDecode(res.body);

    return data
        .map((item) => WorkoutHistory.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<WorkoutHistory> addWorkoutHistory(WorkoutHistory session) async {
    final res = await http.post(
      Uri.parse('$baseUrl/workout-sessions'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(session.toJson()),
    );

    if (res.statusCode == 201) {
      return WorkoutHistory.fromJson(
        jsonDecode(res.body) as Map<String, dynamic>,
      );
    }
    throw Exception('Failed to record workout history');
  }
}
