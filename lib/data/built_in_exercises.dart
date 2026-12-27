import 'package:jim_bro/models/exercise_info.dart';

/// The exercises that come with the app, sorted by muscle group.
const builtInExercises = <ExerciseInfo>[
  ExerciseInfo(
    id: 'lib-45-incline-barbell-press',
    name: '45° Incline Barbell Press',
    muscle: 'Chest',
    area: 'Upper chest',
    equipment: Equipment.barbell,
    description:
        'Lie on a bench set to about 45 degrees, lower the bar to your upper chest and press it back up. Keep your shoulder blades pulled back the whole time.',
    videoUrl: 'https://tinyurl.com/2b92rtev',
  ),
  ExerciseInfo(
    id: 'lib-45-incline-db-press',
    name: '45° Incline DB Press',
    muscle: 'Chest',
    area: 'Upper chest',
    equipment: Equipment.dumbbells,
    description:
        'Press two dumbbells from the sides of your upper chest on a bench set to about 45 degrees. Each arm works on its own, which helps to even out strength differences.',
    videoUrl: 'https://tinyurl.com/24aayt32',
  ),
  ExerciseInfo(
    id: 'lib-45-incline-machine-press',
    name: '45° Incline Machine Press',
    muscle: 'Chest',
    area: 'Upper chest',
    equipment: Equipment.machine,
    description:
        'An incline press on a fixed path, so balance is not a limit. Adjust the seat until the handles line up with your upper chest.',
    videoUrl: 'https://tinyurl.com/22jdyejn',
  ),
  ExerciseInfo(
    id: 'lib-cable-crossover-ladder',
    name: 'Cable Crossover Ladder',
    muscle: 'Chest',
    area: 'Whole chest',
    equipment: Equipment.cable,
    description:
        'Cable flyes done at different pulley heights from set to set, so every part of the chest gets its turn. Keep a slight bend in your elbows and hug the handles together.',
    videoUrl: 'https://tinyurl.com/22uhszza',
  ),
  ExerciseInfo(
    id: 'lib-pec-deck',
    name: 'Pec Deck',
    muscle: 'Chest',
    area: 'Whole chest',
    equipment: Equipment.machine,
    description:
        'Sit tall with your back against the pad and bring the handles together in a wide arc. Let them travel back slowly until your chest is stretched.',
    videoUrl: 'https://tinyurl.com/2634o4uk',
  ),
  ExerciseInfo(
    id: 'lib-bottom-half-db-flye',
    name: 'Bottom-Half DB Flye',
    muscle: 'Chest',
    area: 'Whole chest',
    equipment: Equipment.dumbbells,
    description:
        'A dumbbell flye that stays in the lower half of the movement, where the chest is stretched. Open your arms wide, come up halfway and go back down.',
    videoUrl: 'https://tinyurl.com/27e6b25e',
  ),
  ExerciseInfo(
    id: 'lib-bottom-half-seated-cable-flye',
    name: 'Bottom-Half Seated Cable Flye',
    muscle: 'Chest',
    area: 'Whole chest',
    equipment: Equipment.cable,
    description:
        'A seated cable flye using only the stretched half of the movement. Stop halfway in and let the cables pull your arms back under control.',
    videoUrl: 'https://tinyurl.com/246st2g6',
  ),
  ExerciseInfo(
    id: 'lib-low-to-high-cable-crossover',
    name: 'Low-to-High Cable Crossover',
    muscle: 'Chest',
    area: 'Upper chest',
    equipment: Equipment.cable,
    description:
        'Start with the pulleys low and sweep the handles up and together to about eye level. The upward path puts the work on the upper chest.',
    videoUrl: 'https://tinyurl.com/2689gbre',
  ),
  ExerciseInfo(
    id: 'lib-barbell-bench-press',
    name: 'Barbell Bench Press',
    muscle: 'Chest',
    area: 'Whole chest',
    equipment: Equipment.barbell,
    description:
        'Lower the bar to your mid chest and press it up over your shoulders. Plant your feet, squeeze your shoulder blades together and use a spotter or safety bars on heavy sets.',
    videoUrl: 'https://tinyurl.com/25dadbdq',
  ),
  ExerciseInfo(
    id: 'lib-machine-chest-press',
    name: 'Machine Chest Press',
    muscle: 'Chest',
    area: 'Whole chest',
    equipment: Equipment.machine,
    description:
        'A seated press on a fixed path that is easy to push hard safely. Set the seat so the handles are level with the middle of your chest.',
    videoUrl: 'https://tinyurl.com/2xhwe58f',
  ),
  ExerciseInfo(
    id: 'lib-db-bench-press',
    name: 'DB Bench Press',
    muscle: 'Chest',
    area: 'Whole chest',
    equipment: Equipment.dumbbells,
    description:
        'A flat press with dumbbells, which lets your hands move a little lower than with a bar. Keep your wrists stacked over your elbows.',
    videoUrl: 'https://tinyurl.com/24n5fdbk',
  ),
  ExerciseInfo(
    id: 'lib-high-cable-lateral-raise',
    name: 'High-Cable Lateral Raise',
    muscle: 'Shoulders',
    area: 'Side delts',
    equipment: Equipment.cable,
    description:
        'Raise your arm out to the side against a cable set around hand height. Lead with the elbow and stop at about shoulder level.',
    videoUrl: 'https://tinyurl.com/25b96qzg',
  ),
  ExerciseInfo(
    id: 'lib-high-cable-cuffed-lateral-raise',
    name: 'High-Cable Cuffed Lateral Raise',
    muscle: 'Shoulders',
    area: 'Side delts',
    equipment: Equipment.cable,
    description:
        'A cable lateral raise with a cuff around the wrist, so grip strength plays no part. Move from the shoulder and keep the arm nearly straight.',
    videoUrl: 'https://tinyurl.com/2b66blem',
  ),
  ExerciseInfo(
    id: 'lib-lean-in-db-lateral-raise',
    name: 'Lean-In DB Lateral Raise',
    muscle: 'Shoulders',
    area: 'Side delts',
    equipment: Equipment.dumbbells,
    description:
        'Lean sideways towards a support and raise a dumbbell with the outer arm. The angle changes where in the movement the side delt works hardest.',
    videoUrl: 'https://tinyurl.com/2d5bmvtc',
  ),
  ExerciseInfo(
    id: 'lib-machine-shoulder-press',
    name: 'Machine Shoulder Press',
    muscle: 'Shoulders',
    area: 'Front delts',
    equipment: Equipment.machine,
    description:
        'Press the handles overhead on a fixed path with your back against the pad. Lower until your elbows are well bent before pressing again.',
    videoUrl: 'https://tinyurl.com/26msg9cu',
  ),
  ExerciseInfo(
    id: 'lib-cable-shoulder-press',
    name: 'Cable Shoulder Press',
    muscle: 'Shoulders',
    area: 'Front delts',
    equipment: Equipment.cable,
    description:
        'An overhead press against cables, which keeps the tension even from bottom to top. Brace your midsection so your lower back doesn\'t arch.',
    videoUrl: 'https://tinyurl.com/2ygcmw8w',
  ),
  ExerciseInfo(
    id: 'lib-seated-db-shoulder-press',
    name: 'Seated DB Shoulder Press',
    muscle: 'Shoulders',
    area: 'Front delts',
    equipment: Equipment.dumbbells,
    description:
        'Sit on an upright bench and press two dumbbells from shoulder height to overhead. Keep your ribs down and your forearms vertical.',
    videoUrl: 'https://tinyurl.com/29x5lnq7',
  ),
  ExerciseInfo(
    id: 'lib-1-arm-45-cable-rear-delt-flye',
    name: '1-Arm 45° Cable Rear Delt Flye',
    muscle: 'Shoulders',
    area: 'Rear delts',
    equipment: Equipment.cable,
    description:
        'Stand at an angle to the cable and pull one arm out and back in a wide arc. Keep the shoulder blade quiet so the rear delt does the work.',
    videoUrl: 'https://tinyurl.com/27eoxkpy',
  ),
  ExerciseInfo(
    id: 'lib-rope-face-pull',
    name: 'Rope Face Pull',
    muscle: 'Shoulders',
    area: 'Rear delts',
    equipment: Equipment.cable,
    description:
        'Pull a rope towards your face with your elbows high, spreading the ends as you go. Use a weight you can hold briefly at the end.',
    videoUrl: 'https://tinyurl.com/28f5fwks',
  ),
  ExerciseInfo(
    id: 'lib-reverse-pec-deck',
    name: 'Reverse Pec Deck',
    muscle: 'Shoulders',
    area: 'Rear delts',
    equipment: Equipment.machine,
    description:
        'Sit facing the pad and sweep the handles out and back. Keep your arms nearly straight and avoid swinging your torso.',
    videoUrl: 'https://tinyurl.com/22tmzsdb',
  ),
  ExerciseInfo(
    id: 'lib-wide-grip-pull-up',
    name: 'Wide-Grip Pull-Up',
    muscle: 'Back',
    area: 'Lats',
    equipment: Equipment.bodyWeight,
    description:
        'Hang from a bar with your hands wider than your shoulders and pull your chest towards it. Use a band or assisted machine if you can\'t reach the reps yet.',
    videoUrl: 'https://tinyurl.com/2dpd27uy',
  ),
  ExerciseInfo(
    id: 'lib-wide-grip-lat-pulldown',
    name: 'Wide-Grip Lat Pulldown',
    muscle: 'Back',
    area: 'Lats',
    equipment: Equipment.cable,
    description:
        'Pull a wide bar down to your upper chest while seated. Drive your elbows towards your sides and let the bar rise slowly.',
    videoUrl: 'https://tinyurl.com/25owuxwx',
  ),
  ExerciseInfo(
    id: 'lib-dual-handle-lat-pulldown',
    name: 'Dual-Handle Lat Pulldown',
    muscle: 'Back',
    area: 'Lats and mid-back',
    equipment: Equipment.cable,
    description:
        'A pulldown with two separate handles, so your hands can move freely and turn as you pull. Bring your elbows down and slightly back.',
    videoUrl: 'https://tinyurl.com/2dll99oq',
  ),
  ExerciseInfo(
    id: 'lib-neutral-grip-lat-pulldown',
    name: 'Neutral-Grip Lat Pulldown',
    muscle: 'Back',
    area: 'Lats',
    equipment: Equipment.cable,
    description:
        'A pulldown with your palms facing each other. Pull your elbows down in front of your body and stretch fully at the top.',
    videoUrl: 'https://tinyurl.com/2bl2vnzh',
  ),
  ExerciseInfo(
    id: 'lib-neutral-grip-pull-up',
    name: 'Neutral-Grip Pull-Up',
    muscle: 'Back',
    area: 'Lats',
    equipment: Equipment.bodyWeight,
    description:
        'A pull-up on parallel handles, which many people find easier on the shoulders and elbows. Start each rep from a full hang.',
    videoUrl: 'https://tinyurl.com/2bvyswqq',
  ),
  ExerciseInfo(
    id: 'lib-lean-back-lat-pulldown',
    name: 'Lean-Back Lat Pulldown',
    muscle: 'Back',
    area: 'Lats and mid-back',
    equipment: Equipment.cable,
    description:
        'A pulldown finished with a slight backward lean, which brings in more of the mid-back. Lean from the hips and don\'t swing the weight.',
    videoUrl: 'https://tinyurl.com/26hno2g3',
  ),
  ExerciseInfo(
    id: 'lib-lean-back-machine-pulldown',
    name: 'Lean-Back Machine Pulldown',
    muscle: 'Back',
    area: 'Lats and mid-back',
    equipment: Equipment.machine,
    description:
        'The leaning pulldown on a machine with a fixed path. Hold the lean steady and pull your elbows down and back.',
    videoUrl: 'https://tinyurl.com/2dj2d69t',
  ),
  ExerciseInfo(
    id: 'lib-pull-up',
    name: 'Pull-Up',
    muscle: 'Back',
    area: 'Lats',
    equipment: Equipment.bodyWeight,
    description:
        'Pull yourself up from a dead hang until your chin passes the bar. Lower yourself with control instead of dropping.',
    videoUrl: 'https://tinyurl.com/25594tgn',
  ),
  ExerciseInfo(
    id: 'lib-pendlay-deficit-row',
    name: 'Pendlay Deficit Row',
    muscle: 'Back',
    area: 'Mid-back',
    equipment: Equipment.barbell,
    description:
        'Row a barbell from the floor while standing on a low platform, starting every rep from a dead stop. The platform gives you a longer stretch.',
    videoUrl: 'https://tinyurl.com/2cr6srup',
  ),
  ExerciseInfo(
    id: 'lib-smith-machine-row',
    name: 'Smith Machine Row',
    muscle: 'Back',
    area: 'Mid-back',
    equipment: Equipment.machine,
    description:
        'A bent-over row on a guided bar, so you can focus on pulling instead of balancing. Keep your back flat and your hips still.',
    videoUrl: 'https://tinyurl.com/27fjaaux',
  ),
  ExerciseInfo(
    id: 'lib-single-arm-db-row',
    name: 'Single-Arm DB Row',
    muscle: 'Back',
    area: 'Lats and mid-back',
    equipment: Equipment.dumbbells,
    description:
        'Support yourself on a bench and row a dumbbell towards your hip with one arm. Let the shoulder reach forward at the bottom.',
    videoUrl: 'https://tinyurl.com/29gps67x',
  ),
  ExerciseInfo(
    id: 'lib-chest-supported-machine-row',
    name: 'Chest-Supported Machine Row',
    muscle: 'Back',
    area: 'Mid-back',
    equipment: Equipment.machine,
    description:
        'Row with your chest against a pad, which takes your lower back out of the exercise. Squeeze your shoulder blades together at the end.',
    videoUrl: 'https://tinyurl.com/2xu3zf23',
  ),
  ExerciseInfo(
    id: 'lib-chest-supported-t-bar-row',
    name: 'Chest-Supported T-Bar Row',
    muscle: 'Back',
    area: 'Mid-back',
    equipment: Equipment.machine,
    description:
        'Lie against the pad and row the handles towards you. The support stops you from using momentum, so choose the weight honestly.',
    videoUrl: 'https://tinyurl.com/2yqwrhkw',
  ),
  ExerciseInfo(
    id: 'lib-incline-chest-supported-db-row',
    name: 'Incline Chest-Supported DB Row',
    muscle: 'Back',
    area: 'Mid-back',
    equipment: Equipment.dumbbells,
    description:
        'Lie face down on an incline bench and row two dumbbells. Pull your elbows out and back while your chest stays on the pad.',
    videoUrl: 'https://tinyurl.com/2324v6sh',
  ),
  ExerciseInfo(
    id: 'lib-neutral-grip-seated-cable-row',
    name: 'Neutral-Grip Seated Cable Row',
    muscle: 'Back',
    area: 'Mid-back',
    equipment: Equipment.cable,
    description:
        'Sit tall and row a close, palms-facing handle to your stomach. Reach forward between reps without rounding your lower back.',
    videoUrl: 'https://tinyurl.com/2dk8ayx7',
  ),
  ExerciseInfo(
    id: 'lib-helms-row',
    name: 'Helms Row',
    muscle: 'Back',
    area: 'Mid-back',
    equipment: Equipment.dumbbells,
    description:
        'A two-arm dumbbell row with your forehead or chest resting on a high support. The support steadies you so your back can do the work.',
    videoUrl: 'https://tinyurl.com/2yacl276',
  ),
  ExerciseInfo(
    id: 'lib-meadows-row',
    name: 'Meadows Row',
    muscle: 'Back',
    area: 'Mid-back',
    equipment: Equipment.barbell,
    description:
        'A one-arm row using the end of a barbell anchored in a corner or landmine. Stand side-on in a staggered stance and pull the elbow high.',
    videoUrl: 'https://tinyurl.com/2835c5h9',
  ),
  ExerciseInfo(
    id: 'lib-dual-handle-elbows-out-cable-row',
    name: 'Dual-Handle Elbows-Out Cable Row',
    muscle: 'Back',
    area: 'Mid-back',
    equipment: Equipment.cable,
    description:
        'A seated cable row with two handles and your elbows flared out. The wider path moves the work to the mid-back and rear delts.',
    videoUrl: 'https://tinyurl.com/24ut3nnb',
  ),
  ExerciseInfo(
    id: 'lib-arm-out-single-arm-db-row',
    name: 'Arm-Out Single-Arm DB Row',
    muscle: 'Back',
    area: 'Mid-back',
    equipment: Equipment.dumbbells,
    description:
        'A one-arm dumbbell row with the elbow held away from the body. Use less weight than in a regular row and stay strict.',
    videoUrl: 'https://tinyurl.com/23u4y795',
  ),
  ExerciseInfo(
    id: 'lib-machine-shrug',
    name: 'Machine Shrug',
    muscle: 'Back',
    area: 'Traps',
    equipment: Equipment.machine,
    description:
        'Lift your shoulders straight up against the machine, hold for a moment and lower slowly. Keep your arms straight.',
    videoUrl: 'https://tinyurl.com/2dbmcxgh',
  ),
  ExerciseInfo(
    id: 'lib-cable-paused-shrug-in',
    name: 'Cable Paused Shrug-In',
    muscle: 'Back',
    area: 'Traps',
    equipment: Equipment.cable,
    description:
        'Shrug up and slightly inwards against two cables, pausing on each rep. Lighter weight and a full range work best here.',
    videoUrl: 'https://tinyurl.com/2depumzy',
  ),
  ExerciseInfo(
    id: 'lib-db-shrug',
    name: 'DB Shrug',
    muscle: 'Back',
    area: 'Traps',
    equipment: Equipment.dumbbells,
    description:
        'Hold dumbbells at your sides and raise your shoulders as high as they go. Don\'t roll them, just move up and down.',
    videoUrl: 'https://tinyurl.com/22ux5wvn',
  ),
  ExerciseInfo(
    id: 'lib-bayesian-cable-curl',
    name: 'Bayesian Cable Curl',
    muscle: 'Biceps',
    area: 'Biceps',
    equipment: Equipment.cable,
    description:
        'Face away from a low cable and curl with your arm slightly behind your body. This loads the biceps in a stretched position.',
    videoUrl: 'https://tinyurl.com/28jevgcn',
  ),
  ExerciseInfo(
    id: 'lib-seated-super-bayesian-high-cable-curl',
    name: 'Seated Super-Bayesian High Cable Curl',
    muscle: 'Biceps',
    area: 'Biceps',
    equipment: Equipment.cable,
    description:
        'A seated curl facing away from a high cable, with the arm held back for a deep stretch. Start light and keep the upper arm still.',
    videoUrl: 'https://tinyurl.com/2a62ge47',
  ),
  ExerciseInfo(
    id: 'lib-incline-db-stretch-curl',
    name: 'Incline DB Stretch Curl',
    muscle: 'Biceps',
    area: 'Biceps',
    equipment: Equipment.dumbbells,
    description:
        'Lie back on an incline bench and curl with your arms hanging behind you. Straighten your arms fully at the bottom of each rep.',
    videoUrl: 'https://tinyurl.com/25n9akm2',
  ),
  ExerciseInfo(
    id: 'lib-ez-bar-cable-curl',
    name: 'EZ-Bar Cable Curl',
    muscle: 'Biceps',
    area: 'Biceps',
    equipment: Equipment.cable,
    description:
        'Curl an angled bar attached to a low cable, which keeps tension on the biceps throughout. Keep your elbows at your sides.',
    videoUrl: 'https://tinyurl.com/2agydncg',
  ),
  ExerciseInfo(
    id: 'lib-ez-bar-curl',
    name: 'EZ-Bar Curl',
    muscle: 'Biceps',
    area: 'Biceps',
    equipment: Equipment.barbell,
    description:
        'A standing curl with an angled bar that is easier on the wrists than a straight one. Don\'t lean back to finish a rep.',
    videoUrl: 'https://tinyurl.com/29bafror',
  ),
  ExerciseInfo(
    id: 'lib-db-curl',
    name: 'DB Curl',
    muscle: 'Biceps',
    area: 'Biceps',
    equipment: Equipment.dumbbells,
    description:
        'Curl dumbbells with your palms turning up as you lift. Keep your upper arms still and lower the weight slowly.',
    videoUrl: 'https://tinyurl.com/2d9l5fl7',
  ),
  ExerciseInfo(
    id: 'lib-machine-preacher-curl',
    name: 'Machine Preacher Curl',
    muscle: 'Biceps',
    area: 'Biceps',
    equipment: Equipment.machine,
    description:
        'Rest your upper arms on the pad and curl the handles up. The pad removes swinging, and the machine keeps the resistance even.',
    videoUrl: 'https://tinyurl.com/2yu3d6mg',
  ),
  ExerciseInfo(
    id: 'lib-ez-bar-preacher-curl',
    name: 'EZ-Bar Preacher Curl',
    muscle: 'Biceps',
    area: 'Biceps',
    equipment: Equipment.barbell,
    description:
        'Curl an angled bar with your upper arms on a sloped pad. Ease into the bottom position instead of dropping into it.',
    videoUrl: 'https://tinyurl.com/22w8evs8',
  ),
  ExerciseInfo(
    id: 'lib-db-preacher-curl',
    name: 'DB Preacher Curl',
    muscle: 'Biceps',
    area: 'Biceps',
    equipment: Equipment.dumbbells,
    description:
        'A one-arm curl over a sloped pad, good for evening out both sides. Keep the back of your arm on the pad.',
    videoUrl: 'https://tinyurl.com/26sx8g9o',
  ),
  ExerciseInfo(
    id: 'lib-db-concentration-curl',
    name: 'DB Concentration Curl',
    muscle: 'Biceps',
    area: 'Biceps',
    equipment: Equipment.dumbbells,
    description:
        'Sit down, brace your elbow against your inner thigh and curl one dumbbell. Go slowly and squeeze at the top.',
    videoUrl: 'https://tinyurl.com/26gx4m65',
  ),
  ExerciseInfo(
    id: 'lib-concentration-cable-curl',
    name: 'Concentration Cable Curl',
    muscle: 'Biceps',
    area: 'Biceps',
    equipment: Equipment.cable,
    description:
        'The concentration curl with a low cable instead of a dumbbell, so the top of the rep stays hard too. Keep the elbow braced.',
    videoUrl: 'https://tinyurl.com/24rwkfn2',
  ),
  ExerciseInfo(
    id: 'lib-cable-rope-hammer-curl',
    name: 'Cable Rope Hammer Curl',
    muscle: 'Biceps',
    area: 'Biceps and forearms',
    equipment: Equipment.cable,
    description:
        'Curl a rope with your palms facing each other, which brings in the forearms and the muscle under the biceps. Keep your wrists straight.',
    videoUrl: 'https://tinyurl.com/23prznha',
  ),
  ExerciseInfo(
    id: 'lib-db-hammer-curl',
    name: 'DB Hammer Curl',
    muscle: 'Biceps',
    area: 'Biceps and forearms',
    equipment: Equipment.dumbbells,
    description:
        'Curl dumbbells with your thumbs pointing up the whole time. Both arms together or alternating are fine.',
    videoUrl: 'https://tinyurl.com/24kjj9tn',
  ),
  ExerciseInfo(
    id: 'lib-hammer-preacher-curl',
    name: 'Hammer Preacher Curl',
    muscle: 'Biceps',
    area: 'Biceps and forearms',
    equipment: Equipment.dumbbells,
    description:
        'A hammer-grip curl with the upper arm on a sloped pad. The pad keeps it strict, so expect to use less weight.',
    videoUrl: 'https://tinyurl.com/225wvboz',
  ),
  ExerciseInfo(
    id: 'lib-overhead-cable-triceps-extension-bar',
    name: 'Overhead Cable Triceps Extension (Bar)',
    muscle: 'Triceps',
    area: 'Long head',
    equipment: Equipment.cable,
    description:
        'Face away from the cable with a bar behind your head and straighten your arms. Having your arms overhead stretches the long head.',
    videoUrl: 'https://tinyurl.com/2cs25z2o',
  ),
  ExerciseInfo(
    id: 'lib-overhead-cable-triceps-extension-rope',
    name: 'Overhead Cable Triceps Extension (Rope)',
    muscle: 'Triceps',
    area: 'Long head',
    equipment: Equipment.cable,
    description:
        'The overhead extension with a rope, which lets your hands move apart at the end. Keep your elbows pointing forward.',
    videoUrl: 'https://tinyurl.com/2xw7qv8j',
  ),
  ExerciseInfo(
    id: 'lib-db-skull-crusher',
    name: 'DB Skull Crusher',
    muscle: 'Triceps',
    area: 'Triceps',
    equipment: Equipment.dumbbells,
    description:
        'Lie on a bench and lower dumbbells beside your head by bending only your elbows. Straighten your arms without moving your shoulders.',
    videoUrl: 'https://tinyurl.com/29spwxaj',
  ),
  ExerciseInfo(
    id: 'lib-ez-bar-skull-crusher',
    name: 'EZ-Bar Skull Crusher',
    muscle: 'Triceps',
    area: 'Triceps',
    equipment: Equipment.barbell,
    description:
        'Lower an angled bar to your forehead or just behind it, then extend your elbows. Slightly behind the head is often more comfortable.',
    videoUrl: 'https://tinyurl.com/2az2k87q',
  ),
  ExerciseInfo(
    id: 'lib-katana-triceps-extension',
    name: 'Katana Triceps Extension',
    muscle: 'Triceps',
    area: 'Long head',
    equipment: Equipment.cable,
    description:
        'A one-arm cable extension across and over the shoulder, like drawing a sword. Keep the upper arm still while the elbow straightens.',
    videoUrl: 'https://tinyurl.com/2a7ffmsq',
  ),
  ExerciseInfo(
    id: 'lib-cable-triceps-kickback',
    name: 'Cable Triceps Kickback',
    muscle: 'Triceps',
    area: 'Triceps',
    equipment: Equipment.cable,
    description:
        'Hold your upper arm back and straighten the elbow against a cable. The hardest point is at the end, so hold it briefly.',
    videoUrl: 'https://tinyurl.com/2bchxnyr',
  ),
  ExerciseInfo(
    id: 'lib-db-triceps-kickback',
    name: 'DB Triceps Kickback',
    muscle: 'Triceps',
    area: 'Triceps',
    equipment: Equipment.dumbbells,
    description:
        'Bend over, keep your upper arm along your side and extend a dumbbell behind you. Use a light weight and don\'t swing.',
    videoUrl: 'https://tinyurl.com/28noex4z',
  ),
  ExerciseInfo(
    id: 'lib-bench-dip',
    name: 'Bench Dip',
    muscle: 'Triceps',
    area: 'Triceps',
    equipment: Equipment.bodyWeight,
    description:
        'Put your hands on a bench behind you and lower your body by bending your elbows. Stay close to the bench and stop if your shoulders hurt.',
    videoUrl: 'https://tinyurl.com/25zws3u7',
  ),
  ExerciseInfo(
    id: 'lib-triceps-pressdown-bar',
    name: 'Triceps Pressdown (Bar)',
    muscle: 'Triceps',
    area: 'Triceps',
    equipment: Equipment.cable,
    description:
        'Push a cable bar down until your arms are straight. Keep your elbows at your sides and your shoulders down.',
    videoUrl: 'https://tinyurl.com/2cyqluwy',
  ),
  ExerciseInfo(
    id: 'lib-triceps-pressdown-rope',
    name: 'Triceps Pressdown (Rope)',
    muscle: 'Triceps',
    area: 'Triceps',
    equipment: Equipment.cable,
    description:
        'A pressdown with a rope, spreading the ends apart at the bottom. Let the rope come up until your elbows are well bent.',
    videoUrl: 'https://tinyurl.com/25gdwxfa',
  ),
  ExerciseInfo(
    id: 'lib-lying-leg-curl',
    name: 'Lying Leg Curl',
    muscle: 'Hamstrings',
    area: 'Hamstrings',
    equipment: Equipment.machine,
    description:
        'Lie face down and curl the pad towards you. Keep your hips pressed into the bench and lower slowly.',
    videoUrl: 'https://tinyurl.com/22b4nzlc',
  ),
  ExerciseInfo(
    id: 'lib-seated-leg-curl',
    name: 'Seated Leg Curl',
    muscle: 'Hamstrings',
    area: 'Hamstrings',
    equipment: Equipment.machine,
    description:
        'Curl the pad down and back while seated, which trains the hamstrings in a longer position. Fasten the thigh pad tightly.',
    videoUrl: 'https://tinyurl.com/276fmoqn',
  ),
  ExerciseInfo(
    id: 'lib-nordic-ham-curl',
    name: 'Nordic Ham Curl',
    muscle: 'Hamstrings',
    area: 'Hamstrings',
    equipment: Equipment.bodyWeight,
    description:
        'Kneel with your ankles fixed and lower your body forwards as slowly as you can. Catch yourself with your hands and push back up if needed.',
    videoUrl: 'https://tinyurl.com/27q6et9x',
  ),
  ExerciseInfo(
    id: 'lib-barbell-rdl',
    name: 'Barbell RDL',
    muscle: 'Hamstrings',
    area: 'Hamstrings and glutes',
    equipment: Equipment.barbell,
    description:
        'Push your hips back with slightly bent knees and slide the bar down your thighs. Stop when your hamstrings are fully stretched, then stand up.',
    videoUrl: 'https://tinyurl.com/26de8zo8',
  ),
  ExerciseInfo(
    id: 'lib-db-rdl',
    name: 'DB RDL',
    muscle: 'Hamstrings',
    area: 'Hamstrings and glutes',
    equipment: Equipment.dumbbells,
    description:
        'The Romanian deadlift with dumbbells held close to your legs. Move from the hips and keep your back flat.',
    videoUrl: 'https://tinyurl.com/2yxvdbzh',
  ),
  ExerciseInfo(
    id: 'lib-snatch-grip-rdl',
    name: 'Snatch-Grip RDL',
    muscle: 'Hamstrings',
    area: 'Hamstrings and glutes',
    equipment: Equipment.barbell,
    description:
        'A Romanian deadlift with a very wide grip, which also works the upper back harder. Straps help if your grip gives out first.',
    videoUrl: 'https://tinyurl.com/252n8qyq',
  ),
  ExerciseInfo(
    id: 'lib-45-hyperextension',
    name: '45° Hyperextension',
    muscle: 'Glutes',
    area: 'Glutes and hamstrings',
    equipment: Equipment.bodyWeight,
    description:
        'Fold over the pad and raise your body by driving your hips into it. Stop when you are in a straight line and don\'t overarch.',
    videoUrl: 'https://tinyurl.com/23ant7c7',
  ),
  ExerciseInfo(
    id: 'lib-glute-ham-raise',
    name: 'Glute-Ham Raise',
    muscle: 'Hamstrings',
    area: 'Hamstrings and glutes',
    equipment: Equipment.bodyWeight,
    description:
        'Lower your body forwards on the machine and pull yourself back up by bending your knees. Keep your hips extended throughout.',
    videoUrl: 'https://tinyurl.com/2abov6kl',
  ),
  ExerciseInfo(
    id: 'lib-cable-pull-through',
    name: 'Cable Pull-Through',
    muscle: 'Glutes',
    area: 'Glutes and hamstrings',
    equipment: Equipment.cable,
    description:
        'Face away from a low cable with the rope between your legs, push your hips back and stand up tall. Your arms only hold the rope.',
    videoUrl: 'https://tinyurl.com/248jffq4',
  ),
  ExerciseInfo(
    id: 'lib-smith-machine-squat',
    name: 'Smith Machine Squat',
    muscle: 'Quads',
    area: 'Quads and glutes',
    equipment: Equipment.machine,
    description:
        'Squat on a guided bar with your feet slightly in front of you. The fixed path lets you stay upright and focus on your legs.',
    videoUrl: 'https://tinyurl.com/2cdg5kh8',
  ),
  ExerciseInfo(
    id: 'lib-db-bulgarian-split-squat',
    name: 'DB Bulgarian Split Squat',
    muscle: 'Quads',
    area: 'Quads and glutes',
    equipment: Equipment.dumbbells,
    description:
        'Put your back foot on a bench and squat on the front leg while holding dumbbells. Do all reps on one side, then switch.',
    videoUrl: 'https://tinyurl.com/25k5ovkz',
  ),
  ExerciseInfo(
    id: 'lib-high-bar-back-squat',
    name: 'High-Bar Back Squat',
    muscle: 'Quads',
    area: 'Quads and glutes',
    equipment: Equipment.barbell,
    description:
        'Squat with the bar high on your upper back and your torso fairly upright. Go as deep as you can with a flat back and use safety bars.',
    videoUrl: 'https://tinyurl.com/2bdtwvqd',
  ),
  ExerciseInfo(
    id: 'lib-smith-machine-static-lunge-w-elevated-front-foot',
    name: 'Smith Machine Static Lunge w/ Elevated Front Foot',
    muscle: 'Quads',
    area: 'Quads and glutes',
    equipment: Equipment.machine,
    description:
        'A split squat on a guided bar with the front foot on a small platform, which allows a deeper position. Let the front leg do the work.',
    videoUrl: 'https://tinyurl.com/2ycvh5m3',
  ),
  ExerciseInfo(
    id: 'lib-smith-machine-static-lunge',
    name: 'Smith Machine Static Lunge',
    muscle: 'Quads',
    area: 'Quads and glutes',
    equipment: Equipment.machine,
    description:
        'Stay in a lunge stance under a guided bar and move straight up and down. Finish one leg before changing sides.',
    videoUrl: 'https://tinyurl.com/28pfxdeg',
  ),
  ExerciseInfo(
    id: 'lib-db-static-lunge',
    name: 'DB Static Lunge',
    muscle: 'Quads',
    area: 'Quads and glutes',
    equipment: Equipment.dumbbells,
    description:
        'Hold dumbbells and go up and down in a fixed lunge stance. Keep your front heel on the floor.',
    videoUrl: 'https://tinyurl.com/229e45be',
  ),
  ExerciseInfo(
    id: 'lib-db-walking-lunge',
    name: 'DB Walking Lunge',
    muscle: 'Quads',
    area: 'Quads and glutes',
    equipment: Equipment.dumbbells,
    description:
        'Step forward into a lunge with dumbbells at your sides and continue with the other leg. Make sure you have enough floor space.',
    videoUrl: 'https://tinyurl.com/ymju8ka3',
  ),
  ExerciseInfo(
    id: 'lib-walking-lunge',
    name: 'Walking Lunge',
    muscle: 'Quads',
    area: 'Quads and glutes',
    equipment: Equipment.bodyWeight,
    description:
        'Lunge forward step by step, lowering your back knee close to the floor. Add weight once your balance is steady.',
    videoUrl: 'https://tinyurl.com/ymju8ka3',
  ),
  ExerciseInfo(
    id: 'lib-db-step-up',
    name: 'DB Step-Up',
    muscle: 'Quads',
    area: 'Quads and glutes',
    equipment: Equipment.dumbbells,
    description:
        'Step onto a box while holding dumbbells and lower yourself slowly. Push with the top leg instead of jumping off the floor.',
    videoUrl: 'https://tinyurl.com/29o5tcxc',
  ),
  ExerciseInfo(
    id: 'lib-goblet-squat',
    name: 'Goblet Squat',
    muscle: 'Quads',
    area: 'Quads and glutes',
    equipment: Equipment.dumbbells,
    description:
        'Squat while holding one dumbbell against your chest. The front load helps you stay upright, which makes it a good way to learn squatting.',
    videoUrl: 'https://tinyurl.com/2cgube44',
  ),
  ExerciseInfo(
    id: 'lib-leg-press',
    name: 'Leg Press',
    muscle: 'Quads',
    area: 'Quads and glutes',
    equipment: Equipment.machine,
    description:
        'Lower the platform until your knees are deeply bent and press it away. Keep your lower back on the pad and don\'t lock your knees hard.',
    videoUrl: 'https://tinyurl.com/yvkn99tn',
  ),
  ExerciseInfo(
    id: 'lib-hack-squat',
    name: 'Hack Squat',
    muscle: 'Quads',
    area: 'Quads and glutes',
    equipment: Equipment.machine,
    description:
        'A squat on a sliding sled with your back supported, which puts a lot of work on the quads. Go deep and keep your heels down.',
    videoUrl: 'https://tinyurl.com/278nvnn8',
  ),
  ExerciseInfo(
    id: 'lib-leg-extension',
    name: 'Leg Extension',
    muscle: 'Quads',
    area: 'Quads',
    equipment: Equipment.machine,
    description:
        'Straighten your knees against the pad and lower it slowly. Hold on to the handles so your hips stay in the seat.',
    videoUrl: 'https://tinyurl.com/296gapdc',
  ),
  ExerciseInfo(
    id: 'lib-reverse-nordic',
    name: 'Reverse Nordic',
    muscle: 'Quads',
    area: 'Quads',
    equipment: Equipment.bodyWeight,
    description:
        'Kneel upright and lean back with a straight line from knees to shoulders, then come up again. Only go as far as you can control.',
    videoUrl: 'https://tinyurl.com/25yrw2tr',
  ),
  ExerciseInfo(
    id: 'lib-sissy-squat',
    name: 'Sissy Squat',
    muscle: 'Quads',
    area: 'Quads',
    equipment: Equipment.bodyWeight,
    description:
        'Lean back as your knees travel forwards, keeping your hips extended. Hold on to something for balance.',
    videoUrl: 'https://tinyurl.com/253xsuk5',
  ),
  ExerciseInfo(
    id: 'lib-machine-hip-adduction',
    name: 'Machine Hip Adduction',
    muscle: 'Inner thighs',
    area: 'Adductors',
    equipment: Equipment.machine,
    description:
        'Squeeze your legs together against the pads and open them slowly. Set the start as wide as is comfortable.',
    videoUrl: 'https://tinyurl.com/2af64x7h',
  ),
  ExerciseInfo(
    id: 'lib-cable-hip-adduction',
    name: 'Cable Hip Adduction',
    muscle: 'Inner thighs',
    area: 'Adductors',
    equipment: Equipment.cable,
    description:
        'Pull one leg across your body against a cable attached to the ankle. Hold on to the machine to stay upright.',
    videoUrl: 'https://tinyurl.com/243wcrfu',
  ),
  ExerciseInfo(
    id: 'lib-copenhagen-hip-adduction',
    name: 'Copenhagen Hip Adduction',
    muscle: 'Inner thighs',
    area: 'Adductors',
    equipment: Equipment.bodyWeight,
    description:
        'A side plank with the top leg on a bench, lifting your hips with the inner thigh. Bend the knee on the bench to make it easier.',
    videoUrl: 'https://tinyurl.com/2bytt4mr',
  ),
  ExerciseInfo(
    id: 'lib-machine-hip-abduction',
    name: 'Machine Hip Abduction',
    muscle: 'Glutes',
    area: 'Side glutes',
    equipment: Equipment.machine,
    description:
        'Push your legs apart against the pads and return slowly. Leaning forwards a little changes which part of the glutes works most.',
    videoUrl: 'https://tinyurl.com/28fg3467',
  ),
  ExerciseInfo(
    id: 'lib-cable-hip-abduction',
    name: 'Cable Hip Abduction',
    muscle: 'Glutes',
    area: 'Side glutes',
    equipment: Equipment.cable,
    description:
        'Lift one leg out to the side against a cable attached to the ankle. Keep your hips level and your body still.',
    videoUrl: 'https://tinyurl.com/2yx33ldz',
  ),
  ExerciseInfo(
    id: 'lib-lateral-band-walk',
    name: 'Lateral Band Walk',
    muscle: 'Glutes',
    area: 'Side glutes',
    equipment: Equipment.other,
    description:
        'Put a band around your legs, bend your knees a little and step sideways. Keep the band tight between steps.',
    videoUrl: 'https://tinyurl.com/27ap58zz',
  ),
  ExerciseInfo(
    id: 'lib-standing-calf-raise',
    name: 'Standing Calf Raise',
    muscle: 'Calves',
    area: 'Calves',
    equipment: Equipment.machine,
    description:
        'Rise onto the balls of your feet with straight legs, then lower your heels below the platform. Take your time in the stretch.',
    videoUrl: 'https://tinyurl.com/26k9k5vx',
  ),
  ExerciseInfo(
    id: 'lib-seated-calf-raise',
    name: 'Seated Calf Raise',
    muscle: 'Calves',
    area: 'Lower calves',
    equipment: Equipment.machine,
    description:
        'A calf raise with bent knees, which moves the work to the deeper calf muscle. Use a full range without bouncing.',
    videoUrl: 'https://tinyurl.com/24hn3yte',
  ),
  ExerciseInfo(
    id: 'lib-leg-press-calf-press',
    name: 'Leg Press Calf Press',
    muscle: 'Calves',
    area: 'Calves',
    equipment: Equipment.machine,
    description:
        'Push the leg press platform with only the balls of your feet. Keep your knees almost straight and the safety catches on.',
    videoUrl: 'https://tinyurl.com/28boa6xw',
  ),
  ExerciseInfo(
    id: 'lib-cable-crunch',
    name: 'Cable Crunch',
    muscle: 'Abs',
    area: 'Abs',
    equipment: Equipment.cable,
    description:
        'Kneel below a high cable and curl your ribs towards your hips. Move your spine, not your hips.',
    videoUrl: 'https://tinyurl.com/2ddcvdqf',
  ),
  ExerciseInfo(
    id: 'lib-decline-weighted-crunch',
    name: 'Decline Weighted Crunch',
    muscle: 'Abs',
    area: 'Abs',
    equipment: Equipment.other,
    description:
        'A crunch on a decline bench while holding a weight. Curl up only until your abs are fully tightened.',
    videoUrl: 'https://tinyurl.com/2yz39czu',
  ),
  ExerciseInfo(
    id: 'lib-machine-crunch',
    name: 'Machine Crunch',
    muscle: 'Abs',
    area: 'Abs',
    equipment: Equipment.machine,
    description:
        'Curl forwards against the machine and return slowly. It makes adding weight in small steps easy.',
    videoUrl: 'https://tinyurl.com/2bjyp5n7',
  ),
  ExerciseInfo(
    id: 'lib-roman-chair-leg-raise',
    name: 'Roman Chair Leg Raise',
    muscle: 'Abs',
    area: 'Lower abs',
    equipment: Equipment.bodyWeight,
    description:
        'Support yourself on your forearms and raise your legs in front of you. Tilt your hips up at the top and don\'t swing.',
    videoUrl: 'https://tinyurl.com/23hj7rzw',
  ),
  ExerciseInfo(
    id: 'lib-hanging-leg-raise',
    name: 'Hanging Leg Raise',
    muscle: 'Abs',
    area: 'Lower abs',
    equipment: Equipment.bodyWeight,
    description:
        'Hang from a bar and lift your legs by curling your hips up. Bend your knees to make it easier.',
    videoUrl: 'https://tinyurl.com/29ugzdkh',
  ),
  ExerciseInfo(
    id: 'lib-modified-candlestick',
    name: 'Modified Candlestick',
    muscle: 'Abs',
    area: 'Lower abs',
    equipment: Equipment.bodyWeight,
    description:
        'Lie on your back, hold on behind your head and raise your legs and hips towards the ceiling. Lower them slowly.',
    videoUrl: 'https://tinyurl.com/24jdmf6c',
  ),
  ExerciseInfo(
    id: 'lib-ab-wheel-rollout',
    name: 'Ab Wheel Rollout',
    muscle: 'Abs',
    area: 'Core',
    equipment: Equipment.other,
    description:
        'Kneel and roll the wheel forwards while keeping your body braced, then pull it back. Shorten the distance if your lower back sags.',
    videoUrl: 'https://tinyurl.com/2b3v2mz4',
  ),
  ExerciseInfo(
    id: 'lib-swiss-ball-rollout',
    name: 'Swiss Ball Rollout',
    muscle: 'Abs',
    area: 'Core',
    equipment: Equipment.other,
    description:
        'A rollout with your forearms on a large ball, which is gentler than the wheel. Keep your ribs down and your hips in line.',
    videoUrl: 'https://tinyurl.com/227cukg4',
  ),
  ExerciseInfo(
    id: 'lib-long-lever-plank',
    name: 'Long-Lever Plank',
    muscle: 'Abs',
    area: 'Core',
    equipment: Equipment.bodyWeight,
    description:
        'A plank with your elbows further forwards than usual, which makes it much harder. Log the time you hold it in seconds.',
    videoUrl: 'https://tinyurl.com/2dmgzwtp',
  ),
  ExerciseInfo(
    id: 'lib-light-cardio',
    name: 'Light Cardio',
    muscle: 'Warm-up',
    area: 'Whole body',
    equipment: Equipment.other,
    description:
        'A few easy minutes on a treadmill, bike, stair climber or elliptical to raise your temperature before training.',
  ),
  ExerciseInfo(
    id: 'lib-arm-swings',
    name: 'Arm Swings',
    muscle: 'Warm-up',
    area: 'Shoulders and chest',
    equipment: Equipment.bodyWeight,
    description:
        'Swing your arms across your body and open them wide again. Start small and make the movement bigger as you warm up.',
    videoUrl: 'https://tinyurl.com/2ygna3rb',
  ),
  ExerciseInfo(
    id: 'lib-arm-circles',
    name: 'Arm Circles',
    muscle: 'Warm-up',
    area: 'Shoulders',
    equipment: Equipment.bodyWeight,
    description:
        'Draw circles with straight arms, first small and then larger. Do both directions.',
    videoUrl: 'https://tinyurl.com/26knpyxg',
  ),
  ExerciseInfo(
    id: 'lib-cable-external-rotation',
    name: 'Cable External Rotation',
    muscle: 'Warm-up',
    area: 'Rotator cuff',
    equipment: Equipment.cable,
    description:
        'With your elbow at your side, rotate your forearm outwards against a light cable. This prepares the shoulder for pressing.',
    videoUrl: 'https://tinyurl.com/28zu8uq3',
  ),
  ExerciseInfo(
    id: 'lib-side-to-side-leg-swings',
    name: 'Side-to-Side Leg Swings',
    muscle: 'Warm-up',
    area: 'Hips',
    equipment: Equipment.bodyWeight,
    description:
        'Hold on to something and swing one leg from side to side in front of you. Let it get looser with every swing.',
    videoUrl: 'https://tinyurl.com/262kyjbx',
  ),
  ExerciseInfo(
    id: 'lib-front-to-back-leg-swings',
    name: 'Front-to-Back Leg Swings',
    muscle: 'Warm-up',
    area: 'Hips and hamstrings',
    equipment: Equipment.bodyWeight,
    description:
        'Swing one leg forwards and backwards while standing tall. Keep your upper body still.',
    videoUrl: 'https://tinyurl.com/22osdqyt',
  ),
];
