class WorkoutPlan {
  final int id;
  final String name;
  final String description;
  final List<String>? note;
  final List<WorkoutDay> workouts;

  WorkoutPlan({
    required this.id,
    required this.name,
    required this.description,
    this.note,
    required this.workouts,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'note': note,
      'workouts': workouts.map((w) => w.toJson()).toList(),
    };
  }

  factory WorkoutPlan.fromJson(Map<String, dynamic> json) {
    final noteValue = json['note'];
    final List<String>? note;
    if (noteValue is List) {
      note = noteValue
          .whereType<String>()
          .map((value) => value.trim())
          .where((value) => value.isNotEmpty)
          .toList();
    } else if (noteValue is String && noteValue.trim().isNotEmpty) {
      note = [noteValue.trim()];
    } else {
      note = null;
    }

    return WorkoutPlan(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String,
      note: note,
      workouts: (json['workouts'] as List)
          .map((w) => WorkoutDay.fromJson(w as Map<String, dynamic>))
          .toList(),
    );
  }
}

class WorkoutDay {
  final int id;
  final String name;
  final List<String> muscleGroups;
  final List<WorkoutExercise> exercises;

  WorkoutDay({
    required this.id,
    required this.name,
    required this.muscleGroups,
    required this.exercises,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'muscleGroups': muscleGroups,
      'exercises': exercises.map((e) => e.toJson()).toList(),
    };
  }

  factory WorkoutDay.fromJson(Map<String, dynamic> json) {
    return WorkoutDay(
      id: json['id'] as int,
      name: json['name'] as String,
      muscleGroups: List<String>.from(json['muscleGroups'] as List),
      exercises: (json['exercises'] as List)
          .map((e) => WorkoutExercise.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class WorkoutExercise {
  final int id;
  final Exercise exercise;
  final int sets;
  final int reps;
  final double weight;
  final String repType;

  WorkoutExercise({
    required this.id,
    required this.exercise,
    required this.sets,
    required this.reps,
    required this.weight,
    this.repType = 'fixed',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'exercise': exercise.toJson(),
      'sets': sets,
      'reps': reps,
      'weight': weight,
      'repType': repType,
    };
  }

  factory WorkoutExercise.fromJson(Map<String, dynamic> json) {
    return WorkoutExercise(
      id: json['id'] as int,
      exercise: Exercise.fromJson(json['exercise'] as Map<String, dynamic>),
      sets: json['sets'] as int,
      reps: json['reps'] as int,
      weight: (json['weight'] as num).toDouble(),
      repType: json['repType'] as String? ?? 'fixed',
    );
  }
}

class Exercise {
  final String id;
  final String name;

  Exercise({required this.id, required this.name});

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name};
  }

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(id: json['id'] as String, name: json['name'] as String);
  }
}
