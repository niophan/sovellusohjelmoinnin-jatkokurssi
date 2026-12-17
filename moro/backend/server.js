const express = require("express");
const cors = require("cors");
const workoutPlans = require("./data/workoutPlans");
const workoutHistory = require("./data/workoutHistory");

const app = express();

app.use(cors());
app.use(express.json());

function isWorkoutPlan(plan) {
  return (
    plan !== null &&
    typeof plan === "object" &&
    Number.isInteger(plan.id) &&
    typeof plan.name === "string" &&
    plan.name.trim().length > 0 &&
    typeof plan.description === "string" &&
    (plan.note === undefined ||
      plan.note === null ||
      (Array.isArray(plan.note) &&
        plan.note.every(
          (note) => typeof note === "string" && note.trim().length > 0,
        ))) &&
    Array.isArray(plan.workouts) &&
    plan.workouts.every(
      (workout) =>
        workout !== null &&
        typeof workout === "object" &&
        Number.isInteger(workout.id) &&
        typeof workout.name === "string" &&
        workout.name.trim().length > 0 &&
        Array.isArray(workout.muscleGroups) &&
        workout.muscleGroups.every((group) => typeof group === "string") &&
        Array.isArray(workout.exercises) &&
        workout.exercises.every(
          (entry) =>
            entry !== null &&
            typeof entry === "object" &&
            Number.isInteger(entry.id) &&
            entry.id > 0 &&
            entry.exercise !== null &&
            typeof entry.exercise === "object" &&
            typeof entry.exercise.id === "string" &&
            typeof entry.exercise.name === "string" &&
            Number.isInteger(entry.sets) &&
            entry.sets > 0 &&
            Number.isInteger(entry.reps) &&
            entry.reps > 0 &&
            typeof entry.weight === "number" &&
            Number.isFinite(entry.weight) &&
            entry.weight >= 0,
        ) &&
        new Set(workout.exercises.map((entry) => entry.id)).size ===
          workout.exercises.length,
    )
  );
}

// GET workouts
app.get("/workout-plans", (req, res) => {
  res.json(workoutPlans);
});

// POST workout
app.post("/workout-plans", (req, res) => {
  const plan = req.body;

  if (!isWorkoutPlan(plan)) {
    return res.status(400).json({
      message: "Invalid workout plan",
    });
  }

  if (workoutPlans.some((n) => n.name === plan.name)) {
    return res.status(409).json({
      message: "Workout plan already exists",
    });
  }

  workoutPlans.push(plan);

  res.status(201).json(plan);
});

// PUT workout
app.put("/workout-plans/:id", (req, res) => {
  const id = Number(req.params.id);

  const workoutPlan = workoutPlans.find((plan) => plan.id === id);

  if (!workoutPlan) {
    return res.status(404).json({
      message: "Workout plan not found",
    });
  }

  if (!isWorkoutPlan({ ...req.body, id })) {
    return res.status(400).json({
      message: "Invalid workout plan",
    });
  }

  Object.assign(workoutPlan, req.body, { id: id });

  res.json(workoutPlan);
});

// PATCH workout
app.patch(
  "/workout-plans/:planId/workouts/:workoutId/exercises/:workoutExerciseId",
  (req, res) => {
    const planId = Number(req.params.planId);
    const workoutId = Number(req.params.workoutId);
    const workoutExerciseId = Number(req.params.workoutExerciseId);

    const plan = workoutPlans.find((p) => p.id === planId);
    if (!plan) {
      return res.status(404).json({
        message: "Workout plan not found",
      });
    }

    const workout = plan.workouts.find((w) => w.id === workoutId);
    if (!workout) {
      return res.status(404).json({
        message: "Workout not found",
      });
    }

    const workoutExercise = workout.exercises.find(
      (entry) => entry.id === workoutExerciseId,
    );
    if (!workoutExercise) {
      return res.status(404).json({
        message: "Workout exercise not found",
      });
    }

    const { sets, reps, weight, repType } = req.body;

    if (
      (sets !== undefined && (!Number.isInteger(sets) || sets < 1)) ||
      (reps !== undefined && (!Number.isInteger(reps) || reps < 1)) ||
      (weight !== undefined &&
        (typeof weight !== "number" ||
          !Number.isFinite(weight) ||
          weight < 0)) ||
      (repType !== undefined && !["fixed", "max"].includes(repType))
    ) {
      return res.status(400).json({
        message: "Invalid exercise update",
      });
    }

    if (sets !== undefined) {
      workoutExercise.sets = sets;
    }

    if (reps !== undefined) {
      workoutExercise.reps = reps;
    }

    if (weight !== undefined) {
      workoutExercise.weight = weight;
    }

    if (repType !== undefined) {
      workoutExercise.repType = repType;
    }

    res.json(workoutExercise);
  },
);

