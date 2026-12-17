class WorkoutHistory {
  final int? id;
  final int workoutPlanId;
  final String? workoutPlanName;
  final int workoutDayId;
  final String workoutName;
  final DateTime startedAt;
  final DateTime finishedAt;
  final Duration duration;
  final List<WorkoutHistoryExercise> exercises;

  WorkoutHistory({
    this.id,
    required this.workoutPlanId,
    this.workoutPlanName,
    required this.workoutDayId,
    required this.workoutName,
    required this.startedAt,
    required this.finishedAt,
    required this.duration,
    required this.exercises,
  });

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'workoutPlanId': workoutPlanId,
      if (workoutPlanName != null) 'workoutPlanName': workoutPlanName,
      'workoutDayId': workoutDayId,
      'workoutName': workoutName,
      'startedAt': startedAt.toIso8601String(),
      'finishedAt': finishedAt.toIso8601String(),
      'durationSeconds': duration.inSeconds,
      'exercises': exercises.map((exercise) => exercise.toJson()).toList(),
    };
  }

  factory WorkoutHistory.fromJson(Map<String, dynamic> json) {
    return WorkoutHistory(
      id: json['id'] as int?,
      workoutPlanId: json['workoutPlanId'] as int,
      workoutPlanName: json['workoutPlanName'] as String?,
      workoutDayId: json['workoutDayId'] as int,
      workoutName: json['workoutName'] as String,
      startedAt: DateTime.parse(json['startedAt'] as String),
      finishedAt: DateTime.parse(json['finishedAt'] as String),
      duration: Duration(seconds: (json['durationSeconds'] as num).toInt()),
      exercises: (json['exercises'] as List)
          .map(
            (exercise) => WorkoutHistoryExercise.fromJson(
              exercise as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }
}

class WorkoutHistoryExercise {
  final int id;
  final String name;
  final int sets;
  final int reps;
  final double weight;
  final String repType;

  const WorkoutHistoryExercise({
    required this.id,
    required this.name,
    required this.sets,
    required this.reps,
    required this.weight,
    this.repType = 'fixed',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sets': sets,
      'reps': reps,
      'weight': weight,
      'repType': repType,
    };
  }

  factory WorkoutHistoryExercise.fromJson(Map<String, dynamic> json) {
    return WorkoutHistoryExercise(
      id: json['id'] as int,
      name: json['name'] as String,
      sets: json['sets'] as int,
      reps: json['reps'] as int,
      weight: (json['weight'] as num).toDouble(),
      repType: json['repType'] as String? ?? 'fixed',
    );
  }
}
