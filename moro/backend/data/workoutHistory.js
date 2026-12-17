const workoutHistory = [
  {
    id: 1,
    workoutPlanId: 1,
    workoutDayId: 1,
    workoutName: "Workout A",
    startedAt: "2026-12-16T14:00:00.000Z",
    finishedAt: "2026-12-16T14:45:00.000Z",
    durationSeconds: 2700,
    exercises: [
      {
        id: 1,
        name: "Bench Press",
        sets: 3,
        reps: 10,
        weight: 60,
        repType: "fixed",
      },
      {
        id: 2,
        name: "Squat",
        sets: 3,
        reps: 12,
        weight: 80,
        repType: "fixed",
      },
    ],
  },
];

module.exports = workoutHistory;