// DELETE workout
app.delete("/workout-plans/:id", (req, res) => {
  const id = Number(req.params.id);

  const workoutPlan = workoutPlans.find((plan) => plan.id === id);

  if (!workoutPlan) {
    return res.status(404).json({
      message: "Workout plan not found",
    });
  }

  const index = workoutPlans.findIndex((plan) => plan.id === id);
  workoutPlans.splice(index, 1);

  res.status(204).send();
});

// GET workout history
app.get("/workout-sessions", (req, res) => {
  res.json(
    workoutHistory.map((session) => {
      const workoutPlan = workoutPlans.find(
        (plan) => plan.id === session.workoutPlanId,
      );

      return {
        ...session,
        workoutPlanName:
          session.workoutPlanName ??
          workoutPlan?.name ??
          `Workout plan #${session.workoutPlanId}`,
      };
    }),
  );
});

// Post workout history
app.post("/workout-sessions", (req, res) => {
  const {
    workoutPlanId,
    workoutDayId,
    workoutName,
    startedAt,
    finishedAt,
    exercises,
  } = req.body;

  const start = new Date(startedAt);
  const finish = new Date(finishedAt);

  if (
    !Number.isInteger(workoutPlanId) ||
    workoutPlanId < 1 ||
    !Number.isInteger(workoutDayId) ||
    workoutDayId < 1 ||
    typeof workoutName !== "string" ||
    !workoutName.trim() ||
    typeof startedAt !== "string" ||
    typeof finishedAt !== "string" ||
    !Number.isFinite(start.getTime()) ||
    !Number.isFinite(finish.getTime()) ||
    finish <= start ||
    !Array.isArray(exercises) ||
    !exercises.every(
      (exercise) =>
        exercise !== null &&
        typeof exercise === "object" &&
        Number.isInteger(exercise.id) &&
        exercise.id > 0 &&
        typeof exercise.name === "string" &&
        exercise.name.trim().length > 0 &&
        Number.isInteger(exercise.sets) &&
        exercise.sets > 0 &&
        Number.isInteger(exercise.reps) &&
        (exercise.repType === "max"
          ? exercise.reps >= 0
          : exercise.reps > 0) &&
        (exercise.repType === undefined ||
          ["fixed", "max"].includes(exercise.repType)) &&
        typeof exercise.weight === "number" &&
        Number.isFinite(exercise.weight) &&
        exercise.weight >= 0,
    )
  ) {
    return res.status(400).json({
      message: "Invalid workout session data",
    });
  }

  const workoutPlan = workoutPlans.find(
    (plan) => plan.id === workoutPlanId,
  );
  if (!workoutPlan) {
    return res.status(404).json({
      message: "Workout plan not found",
    });
  }

  const workoutDay = workoutPlan.workouts.find(
    (workout) => workout.id === workoutDayId,
  );
  if (!workoutDay) {
    return res.status(404).json({
      message: "Workout day not found",
    });
  }

  const durationSeconds = Math.floor(
    (finish.getTime() - start.getTime()) / 1000,
  );

  const newSession = {
    id:
      workoutHistory.length > 0
        ? Math.max(...workoutHistory.map((session) => session.id)) + 1
        : 1,
    workoutPlanId,
    workoutPlanName: workoutPlan.name,
    workoutDayId,
    workoutName: workoutName.trim(),
    startedAt: start.toISOString(),
    finishedAt: finish.toISOString(),
    durationSeconds,
    exercises: structuredClone(exercises),
  };

  workoutHistory.push(newSession);

  res.status(201).json(newSession);
});

app.listen(3000, () => {
  console.log("Server running on http://localhost:3000");
});
