const workoutPlans = [
  {
    id: 1,
    name: "Bulking & Strength Workout v1",
    description:
      "A beginner-friendly full-body strength program focused on building a solid foundation through essential compound exercises",
    note: [
      "Alternate between Workout A and Workout B, and progressively increase weights as you improve.",
      "If repetion type is Max, do as much as possible",
      "Rest 2-3 minutes between sets. Tempo: 1 second up, 2-3 seconds down.",
      "Warm up big lifts with 10 reps using an empty bar, 5 reps at 50%, and 5 reps at 75%.",
      "Increase weight by 2.5 kg after completing all reps with good form, except squat and deadlift which increase by 5 kg.",
      "Before each workout, do 5-10 minutes of aerobic warm-up.",
      "After each workout, do 5-10 minutes of aerobic cooldown.",
    ],
    workouts: [
      {
        id: 1,
        name: "Workout A",
        muscleGroups: ["Back", "Legs", "Chest", "Core"],
        exercises: [
          {
            id: 1,
            exercise: {
              id: "chin_ups",
              name: "Chin-ups",
            },
            sets: 1,
            reps: 1,
            weight: 0.0,
            repType: "max",
          },
          {
            id: 2,
            exercise: {
              id: "squat",
              name: "Squat",
            },
            sets: 3,
            reps: 5,
            weight: 55.0,
            repType: "fixed",
          },
          {
            id: 3,
            exercise: {
              id: "bench_press",
              name: "Bench Press",
            },
            sets: 3,
            reps: 5,
            weight: 60.0,
            repType: "fixed",
          },
          {
            id: 4,
            exercise: {
              id: "deadlift",
              name: "Deadlift",
            },
            sets: 1,
            reps: 5,
            weight: 60.0,
            repType: "fixed",
          },
          {
            id: 5,
            exercise: {
              id: "inverted_row",
              name: "Inverted Row",
            },
            sets: 3,
            reps: 12,
            weight: 8.0,
            repType: "fixed",
          },
          {
            id: 6,
            exercise: {
              id: "hanging_leg_raise",
              name: "Hanging Leg Raise",
            },
            sets: 3,
            reps: 12,
            weight: 12.0,
            repType: "fixed",
          },
        ],
      },
      {
        id: 2,
        name: "Workout B",
        muscleGroups: ["Back", "Legs", "Shoulders", "Core"],
        exercises: [
          {
            id: 1,
            exercise: {
              id: "chin_ups",
              name: "Chin-ups",
            },
            sets: 1,
            reps: 1,
            weight: 0.0,
            repType: "max",
          },
          {
            id: 2,
            exercise: {
              id: "squat",
              name: "Squat",
            },
            sets: 3,
            reps: 5,
            weight: 55.0,
            repType: "fixed",
          },
          {
            id: 3,
            exercise: {
              id: "standing_shoulder_press",
              name: "Standing Shoulder Press",
            },
            sets: 3,
            reps: 5,
            weight: 30.0,
            repType: "fixed",
          },
          {
            id: 4,
            exercise: {
              id: "pendlay_row",
              name: "Pendlay Row",
            },
            sets: 3,
            reps: 5,
            weight: 35.0,
            repType: "fixed",
          },
          {
            id: 5,
            exercise: {
              id: "bicycle_crunches",
              name: "Bicycle Crunches",
            },
            sets: 3,
            reps: 20,
            weight: 12.0,
            repType: "fixed",
          },
          {
            id: 6,
            exercise: {
              id: "chin_ups",
              name: "Chin-ups",
            },
            sets: 3,
            reps: 1,
            weight: 0.0,
            repType: "max",
          },
        ],
      },
    ],
  },
  {
    id: 2,
    name: "Bulking & Strength Workout v2",
    description:
      "A full-body strength and muscle-building program designed for lifters with some training experience.",
    note: [
      "Alternate between Workout A and Workout B, and progressively increase weights as you improve.",
      "If repetion type is Max, do as much as possible",
      "Rest 2-3 minutes between sets. Tempo: 1 second up and 2-3 seconds down.",
      "Warm-up sets for major lifts: 10 reps with an empty bar, 5 reps at 50%, and 5 reps at 75%.",
      "Increase weight by 2.5 kg after completing all sets and reps with good form, or 5 kg for squats and deadlifts. Otherwise, maintain the same weight. Allow at least one rest day between workouts.",
      "Perform 5-10 minutes of aerobic warm-up before training and 5-10 minutes of aerobic cooldown afterward.",
    ],
    workouts: [
      {
        id: 1,
        name: "Workout A",
        muscleGroups: ["Chest", "Back", "Shoulders", "Legs", "Triceps", "Core"],
        exercises: [
          {
            id: 1,
            exercise: {
              id: "chin_ups",
              name: "Chin-ups",
            },
            sets: 1,
            reps: 0,
            weight: 0.0,
            repType: "max",
          },
          {
            id: 2,
            exercise: {
              id: "squat",
              name: "Squat",
            },
            sets: 3,
            reps: 5,
            weight: 0.0,
            repType: "fixed",
          },
          {
            id: 3,
            exercise: {
              id: "bench_press",
              name: "Bench Press",
            },
            sets: 3,
            reps: 5,
            weight: 0.0,
            repType: "fixed",
          },
          {
            id: 4,
            exercise: {
              id: "pendlay_row",
              name: "Pendlay Row",
            },
            sets: 3,
            reps: 5,
            weight: 0.0,
            repType: "fixed",
          },
          {
            id: 5,
            exercise: {
              id: "dips",
              name: "Dips",
            },
            sets: 2,
            reps: 12,
            weight: 0.0,
            repType: "fixed",
          },
          {
            id: 6,
            exercise: {
              id: "ns_situps",
              name: "NS-Situps",
            },
            sets: 3,
            reps: 6,
            weight: 0.0,
            repType: "fixed",
          },
        ],
      },
      {
        id: 2,
        name: "Workout B",
        muscleGroups: ["Back", "Legs", "Shoulders", "Biceps", "Core"],
        exercises: [
          {
            id: 7,
            exercise: {
              id: "chin_ups",
              name: "Chin-ups",
            },
            sets: 1,
            reps: 0,
            weight: 0.0,
            repType: "max",
          },
          {
            id: 8,
            exercise: {
              id: "deadlift",
              name: "Deadlift",
            },
            sets: 3,
            reps: 5,
            weight: 0.0,
            repType: "fixed",
          },
          {
            id: 9,
            exercise: {
              id: "standing_shoulder_press",
              name: "Standing Shoulder Press",
            },
            sets: 3,
            reps: 5,
            weight: 0.0,
            repType: "fixed",
          },
          {
            id: 10,
            exercise: {
              id: "pull_ups",
              name: "Pull-ups",
            },
            sets: 3,
            reps: 12,
            weight: 0.0,
            repType: "fixed",
          },
          {
            id: 11,
            exercise: {
              id: "ez_bar_bicep_curl",
              name: "Bicep Curl (EZ-Bar)",
            },
            sets: 3,
            reps: 20,
            weight: 0.0,
            repType: "fixed",
          },
          {
            id: 12,
            exercise: {
              id: "russian_twist",
              name: "Russian Twist",
            },
            sets: 3,
            reps: 6,
            weight: 0.0,
            repType: "fixed",
          },
        ],
      },
    ],
  },
];

module.exports = workoutPlans;
