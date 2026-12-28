/// An exercise in a built-in template, with exercises that can replace it.
class PresetExercise {
  final String name;
  final List<String> alternatives;

  /// Sets and reps of the regular weeks, warm-up sets included.
  final String target;

  /// The same for an easier week, which has fewer sets.
  final String easyTarget;

  const PresetExercise(this.name, {required this.alternatives, required this.target, required this.easyTarget});
}

/// A workout template that comes with the app. All names refer to built-in exercises.
class PresetTemplate {
  final String id;
  final String name;

  /// Of the same workout for an easier week: to start with, or to recover between harder ones.
  final String easyName;
  final List<PresetExercise> exercises;

  const PresetTemplate({required this.id, required this.name, required this.easyName, required this.exercises});

  String get easyId => '$id-easy';
}

const presetTemplates = <PresetTemplate>[
  PresetTemplate(
    id: 'preset-upper-strength-1',
    name: 'Upper (Strength) 1',
    easyName: 'Starting week: Upper (Strength)',
    exercises: [
      PresetExercise(
        '45° Incline Barbell Press',
        alternatives: ['45° Incline DB Press', '45° Incline Machine Press'],
        target: '5–6 sets of 6–8 reps, including 2–3 warm-up sets',
        easyTarget: '4–5 sets of 6–8 reps, including 2–3 warm-up sets',
      ),
      PresetExercise(
        'Cable Crossover Ladder',
        alternatives: ['Pec Deck', 'Bottom-Half DB Flye'],
        target: '3–4 sets of 8–10 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 8–10 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'Wide-Grip Pull-Up',
        alternatives: ['Wide-Grip Lat Pulldown', 'Dual-Handle Lat Pulldown'],
        target: '4–5 sets of 8–10 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 8–10 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'High-Cable Lateral Raise',
        alternatives: ['High-Cable Cuffed Lateral Raise', 'Lean-In DB Lateral Raise'],
        target: '3–4 sets of 8–10 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 8–10 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'Pendlay Deficit Row',
        alternatives: ['Smith Machine Row', 'Single-Arm DB Row'],
        target: '3–4 sets of 6–8 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 6–8 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'Overhead Cable Triceps Extension (Bar)',
        alternatives: ['Overhead Cable Triceps Extension (Rope)', 'DB Skull Crusher'],
        target: '3 sets of 8–10 reps, including 1 warm-up set',
        easyTarget: '3 sets of 8–10 reps, including 1 warm-up set',
      ),
      PresetExercise(
        'Bayesian Cable Curl',
        alternatives: ['Seated Super-Bayesian High Cable Curl', 'Incline DB Stretch Curl'],
        target: '3 sets of 8–10 reps, including 1 warm-up set',
        easyTarget: '3 sets of 8–10 reps, including 1 warm-up set',
      ),
    ],
  ),
  PresetTemplate(
    id: 'preset-lower-strength-1',
    name: 'Lower (Strength) 1',
    easyName: 'Starting week: Lower (Strength)',
    exercises: [
      PresetExercise(
        'Lying Leg Curl',
        alternatives: ['Seated Leg Curl', 'Nordic Ham Curl'],
        target: '4 sets of 8–10 reps, including 2 warm-up sets',
        easyTarget: '4 sets of 8–10 reps, including 2 warm-up sets',
      ),
      PresetExercise(
        'Smith Machine Squat',
        alternatives: ['DB Bulgarian Split Squat', 'High-Bar Back Squat'],
        target: '5–7 sets of 6–8 reps, including 2–4 warm-up sets',
        easyTarget: '4–6 sets of 6–8 reps, including 2–4 warm-up sets',
      ),
      PresetExercise(
        'Barbell RDL',
        alternatives: ['DB RDL', 'Snatch-Grip RDL'],
        target: '5–7 sets of 6–8 reps, including 2–4 warm-up sets',
        easyTarget: '4–6 sets of 6–8 reps, including 2–4 warm-up sets',
      ),
      PresetExercise(
        'Leg Extension',
        alternatives: ['Reverse Nordic', 'Sissy Squat'],
        target: '3–4 sets of 8–10 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 8–10 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'Standing Calf Raise',
        alternatives: ['Seated Calf Raise', 'Leg Press Calf Press'],
        target: '3–4 sets of 6–8 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 6–8 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'Cable Crunch',
        alternatives: ['Decline Weighted Crunch', 'Machine Crunch'],
        target: '3 sets of 8–10 reps, including 1 warm-up set',
        easyTarget: '3 sets of 8–10 reps, including 1 warm-up set',
      ),
    ],
  ),
  PresetTemplate(
    id: 'preset-pull-hypertrophy-1',
    name: 'Pull (Hypertrophy) 1',
    easyName: 'Starting week: Pull (Hypertrophy)',
    exercises: [
      PresetExercise(
        'Neutral-Grip Lat Pulldown',
        alternatives: ['Neutral-Grip Pull-Up', 'Dual-Handle Lat Pulldown'],
        target: '4–5 sets of 8–10 reps, including 2–3 warm-up sets',
        easyTarget: '4–5 sets of 8–10 reps, including 2–3 warm-up sets',
      ),
      PresetExercise(
        'Chest-Supported Machine Row',
        alternatives: ['Chest-Supported T-Bar Row', 'Incline Chest-Supported DB Row'],
        target: '5–6 sets of 8–10 reps, including 2–3 warm-up sets',
        easyTarget: '4–5 sets of 8–10 reps, including 2–3 warm-up sets',
      ),
      PresetExercise(
        'Neutral-Grip Seated Cable Row',
        alternatives: ['Helms Row', 'Meadows Row'],
        target: '3–4 sets of 10–12 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 10–12 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        '1-Arm 45° Cable Rear Delt Flye',
        alternatives: ['Rope Face Pull', 'Reverse Pec Deck'],
        target: '3–4 sets of 10–12 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 10–12 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'Machine Shrug',
        alternatives: ['Cable Paused Shrug-In', 'DB Shrug'],
        target: '4–5 sets of 10–12 reps, including 2–3 warm-up sets',
        easyTarget: '4–5 sets of 10–12 reps, including 2–3 warm-up sets',
      ),
      PresetExercise(
        'EZ-Bar Cable Curl',
        alternatives: ['EZ-Bar Curl', 'DB Curl'],
        target: '3 sets of 10–12 reps, including 1 warm-up set',
        easyTarget: '3 sets of 10–12 reps, including 1 warm-up set',
      ),
      PresetExercise(
        'Machine Preacher Curl',
        alternatives: ['EZ-Bar Preacher Curl', 'DB Preacher Curl'],
        target: '2 sets of 12–15 reps, including 1 warm-up set',
        easyTarget: '2 sets of 12–15 reps, including 1 warm-up set',
      ),
    ],
  ),
  PresetTemplate(
    id: 'preset-push-hypertrophy-1',
    name: 'Push (Hypertrophy) 1',
    easyName: 'Starting week: Push (Hypertrophy)',
    exercises: [
      PresetExercise(
        'Barbell Bench Press',
        alternatives: ['Machine Chest Press', 'DB Bench Press'],
        target: '5–7 sets of 8–10 reps, including 2–4 warm-up sets',
        easyTarget: '4–6 sets of 8–10 reps, including 2–4 warm-up sets',
      ),
      PresetExercise(
        'Machine Shoulder Press',
        alternatives: ['Cable Shoulder Press', 'Seated DB Shoulder Press'],
        target: '4–5 sets of 8–10 reps, including 2–3 warm-up sets',
        easyTarget: '4–5 sets of 8–10 reps, including 2–3 warm-up sets',
      ),
      PresetExercise(
        'Bottom-Half DB Flye',
        alternatives: ['Bottom-Half Seated Cable Flye', 'Low-to-High Cable Crossover'],
        target: '3–4 sets of 10–12 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 10–12 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'High-Cable Lateral Raise',
        alternatives: ['High-Cable Cuffed Lateral Raise', 'Lean-In DB Lateral Raise'],
        target: '3 sets of 10–12 reps, including 1 warm-up set',
        easyTarget: '3 sets of 10–12 reps, including 1 warm-up set',
      ),
      PresetExercise(
        'Overhead Cable Triceps Extension (Bar)',
        alternatives: ['Overhead Cable Triceps Extension (Rope)', 'DB Skull Crusher'],
        target: '3 sets of 10–12 reps, including 1 warm-up set',
        easyTarget: '3 sets of 10–12 reps, including 1 warm-up set',
      ),
      PresetExercise(
        'Cable Triceps Kickback',
        alternatives: ['DB Triceps Kickback', 'Bench Dip'],
        target: '2 sets of 12–15 reps, including 1 warm-up set',
        easyTarget: '2 sets of 12–15 reps, including 1 warm-up set',
      ),
      PresetExercise(
        'Roman Chair Leg Raise',
        alternatives: ['Hanging Leg Raise', 'Modified Candlestick'],
        target: '3–4 sets of 10–20 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 10–20 reps, including 1–2 warm-up sets',
      ),
    ],
  ),
  PresetTemplate(
    id: 'preset-legs-hypertrophy-1',
    name: 'Legs (Hypertrophy) 1',
    easyName: 'Starting week: Legs (Hypertrophy)',
    exercises: [
      PresetExercise(
        'Leg Press',
        alternatives: ['Smith Machine Static Lunge', 'DB Walking Lunge'],
        target: '5–7 sets of 8–10 reps, including 2–4 warm-up sets',
        easyTarget: '4–6 sets of 8–10 reps, including 2–4 warm-up sets',
      ),
      PresetExercise(
        'Seated Leg Curl',
        alternatives: ['Lying Leg Curl', 'Nordic Ham Curl'],
        target: '3–4 sets of 10–12 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 10–12 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'DB Bulgarian Split Squat',
        alternatives: ['DB Step-Up', 'Goblet Squat'],
        target: '4–5 sets of 8–10 reps, including 2–3 warm-up sets',
        easyTarget: '4–5 sets of 8–10 reps, including 2–3 warm-up sets',
      ),
      PresetExercise(
        'Leg Extension',
        alternatives: ['Reverse Nordic', 'Sissy Squat'],
        target: '3–4 sets of 10–12 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 10–12 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'Machine Hip Adduction',
        alternatives: ['Cable Hip Adduction', 'Copenhagen Hip Adduction'],
        target: '3–4 sets of 10–12 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 10–12 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'Machine Hip Abduction',
        alternatives: ['Cable Hip Abduction', 'Lateral Band Walk'],
        target: '3–4 sets of 10–12 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 10–12 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'Standing Calf Raise',
        alternatives: ['Seated Calf Raise', 'Leg Press Calf Press'],
        target: '3–4 sets of 10–12 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 10–12 reps, including 1–2 warm-up sets',
      ),
    ],
  ),
  PresetTemplate(
    id: 'preset-upper-strength-2',
    name: 'Upper (Strength) 2',
    easyName: 'Deload: Upper (Strength)',
    exercises: [
      PresetExercise(
        '45° Incline DB Press',
        alternatives: ['45° Incline Barbell Press', '45° Incline Machine Press'],
        target: '5–7 sets of 8–10 reps, including 2–3 warm-up sets',
        easyTarget: '4–5 sets of 8–10 reps, including 2–3 warm-up sets',
      ),
      PresetExercise(
        'Pec Deck',
        alternatives: ['Cable Crossover Ladder', 'Bottom-Half DB Flye'],
        target: '4–5 sets of 10–12 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 10–12 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'Dual-Handle Lat Pulldown',
        alternatives: ['Wide-Grip Lat Pulldown', 'Wide-Grip Pull-Up'],
        target: '4–5 sets of 10–12 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 10–12 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'High-Cable Lateral Raise',
        alternatives: ['High-Cable Cuffed Lateral Raise', 'Lean-In DB Lateral Raise'],
        target: '3–5 sets of 10–12 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 10–12 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'Smith Machine Row',
        alternatives: ['Pendlay Deficit Row', 'Single-Arm DB Row'],
        target: '4–5 sets of 8–10 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 8–10 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'Overhead Cable Triceps Extension (Bar)',
        alternatives: ['Overhead Cable Triceps Extension (Rope)', 'DB Skull Crusher'],
        target: '3–4 sets of 10–12 reps, including 1 warm-up set',
        easyTarget: '3 sets of 10–12 reps, including 1 warm-up set',
      ),
      PresetExercise(
        'Bayesian Cable Curl',
        alternatives: ['Seated Super-Bayesian High Cable Curl', 'Incline DB Stretch Curl'],
        target: '3–4 sets of 10–12 reps, including 1 warm-up set',
        easyTarget: '3 sets of 10–12 reps, including 1 warm-up set',
      ),
    ],
  ),
  PresetTemplate(
    id: 'preset-lower-strength-2',
    name: 'Lower (Strength) 2',
    easyName: 'Deload: Lower (Strength)',
    exercises: [
      PresetExercise(
        'Lying Leg Curl',
        alternatives: ['Seated Leg Curl', 'Nordic Ham Curl'],
        target: '4–5 sets of 10–12 reps, including 2 warm-up sets',
        easyTarget: '4 sets of 10–12 reps, including 2 warm-up sets',
      ),
      PresetExercise(
        'Smith Machine Static Lunge w/ Elevated Front Foot',
        alternatives: ['DB Bulgarian Split Squat', 'High-Bar Back Squat'],
        target: '5–7 sets of 8–10 reps, including 2–4 warm-up sets',
        easyTarget: '4–6 sets of 8–10 reps, including 2–4 warm-up sets',
      ),
      PresetExercise(
        '45° Hyperextension',
        alternatives: ['Glute-Ham Raise', 'Cable Pull-Through'],
        target: '5–8 sets of 8–10 reps, including 2–4 warm-up sets',
        easyTarget: '4–6 sets of 8–10 reps, including 2–4 warm-up sets',
      ),
      PresetExercise(
        'Leg Extension',
        alternatives: ['Reverse Nordic', 'Sissy Squat'],
        target: '4–5 sets of 10–12 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 10–12 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'Leg Press Calf Press',
        alternatives: ['Seated Calf Raise', 'Standing Calf Raise'],
        target: '4–6 sets of 8–10 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 8–10 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'Machine Crunch',
        alternatives: ['Decline Weighted Crunch', 'Cable Crunch'],
        target: '3–4 sets of 10–12 reps, including 1 warm-up set',
        easyTarget: '3 sets of 10–12 reps, including 1 warm-up set',
      ),
    ],
  ),
  PresetTemplate(
    id: 'preset-pull-hypertrophy-2',
    name: 'Pull (Hypertrophy) 2',
    easyName: 'Deload: Pull (Hypertrophy)',
    exercises: [
      PresetExercise(
        'Lean-Back Lat Pulldown',
        alternatives: ['Lean-Back Machine Pulldown', 'Pull-Up'],
        target: '5–6 sets of 10–12 reps, including 2–3 warm-up sets',
        easyTarget: '4–5 sets of 10–12 reps, including 2–3 warm-up sets',
      ),
      PresetExercise(
        'Chest-Supported T-Bar Row',
        alternatives: ['Chest-Supported Machine Row', 'Incline Chest-Supported DB Row'],
        target: '5–7 sets of 10–12 reps, including 2–3 warm-up sets',
        easyTarget: '4–5 sets of 10–12 reps, including 2–3 warm-up sets',
      ),
      PresetExercise(
        'Dual-Handle Elbows-Out Cable Row',
        alternatives: ['Arm-Out Single-Arm DB Row', 'Meadows Row'],
        target: '3–5 sets of 12–15 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 12–15 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        '1-Arm 45° Cable Rear Delt Flye',
        alternatives: ['Rope Face Pull', 'Reverse Pec Deck'],
        target: '4–5 sets of 12–15 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 12–15 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'Cable Paused Shrug-In',
        alternatives: ['Machine Shrug', 'DB Shrug'],
        target: '4–6 sets of 12–15 reps, including 2–3 warm-up sets',
        easyTarget: '4–5 sets of 12–15 reps, including 2–3 warm-up sets',
      ),
      PresetExercise(
        'Cable Rope Hammer Curl',
        alternatives: ['DB Hammer Curl', 'Hammer Preacher Curl'],
        target: '4 sets of 12–15 reps, including 1 warm-up set',
        easyTarget: '3 sets of 12–15 reps, including 1 warm-up set',
      ),
      PresetExercise(
        'DB Concentration Curl',
        alternatives: ['Concentration Cable Curl', 'DB Preacher Curl'],
        target: '3–4 sets of 15–20 reps, including 1 warm-up set',
        easyTarget: '2 sets of 15–20 reps, including 1 warm-up set',
      ),
    ],
  ),
  PresetTemplate(
    id: 'preset-push-hypertrophy-2',
    name: 'Push (Hypertrophy) 2',
    easyName: 'Deload: Push (Hypertrophy)',
    exercises: [
      PresetExercise(
        'Machine Chest Press',
        alternatives: ['Barbell Bench Press', 'DB Bench Press'],
        target: '5–8 sets of 10–12 reps, including 2–4 warm-up sets',
        easyTarget: '4–6 sets of 10–12 reps, including 2–4 warm-up sets',
      ),
      PresetExercise(
        'Seated DB Shoulder Press',
        alternatives: ['Cable Shoulder Press', 'Machine Shoulder Press'],
        target: '5–6 sets of 10–12 reps, including 2–3 warm-up sets',
        easyTarget: '4–5 sets of 10–12 reps, including 2–3 warm-up sets',
      ),
      PresetExercise(
        'Bottom-Half Seated Cable Flye',
        alternatives: ['Bottom-Half DB Flye', 'Low-to-High Cable Crossover'],
        target: '3–5 sets of 12–15 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 12–15 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'High-Cable Lateral Raise',
        alternatives: ['High-Cable Cuffed Lateral Raise', 'Lean-In DB Lateral Raise'],
        target: '3–4 sets of 12–15 reps, including 1 warm-up set',
        easyTarget: '3 sets of 12–15 reps, including 1 warm-up set',
      ),
      PresetExercise(
        'EZ-Bar Skull Crusher',
        alternatives: ['DB Skull Crusher', 'Katana Triceps Extension'],
        target: '4 sets of 12–15 reps, including 1 warm-up set',
        easyTarget: '3 sets of 12–15 reps, including 1 warm-up set',
      ),
      PresetExercise(
        'Triceps Pressdown (Bar)',
        alternatives: ['Triceps Pressdown (Rope)', 'DB Triceps Kickback'],
        target: '3–4 sets of 15–20 reps, including 1 warm-up set',
        easyTarget: '2 sets of 15–20 reps, including 1 warm-up set',
      ),
      PresetExercise(
        'Ab Wheel Rollout',
        alternatives: ['Swiss Ball Rollout', 'Long-Lever Plank'],
        target: '3–5 sets of 12–15 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 12–15 reps, including 1–2 warm-up sets',
      ),
    ],
  ),
  PresetTemplate(
    id: 'preset-legs-hypertrophy-2',
    name: 'Legs (Hypertrophy) 2',
    easyName: 'Deload: Legs (Hypertrophy)',
    exercises: [
      PresetExercise(
        'Hack Squat',
        alternatives: ['Leg Press', 'DB Walking Lunge'],
        target: '5–8 sets of 10–12 reps, including 2–4 warm-up sets',
        easyTarget: '4–6 sets of 10–12 reps, including 2–4 warm-up sets',
      ),
      PresetExercise(
        'Seated Leg Curl',
        alternatives: ['Lying Leg Curl', 'Nordic Ham Curl'],
        target: '4–6 sets of 12–15 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 12–15 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'Walking Lunge',
        alternatives: ['Smith Machine Static Lunge', 'DB Static Lunge'],
        target: '4–5 sets of 10–12 reps, including 2–3 warm-up sets',
        easyTarget: '4–5 sets of 10–12 reps, including 2–3 warm-up sets',
      ),
      PresetExercise(
        'Leg Extension',
        alternatives: ['Reverse Nordic', 'Sissy Squat'],
        target: '3–5 sets of 12–15 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 12–15 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'Machine Hip Adduction',
        alternatives: ['Cable Hip Adduction', 'Copenhagen Hip Adduction'],
        target: '3–5 sets of 12–15 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 12–15 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'Machine Hip Abduction',
        alternatives: ['Cable Hip Abduction', 'Lateral Band Walk'],
        target: '3–5 sets of 12–15 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 12–15 reps, including 1–2 warm-up sets',
      ),
      PresetExercise(
        'Standing Calf Raise',
        alternatives: ['Seated Calf Raise', 'Leg Press Calf Press'],
        target: '3–5 sets of 12–15 reps, including 1–2 warm-up sets',
        easyTarget: '3–4 sets of 12–15 reps, including 1–2 warm-up sets',
      ),
    ],
  ),
];
