// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _darkModeMeta = const VerificationMeta(
    'darkMode',
  );
  @override
  late final GeneratedColumn<bool> darkMode = GeneratedColumn<bool>(
    'dark_mode',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dark_mode" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _setupDoneMeta = const VerificationMeta(
    'setupDone',
  );
  @override
  late final GeneratedColumn<bool> setupDone = GeneratedColumn<bool>(
    'setup_done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("setup_done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _solidCardsMeta = const VerificationMeta(
    'solidCards',
  );
  @override
  late final GeneratedColumn<bool> solidCards = GeneratedColumn<bool>(
    'solid_cards',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("solid_cards" IN (0, 1))',
    ),
  );
  static const VerificationMeta _useLbsMeta = const VerificationMeta('useLbs');
  @override
  late final GeneratedColumn<bool> useLbs = GeneratedColumn<bool>(
    'use_lbs',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("use_lbs" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _weightGoalKgMeta = const VerificationMeta(
    'weightGoalKg',
  );
  @override
  late final GeneratedColumn<double> weightGoalKg = GeneratedColumn<double>(
    'weight_goal_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _calorieGoalMeta = const VerificationMeta(
    'calorieGoal',
  );
  @override
  late final GeneratedColumn<int> calorieGoal = GeneratedColumn<int>(
    'calorie_goal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderMinutesMeta = const VerificationMeta(
    'reminderMinutes',
  );
  @override
  late final GeneratedColumn<int> reminderMinutes = GeneratedColumn<int>(
    'reminder_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiFeaturesMeta = const VerificationMeta(
    'aiFeatures',
  );
  @override
  late final GeneratedColumn<bool> aiFeatures = GeneratedColumn<bool>(
    'ai_features',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ai_features" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _mealRemindersMeta = const VerificationMeta(
    'mealReminders',
  );
  @override
  late final GeneratedColumn<bool> mealReminders = GeneratedColumn<bool>(
    'meal_reminders',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("meal_reminders" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _burnReminderMinutesMeta =
      const VerificationMeta('burnReminderMinutes');
  @override
  late final GeneratedColumn<int> burnReminderMinutes = GeneratedColumn<int>(
    'burn_reminder_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _healthAppsMeta = const VerificationMeta(
    'healthApps',
  );
  @override
  late final GeneratedColumn<bool> healthApps = GeneratedColumn<bool>(
    'health_apps',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("health_apps" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _healthWeightMeta = const VerificationMeta(
    'healthWeight',
  );
  @override
  late final GeneratedColumn<bool> healthWeight = GeneratedColumn<bool>(
    'health_weight',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("health_weight" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _shareWorkoutsFromMeta = const VerificationMeta(
    'shareWorkoutsFrom',
  );
  @override
  late final GeneratedColumn<String> shareWorkoutsFrom =
      GeneratedColumn<String>(
        'share_workouts_from',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _shareWeightsFromMeta = const VerificationMeta(
    'shareWeightsFrom',
  );
  @override
  late final GeneratedColumn<String> shareWeightsFrom = GeneratedColumn<String>(
    'share_weights_from',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stepGoalMeta = const VerificationMeta(
    'stepGoal',
  );
  @override
  late final GeneratedColumn<int> stepGoal = GeneratedColumn<int>(
    'step_goal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _burnGoalMeta = const VerificationMeta(
    'burnGoal',
  );
  @override
  late final GeneratedColumn<int> burnGoal = GeneratedColumn<int>(
    'burn_goal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _burnGoalWeeklyMeta = const VerificationMeta(
    'burnGoalWeekly',
  );
  @override
  late final GeneratedColumn<bool> burnGoalWeekly = GeneratedColumn<bool>(
    'burn_goal_weekly',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("burn_goal_weekly" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _homeOrderMeta = const VerificationMeta(
    'homeOrder',
  );
  @override
  late final GeneratedColumn<String> homeOrder = GeneratedColumn<String>(
    'home_order',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planRotatesMeta = const VerificationMeta(
    'planRotates',
  );
  @override
  late final GeneratedColumn<bool> planRotates = GeneratedColumn<bool>(
    'plan_rotates',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("plan_rotates" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _trainingReminderMinutesMeta =
      const VerificationMeta('trainingReminderMinutes');
  @override
  late final GeneratedColumn<int> trainingReminderMinutes =
      GeneratedColumn<int>(
        'training_reminder_minutes',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _measureReminderMinutesMeta =
      const VerificationMeta('measureReminderMinutes');
  @override
  late final GeneratedColumn<int> measureReminderMinutes = GeneratedColumn<int>(
    'measure_reminder_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updateCheckDayMeta = const VerificationMeta(
    'updateCheckDay',
  );
  @override
  late final GeneratedColumn<String> updateCheckDay = GeneratedColumn<String>(
    'update_check_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _equipmentMeta = const VerificationMeta(
    'equipment',
  );
  @override
  late final GeneratedColumn<String> equipment = GeneratedColumn<String>(
    'equipment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _platesKgMeta = const VerificationMeta(
    'platesKg',
  );
  @override
  late final GeneratedColumn<String> platesKg = GeneratedColumn<String>(
    'plates_kg',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _platesLbMeta = const VerificationMeta(
    'platesLb',
  );
  @override
  late final GeneratedColumn<String> platesLb = GeneratedColumn<String>(
    'plates_lb',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _muscleSetsMinMeta = const VerificationMeta(
    'muscleSetsMin',
  );
  @override
  late final GeneratedColumn<int> muscleSetsMin = GeneratedColumn<int>(
    'muscle_sets_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _muscleSetsMaxMeta = const VerificationMeta(
    'muscleSetsMax',
  );
  @override
  late final GeneratedColumn<int> muscleSetsMax = GeneratedColumn<int>(
    'muscle_sets_max',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proteinGoalMeta = const VerificationMeta(
    'proteinGoal',
  );
  @override
  late final GeneratedColumn<int> proteinGoal = GeneratedColumn<int>(
    'protein_goal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _leftOutMeta = const VerificationMeta(
    'leftOut',
  );
  @override
  late final GeneratedColumn<String> leftOut = GeneratedColumn<String>(
    'left_out',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productLookupsMeta = const VerificationMeta(
    'productLookups',
  );
  @override
  late final GeneratedColumn<bool> productLookups = GeneratedColumn<bool>(
    'product_lookups',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("product_lookups" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _measuredNeedsMeta = const VerificationMeta(
    'measuredNeeds',
  );
  @override
  late final GeneratedColumn<bool> measuredNeeds = GeneratedColumn<bool>(
    'measured_needs',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("measured_needs" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    darkMode,
    setupDone,
    solidCards,
    useLbs,
    weightGoalKg,
    calorieGoal,
    reminderMinutes,
    aiFeatures,
    mealReminders,
    burnReminderMinutes,
    healthApps,
    healthWeight,
    shareWorkoutsFrom,
    shareWeightsFrom,
    stepGoal,
    burnGoal,
    burnGoalWeekly,
    homeOrder,
    planRotates,
    trainingReminderMinutes,
    measureReminderMinutes,
    updateCheckDay,
    equipment,
    platesKg,
    platesLb,
    muscleSetsMin,
    muscleSetsMax,
    proteinGoal,
    leftOut,
    productLookups,
    measuredNeeds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('dark_mode')) {
      context.handle(
        _darkModeMeta,
        darkMode.isAcceptableOrUnknown(data['dark_mode']!, _darkModeMeta),
      );
    }
    if (data.containsKey('setup_done')) {
      context.handle(
        _setupDoneMeta,
        setupDone.isAcceptableOrUnknown(data['setup_done']!, _setupDoneMeta),
      );
    }
    if (data.containsKey('solid_cards')) {
      context.handle(
        _solidCardsMeta,
        solidCards.isAcceptableOrUnknown(data['solid_cards']!, _solidCardsMeta),
      );
    }
    if (data.containsKey('use_lbs')) {
      context.handle(
        _useLbsMeta,
        useLbs.isAcceptableOrUnknown(data['use_lbs']!, _useLbsMeta),
      );
    }
    if (data.containsKey('weight_goal_kg')) {
      context.handle(
        _weightGoalKgMeta,
        weightGoalKg.isAcceptableOrUnknown(
          data['weight_goal_kg']!,
          _weightGoalKgMeta,
        ),
      );
    }
    if (data.containsKey('calorie_goal')) {
      context.handle(
        _calorieGoalMeta,
        calorieGoal.isAcceptableOrUnknown(
          data['calorie_goal']!,
          _calorieGoalMeta,
        ),
      );
    }
    if (data.containsKey('reminder_minutes')) {
      context.handle(
        _reminderMinutesMeta,
        reminderMinutes.isAcceptableOrUnknown(
          data['reminder_minutes']!,
          _reminderMinutesMeta,
        ),
      );
    }
    if (data.containsKey('ai_features')) {
      context.handle(
        _aiFeaturesMeta,
        aiFeatures.isAcceptableOrUnknown(data['ai_features']!, _aiFeaturesMeta),
      );
    }
    if (data.containsKey('meal_reminders')) {
      context.handle(
        _mealRemindersMeta,
        mealReminders.isAcceptableOrUnknown(
          data['meal_reminders']!,
          _mealRemindersMeta,
        ),
      );
    }
    if (data.containsKey('burn_reminder_minutes')) {
      context.handle(
        _burnReminderMinutesMeta,
        burnReminderMinutes.isAcceptableOrUnknown(
          data['burn_reminder_minutes']!,
          _burnReminderMinutesMeta,
        ),
      );
    }
    if (data.containsKey('health_apps')) {
      context.handle(
        _healthAppsMeta,
        healthApps.isAcceptableOrUnknown(data['health_apps']!, _healthAppsMeta),
      );
    }
    if (data.containsKey('health_weight')) {
      context.handle(
        _healthWeightMeta,
        healthWeight.isAcceptableOrUnknown(
          data['health_weight']!,
          _healthWeightMeta,
        ),
      );
    }
    if (data.containsKey('share_workouts_from')) {
      context.handle(
        _shareWorkoutsFromMeta,
        shareWorkoutsFrom.isAcceptableOrUnknown(
          data['share_workouts_from']!,
          _shareWorkoutsFromMeta,
        ),
      );
    }
    if (data.containsKey('share_weights_from')) {
      context.handle(
        _shareWeightsFromMeta,
        shareWeightsFrom.isAcceptableOrUnknown(
          data['share_weights_from']!,
          _shareWeightsFromMeta,
        ),
      );
    }
    if (data.containsKey('step_goal')) {
      context.handle(
        _stepGoalMeta,
        stepGoal.isAcceptableOrUnknown(data['step_goal']!, _stepGoalMeta),
      );
    }
    if (data.containsKey('burn_goal')) {
      context.handle(
        _burnGoalMeta,
        burnGoal.isAcceptableOrUnknown(data['burn_goal']!, _burnGoalMeta),
      );
    }
    if (data.containsKey('burn_goal_weekly')) {
      context.handle(
        _burnGoalWeeklyMeta,
        burnGoalWeekly.isAcceptableOrUnknown(
          data['burn_goal_weekly']!,
          _burnGoalWeeklyMeta,
        ),
      );
    }
    if (data.containsKey('home_order')) {
      context.handle(
        _homeOrderMeta,
        homeOrder.isAcceptableOrUnknown(data['home_order']!, _homeOrderMeta),
      );
    }
    if (data.containsKey('plan_rotates')) {
      context.handle(
        _planRotatesMeta,
        planRotates.isAcceptableOrUnknown(
          data['plan_rotates']!,
          _planRotatesMeta,
        ),
      );
    }
    if (data.containsKey('training_reminder_minutes')) {
      context.handle(
        _trainingReminderMinutesMeta,
        trainingReminderMinutes.isAcceptableOrUnknown(
          data['training_reminder_minutes']!,
          _trainingReminderMinutesMeta,
        ),
      );
    }
    if (data.containsKey('measure_reminder_minutes')) {
      context.handle(
        _measureReminderMinutesMeta,
        measureReminderMinutes.isAcceptableOrUnknown(
          data['measure_reminder_minutes']!,
          _measureReminderMinutesMeta,
        ),
      );
    }
    if (data.containsKey('update_check_day')) {
      context.handle(
        _updateCheckDayMeta,
        updateCheckDay.isAcceptableOrUnknown(
          data['update_check_day']!,
          _updateCheckDayMeta,
        ),
      );
    }
    if (data.containsKey('equipment')) {
      context.handle(
        _equipmentMeta,
        equipment.isAcceptableOrUnknown(data['equipment']!, _equipmentMeta),
      );
    }
    if (data.containsKey('plates_kg')) {
      context.handle(
        _platesKgMeta,
        platesKg.isAcceptableOrUnknown(data['plates_kg']!, _platesKgMeta),
      );
    }
    if (data.containsKey('plates_lb')) {
      context.handle(
        _platesLbMeta,
        platesLb.isAcceptableOrUnknown(data['plates_lb']!, _platesLbMeta),
      );
    }
    if (data.containsKey('muscle_sets_min')) {
      context.handle(
        _muscleSetsMinMeta,
        muscleSetsMin.isAcceptableOrUnknown(
          data['muscle_sets_min']!,
          _muscleSetsMinMeta,
        ),
      );
    }
    if (data.containsKey('muscle_sets_max')) {
      context.handle(
        _muscleSetsMaxMeta,
        muscleSetsMax.isAcceptableOrUnknown(
          data['muscle_sets_max']!,
          _muscleSetsMaxMeta,
        ),
      );
    }
    if (data.containsKey('protein_goal')) {
      context.handle(
        _proteinGoalMeta,
        proteinGoal.isAcceptableOrUnknown(
          data['protein_goal']!,
          _proteinGoalMeta,
        ),
      );
    }
    if (data.containsKey('left_out')) {
      context.handle(
        _leftOutMeta,
        leftOut.isAcceptableOrUnknown(data['left_out']!, _leftOutMeta),
      );
    }
    if (data.containsKey('product_lookups')) {
      context.handle(
        _productLookupsMeta,
        productLookups.isAcceptableOrUnknown(
          data['product_lookups']!,
          _productLookupsMeta,
        ),
      );
    }
    if (data.containsKey('measured_needs')) {
      context.handle(
        _measuredNeedsMeta,
        measuredNeeds.isAcceptableOrUnknown(
          data['measured_needs']!,
          _measuredNeedsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      darkMode: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dark_mode'],
      )!,
      setupDone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}setup_done'],
      )!,
      solidCards: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}solid_cards'],
      ),
      useLbs: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}use_lbs'],
      )!,
      weightGoalKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_goal_kg'],
      ),
      calorieGoal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}calorie_goal'],
      ),
      reminderMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_minutes'],
      ),
      aiFeatures: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ai_features'],
      )!,
      mealReminders: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}meal_reminders'],
      )!,
      burnReminderMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}burn_reminder_minutes'],
      ),
      healthApps: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}health_apps'],
      )!,
      healthWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}health_weight'],
      )!,
      shareWorkoutsFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}share_workouts_from'],
      ),
      shareWeightsFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}share_weights_from'],
      ),
      stepGoal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step_goal'],
      ),
      burnGoal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}burn_goal'],
      ),
      burnGoalWeekly: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}burn_goal_weekly'],
      )!,
      homeOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}home_order'],
      ),
      planRotates: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}plan_rotates'],
      )!,
      trainingReminderMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}training_reminder_minutes'],
      ),
      measureReminderMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}measure_reminder_minutes'],
      ),
      updateCheckDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}update_check_day'],
      ),
      equipment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equipment'],
      ),
      platesKg: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plates_kg'],
      ),
      platesLb: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plates_lb'],
      ),
      muscleSetsMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}muscle_sets_min'],
      ),
      muscleSetsMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}muscle_sets_max'],
      ),
      proteinGoal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}protein_goal'],
      ),
      leftOut: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}left_out'],
      ),
      productLookups: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}product_lookups'],
      )!,
      measuredNeeds: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}measured_needs'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class SettingsRow extends DataClass implements Insertable<SettingsRow> {
  final int id;
  final bool darkMode;

  /// Whether the pages for new users were shown, or aren't needed.
  final bool setupDone;

  /// Whether the cards are solid instead of glass. Null follows the device.
  final bool? solidCards;
  final bool useLbs;
  final double? weightGoalKg;
  final int? calorieGoal;
  final int? reminderMinutes;
  final bool aiFeatures;
  final bool mealReminders;
  final int? burnReminderMinutes;
  final bool healthApps;
  final bool healthWeight;
  final String? shareWorkoutsFrom;
  final String? shareWeightsFrom;
  final int? stepGoal;
  final int? burnGoal;
  final bool burnGoalWeekly;
  final String? homeOrder;
  final bool planRotates;
  final int? trainingReminderMinutes;
  final int? measureReminderMinutes;
  final String? updateCheckDay;
  final String? equipment;
  final String? platesKg;
  final String? platesLb;
  final int? muscleSetsMin;
  final int? muscleSetsMax;
  final int? proteinGoal;
  final String? leftOut;
  final bool productLookups;
  final bool measuredNeeds;
  const SettingsRow({
    required this.id,
    required this.darkMode,
    required this.setupDone,
    this.solidCards,
    required this.useLbs,
    this.weightGoalKg,
    this.calorieGoal,
    this.reminderMinutes,
    required this.aiFeatures,
    required this.mealReminders,
    this.burnReminderMinutes,
    required this.healthApps,
    required this.healthWeight,
    this.shareWorkoutsFrom,
    this.shareWeightsFrom,
    this.stepGoal,
    this.burnGoal,
    required this.burnGoalWeekly,
    this.homeOrder,
    required this.planRotates,
    this.trainingReminderMinutes,
    this.measureReminderMinutes,
    this.updateCheckDay,
    this.equipment,
    this.platesKg,
    this.platesLb,
    this.muscleSetsMin,
    this.muscleSetsMax,
    this.proteinGoal,
    this.leftOut,
    required this.productLookups,
    required this.measuredNeeds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['dark_mode'] = Variable<bool>(darkMode);
    map['setup_done'] = Variable<bool>(setupDone);
    if (!nullToAbsent || solidCards != null) {
      map['solid_cards'] = Variable<bool>(solidCards);
    }
    map['use_lbs'] = Variable<bool>(useLbs);
    if (!nullToAbsent || weightGoalKg != null) {
      map['weight_goal_kg'] = Variable<double>(weightGoalKg);
    }
    if (!nullToAbsent || calorieGoal != null) {
      map['calorie_goal'] = Variable<int>(calorieGoal);
    }
    if (!nullToAbsent || reminderMinutes != null) {
      map['reminder_minutes'] = Variable<int>(reminderMinutes);
    }
    map['ai_features'] = Variable<bool>(aiFeatures);
    map['meal_reminders'] = Variable<bool>(mealReminders);
    if (!nullToAbsent || burnReminderMinutes != null) {
      map['burn_reminder_minutes'] = Variable<int>(burnReminderMinutes);
    }
    map['health_apps'] = Variable<bool>(healthApps);
    map['health_weight'] = Variable<bool>(healthWeight);
    if (!nullToAbsent || shareWorkoutsFrom != null) {
      map['share_workouts_from'] = Variable<String>(shareWorkoutsFrom);
    }
    if (!nullToAbsent || shareWeightsFrom != null) {
      map['share_weights_from'] = Variable<String>(shareWeightsFrom);
    }
    if (!nullToAbsent || stepGoal != null) {
      map['step_goal'] = Variable<int>(stepGoal);
    }
    if (!nullToAbsent || burnGoal != null) {
      map['burn_goal'] = Variable<int>(burnGoal);
    }
    map['burn_goal_weekly'] = Variable<bool>(burnGoalWeekly);
    if (!nullToAbsent || homeOrder != null) {
      map['home_order'] = Variable<String>(homeOrder);
    }
    map['plan_rotates'] = Variable<bool>(planRotates);
    if (!nullToAbsent || trainingReminderMinutes != null) {
      map['training_reminder_minutes'] = Variable<int>(trainingReminderMinutes);
    }
    if (!nullToAbsent || measureReminderMinutes != null) {
      map['measure_reminder_minutes'] = Variable<int>(measureReminderMinutes);
    }
    if (!nullToAbsent || updateCheckDay != null) {
      map['update_check_day'] = Variable<String>(updateCheckDay);
    }
    if (!nullToAbsent || equipment != null) {
      map['equipment'] = Variable<String>(equipment);
    }
    if (!nullToAbsent || platesKg != null) {
      map['plates_kg'] = Variable<String>(platesKg);
    }
    if (!nullToAbsent || platesLb != null) {
      map['plates_lb'] = Variable<String>(platesLb);
    }
    if (!nullToAbsent || muscleSetsMin != null) {
      map['muscle_sets_min'] = Variable<int>(muscleSetsMin);
    }
    if (!nullToAbsent || muscleSetsMax != null) {
      map['muscle_sets_max'] = Variable<int>(muscleSetsMax);
    }
    if (!nullToAbsent || proteinGoal != null) {
      map['protein_goal'] = Variable<int>(proteinGoal);
    }
    if (!nullToAbsent || leftOut != null) {
      map['left_out'] = Variable<String>(leftOut);
    }
    map['product_lookups'] = Variable<bool>(productLookups);
    map['measured_needs'] = Variable<bool>(measuredNeeds);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      id: Value(id),
      darkMode: Value(darkMode),
      setupDone: Value(setupDone),
      solidCards: solidCards == null && nullToAbsent
          ? const Value.absent()
          : Value(solidCards),
      useLbs: Value(useLbs),
      weightGoalKg: weightGoalKg == null && nullToAbsent
          ? const Value.absent()
          : Value(weightGoalKg),
      calorieGoal: calorieGoal == null && nullToAbsent
          ? const Value.absent()
          : Value(calorieGoal),
      reminderMinutes: reminderMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderMinutes),
      aiFeatures: Value(aiFeatures),
      mealReminders: Value(mealReminders),
      burnReminderMinutes: burnReminderMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(burnReminderMinutes),
      healthApps: Value(healthApps),
      healthWeight: Value(healthWeight),
      shareWorkoutsFrom: shareWorkoutsFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(shareWorkoutsFrom),
      shareWeightsFrom: shareWeightsFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(shareWeightsFrom),
      stepGoal: stepGoal == null && nullToAbsent
          ? const Value.absent()
          : Value(stepGoal),
      burnGoal: burnGoal == null && nullToAbsent
          ? const Value.absent()
          : Value(burnGoal),
      burnGoalWeekly: Value(burnGoalWeekly),
      homeOrder: homeOrder == null && nullToAbsent
          ? const Value.absent()
          : Value(homeOrder),
      planRotates: Value(planRotates),
      trainingReminderMinutes: trainingReminderMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(trainingReminderMinutes),
      measureReminderMinutes: measureReminderMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(measureReminderMinutes),
      updateCheckDay: updateCheckDay == null && nullToAbsent
          ? const Value.absent()
          : Value(updateCheckDay),
      equipment: equipment == null && nullToAbsent
          ? const Value.absent()
          : Value(equipment),
      platesKg: platesKg == null && nullToAbsent
          ? const Value.absent()
          : Value(platesKg),
      platesLb: platesLb == null && nullToAbsent
          ? const Value.absent()
          : Value(platesLb),
      muscleSetsMin: muscleSetsMin == null && nullToAbsent
          ? const Value.absent()
          : Value(muscleSetsMin),
      muscleSetsMax: muscleSetsMax == null && nullToAbsent
          ? const Value.absent()
          : Value(muscleSetsMax),
      proteinGoal: proteinGoal == null && nullToAbsent
          ? const Value.absent()
          : Value(proteinGoal),
      leftOut: leftOut == null && nullToAbsent
          ? const Value.absent()
          : Value(leftOut),
      productLookups: Value(productLookups),
      measuredNeeds: Value(measuredNeeds),
    );
  }

  factory SettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsRow(
      id: serializer.fromJson<int>(json['id']),
      darkMode: serializer.fromJson<bool>(json['darkMode']),
      setupDone: serializer.fromJson<bool>(json['setupDone']),
      solidCards: serializer.fromJson<bool?>(json['solidCards']),
      useLbs: serializer.fromJson<bool>(json['useLbs']),
      weightGoalKg: serializer.fromJson<double?>(json['weightGoalKg']),
      calorieGoal: serializer.fromJson<int?>(json['calorieGoal']),
      reminderMinutes: serializer.fromJson<int?>(json['reminderMinutes']),
      aiFeatures: serializer.fromJson<bool>(json['aiFeatures']),
      mealReminders: serializer.fromJson<bool>(json['mealReminders']),
      burnReminderMinutes: serializer.fromJson<int?>(
        json['burnReminderMinutes'],
      ),
      healthApps: serializer.fromJson<bool>(json['healthApps']),
      healthWeight: serializer.fromJson<bool>(json['healthWeight']),
      shareWorkoutsFrom: serializer.fromJson<String?>(
        json['shareWorkoutsFrom'],
      ),
      shareWeightsFrom: serializer.fromJson<String?>(json['shareWeightsFrom']),
      stepGoal: serializer.fromJson<int?>(json['stepGoal']),
      burnGoal: serializer.fromJson<int?>(json['burnGoal']),
      burnGoalWeekly: serializer.fromJson<bool>(json['burnGoalWeekly']),
      homeOrder: serializer.fromJson<String?>(json['homeOrder']),
      planRotates: serializer.fromJson<bool>(json['planRotates']),
      trainingReminderMinutes: serializer.fromJson<int?>(
        json['trainingReminderMinutes'],
      ),
      measureReminderMinutes: serializer.fromJson<int?>(
        json['measureReminderMinutes'],
      ),
      updateCheckDay: serializer.fromJson<String?>(json['updateCheckDay']),
      equipment: serializer.fromJson<String?>(json['equipment']),
      platesKg: serializer.fromJson<String?>(json['platesKg']),
      platesLb: serializer.fromJson<String?>(json['platesLb']),
      muscleSetsMin: serializer.fromJson<int?>(json['muscleSetsMin']),
      muscleSetsMax: serializer.fromJson<int?>(json['muscleSetsMax']),
      proteinGoal: serializer.fromJson<int?>(json['proteinGoal']),
      leftOut: serializer.fromJson<String?>(json['leftOut']),
      productLookups: serializer.fromJson<bool>(json['productLookups']),
      measuredNeeds: serializer.fromJson<bool>(json['measuredNeeds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'darkMode': serializer.toJson<bool>(darkMode),
      'setupDone': serializer.toJson<bool>(setupDone),
      'solidCards': serializer.toJson<bool?>(solidCards),
      'useLbs': serializer.toJson<bool>(useLbs),
      'weightGoalKg': serializer.toJson<double?>(weightGoalKg),
      'calorieGoal': serializer.toJson<int?>(calorieGoal),
      'reminderMinutes': serializer.toJson<int?>(reminderMinutes),
      'aiFeatures': serializer.toJson<bool>(aiFeatures),
      'mealReminders': serializer.toJson<bool>(mealReminders),
      'burnReminderMinutes': serializer.toJson<int?>(burnReminderMinutes),
      'healthApps': serializer.toJson<bool>(healthApps),
      'healthWeight': serializer.toJson<bool>(healthWeight),
      'shareWorkoutsFrom': serializer.toJson<String?>(shareWorkoutsFrom),
      'shareWeightsFrom': serializer.toJson<String?>(shareWeightsFrom),
      'stepGoal': serializer.toJson<int?>(stepGoal),
      'burnGoal': serializer.toJson<int?>(burnGoal),
      'burnGoalWeekly': serializer.toJson<bool>(burnGoalWeekly),
      'homeOrder': serializer.toJson<String?>(homeOrder),
      'planRotates': serializer.toJson<bool>(planRotates),
      'trainingReminderMinutes': serializer.toJson<int?>(
        trainingReminderMinutes,
      ),
      'measureReminderMinutes': serializer.toJson<int?>(measureReminderMinutes),
      'updateCheckDay': serializer.toJson<String?>(updateCheckDay),
      'equipment': serializer.toJson<String?>(equipment),
      'platesKg': serializer.toJson<String?>(platesKg),
      'platesLb': serializer.toJson<String?>(platesLb),
      'muscleSetsMin': serializer.toJson<int?>(muscleSetsMin),
      'muscleSetsMax': serializer.toJson<int?>(muscleSetsMax),
      'proteinGoal': serializer.toJson<int?>(proteinGoal),
      'leftOut': serializer.toJson<String?>(leftOut),
      'productLookups': serializer.toJson<bool>(productLookups),
      'measuredNeeds': serializer.toJson<bool>(measuredNeeds),
    };
  }

  SettingsRow copyWith({
    int? id,
    bool? darkMode,
    bool? setupDone,
    Value<bool?> solidCards = const Value.absent(),
    bool? useLbs,
    Value<double?> weightGoalKg = const Value.absent(),
    Value<int?> calorieGoal = const Value.absent(),
    Value<int?> reminderMinutes = const Value.absent(),
    bool? aiFeatures,
    bool? mealReminders,
    Value<int?> burnReminderMinutes = const Value.absent(),
    bool? healthApps,
    bool? healthWeight,
    Value<String?> shareWorkoutsFrom = const Value.absent(),
    Value<String?> shareWeightsFrom = const Value.absent(),
    Value<int?> stepGoal = const Value.absent(),
    Value<int?> burnGoal = const Value.absent(),
    bool? burnGoalWeekly,
    Value<String?> homeOrder = const Value.absent(),
    bool? planRotates,
    Value<int?> trainingReminderMinutes = const Value.absent(),
    Value<int?> measureReminderMinutes = const Value.absent(),
    Value<String?> updateCheckDay = const Value.absent(),
    Value<String?> equipment = const Value.absent(),
    Value<String?> platesKg = const Value.absent(),
    Value<String?> platesLb = const Value.absent(),
    Value<int?> muscleSetsMin = const Value.absent(),
    Value<int?> muscleSetsMax = const Value.absent(),
    Value<int?> proteinGoal = const Value.absent(),
    Value<String?> leftOut = const Value.absent(),
    bool? productLookups,
    bool? measuredNeeds,
  }) => SettingsRow(
    id: id ?? this.id,
    darkMode: darkMode ?? this.darkMode,
    setupDone: setupDone ?? this.setupDone,
    solidCards: solidCards.present ? solidCards.value : this.solidCards,
    useLbs: useLbs ?? this.useLbs,
    weightGoalKg: weightGoalKg.present ? weightGoalKg.value : this.weightGoalKg,
    calorieGoal: calorieGoal.present ? calorieGoal.value : this.calorieGoal,
    reminderMinutes: reminderMinutes.present
        ? reminderMinutes.value
        : this.reminderMinutes,
    aiFeatures: aiFeatures ?? this.aiFeatures,
    mealReminders: mealReminders ?? this.mealReminders,
    burnReminderMinutes: burnReminderMinutes.present
        ? burnReminderMinutes.value
        : this.burnReminderMinutes,
    healthApps: healthApps ?? this.healthApps,
    healthWeight: healthWeight ?? this.healthWeight,
    shareWorkoutsFrom: shareWorkoutsFrom.present
        ? shareWorkoutsFrom.value
        : this.shareWorkoutsFrom,
    shareWeightsFrom: shareWeightsFrom.present
        ? shareWeightsFrom.value
        : this.shareWeightsFrom,
    stepGoal: stepGoal.present ? stepGoal.value : this.stepGoal,
    burnGoal: burnGoal.present ? burnGoal.value : this.burnGoal,
    burnGoalWeekly: burnGoalWeekly ?? this.burnGoalWeekly,
    homeOrder: homeOrder.present ? homeOrder.value : this.homeOrder,
    planRotates: planRotates ?? this.planRotates,
    trainingReminderMinutes: trainingReminderMinutes.present
        ? trainingReminderMinutes.value
        : this.trainingReminderMinutes,
    measureReminderMinutes: measureReminderMinutes.present
        ? measureReminderMinutes.value
        : this.measureReminderMinutes,
    updateCheckDay: updateCheckDay.present
        ? updateCheckDay.value
        : this.updateCheckDay,
    equipment: equipment.present ? equipment.value : this.equipment,
    platesKg: platesKg.present ? platesKg.value : this.platesKg,
    platesLb: platesLb.present ? platesLb.value : this.platesLb,
    muscleSetsMin: muscleSetsMin.present
        ? muscleSetsMin.value
        : this.muscleSetsMin,
    muscleSetsMax: muscleSetsMax.present
        ? muscleSetsMax.value
        : this.muscleSetsMax,
    proteinGoal: proteinGoal.present ? proteinGoal.value : this.proteinGoal,
    leftOut: leftOut.present ? leftOut.value : this.leftOut,
    productLookups: productLookups ?? this.productLookups,
    measuredNeeds: measuredNeeds ?? this.measuredNeeds,
  );
  SettingsRow copyWithCompanion(SettingsCompanion data) {
    return SettingsRow(
      id: data.id.present ? data.id.value : this.id,
      darkMode: data.darkMode.present ? data.darkMode.value : this.darkMode,
      setupDone: data.setupDone.present ? data.setupDone.value : this.setupDone,
      solidCards: data.solidCards.present
          ? data.solidCards.value
          : this.solidCards,
      useLbs: data.useLbs.present ? data.useLbs.value : this.useLbs,
      weightGoalKg: data.weightGoalKg.present
          ? data.weightGoalKg.value
          : this.weightGoalKg,
      calorieGoal: data.calorieGoal.present
          ? data.calorieGoal.value
          : this.calorieGoal,
      reminderMinutes: data.reminderMinutes.present
          ? data.reminderMinutes.value
          : this.reminderMinutes,
      aiFeatures: data.aiFeatures.present
          ? data.aiFeatures.value
          : this.aiFeatures,
      mealReminders: data.mealReminders.present
          ? data.mealReminders.value
          : this.mealReminders,
      burnReminderMinutes: data.burnReminderMinutes.present
          ? data.burnReminderMinutes.value
          : this.burnReminderMinutes,
      healthApps: data.healthApps.present
          ? data.healthApps.value
          : this.healthApps,
      healthWeight: data.healthWeight.present
          ? data.healthWeight.value
          : this.healthWeight,
      shareWorkoutsFrom: data.shareWorkoutsFrom.present
          ? data.shareWorkoutsFrom.value
          : this.shareWorkoutsFrom,
      shareWeightsFrom: data.shareWeightsFrom.present
          ? data.shareWeightsFrom.value
          : this.shareWeightsFrom,
      stepGoal: data.stepGoal.present ? data.stepGoal.value : this.stepGoal,
      burnGoal: data.burnGoal.present ? data.burnGoal.value : this.burnGoal,
      burnGoalWeekly: data.burnGoalWeekly.present
          ? data.burnGoalWeekly.value
          : this.burnGoalWeekly,
      homeOrder: data.homeOrder.present ? data.homeOrder.value : this.homeOrder,
      planRotates: data.planRotates.present
          ? data.planRotates.value
          : this.planRotates,
      trainingReminderMinutes: data.trainingReminderMinutes.present
          ? data.trainingReminderMinutes.value
          : this.trainingReminderMinutes,
      measureReminderMinutes: data.measureReminderMinutes.present
          ? data.measureReminderMinutes.value
          : this.measureReminderMinutes,
      updateCheckDay: data.updateCheckDay.present
          ? data.updateCheckDay.value
          : this.updateCheckDay,
      equipment: data.equipment.present ? data.equipment.value : this.equipment,
      platesKg: data.platesKg.present ? data.platesKg.value : this.platesKg,
      platesLb: data.platesLb.present ? data.platesLb.value : this.platesLb,
      muscleSetsMin: data.muscleSetsMin.present
          ? data.muscleSetsMin.value
          : this.muscleSetsMin,
      muscleSetsMax: data.muscleSetsMax.present
          ? data.muscleSetsMax.value
          : this.muscleSetsMax,
      proteinGoal: data.proteinGoal.present
          ? data.proteinGoal.value
          : this.proteinGoal,
      leftOut: data.leftOut.present ? data.leftOut.value : this.leftOut,
      productLookups: data.productLookups.present
          ? data.productLookups.value
          : this.productLookups,
      measuredNeeds: data.measuredNeeds.present
          ? data.measuredNeeds.value
          : this.measuredNeeds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsRow(')
          ..write('id: $id, ')
          ..write('darkMode: $darkMode, ')
          ..write('setupDone: $setupDone, ')
          ..write('solidCards: $solidCards, ')
          ..write('useLbs: $useLbs, ')
          ..write('weightGoalKg: $weightGoalKg, ')
          ..write('calorieGoal: $calorieGoal, ')
          ..write('reminderMinutes: $reminderMinutes, ')
          ..write('aiFeatures: $aiFeatures, ')
          ..write('mealReminders: $mealReminders, ')
          ..write('burnReminderMinutes: $burnReminderMinutes, ')
          ..write('healthApps: $healthApps, ')
          ..write('healthWeight: $healthWeight, ')
          ..write('shareWorkoutsFrom: $shareWorkoutsFrom, ')
          ..write('shareWeightsFrom: $shareWeightsFrom, ')
          ..write('stepGoal: $stepGoal, ')
          ..write('burnGoal: $burnGoal, ')
          ..write('burnGoalWeekly: $burnGoalWeekly, ')
          ..write('homeOrder: $homeOrder, ')
          ..write('planRotates: $planRotates, ')
          ..write('trainingReminderMinutes: $trainingReminderMinutes, ')
          ..write('measureReminderMinutes: $measureReminderMinutes, ')
          ..write('updateCheckDay: $updateCheckDay, ')
          ..write('equipment: $equipment, ')
          ..write('platesKg: $platesKg, ')
          ..write('platesLb: $platesLb, ')
          ..write('muscleSetsMin: $muscleSetsMin, ')
          ..write('muscleSetsMax: $muscleSetsMax, ')
          ..write('proteinGoal: $proteinGoal, ')
          ..write('leftOut: $leftOut, ')
          ..write('productLookups: $productLookups, ')
          ..write('measuredNeeds: $measuredNeeds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    darkMode,
    setupDone,
    solidCards,
    useLbs,
    weightGoalKg,
    calorieGoal,
    reminderMinutes,
    aiFeatures,
    mealReminders,
    burnReminderMinutes,
    healthApps,
    healthWeight,
    shareWorkoutsFrom,
    shareWeightsFrom,
    stepGoal,
    burnGoal,
    burnGoalWeekly,
    homeOrder,
    planRotates,
    trainingReminderMinutes,
    measureReminderMinutes,
    updateCheckDay,
    equipment,
    platesKg,
    platesLb,
    muscleSetsMin,
    muscleSetsMax,
    proteinGoal,
    leftOut,
    productLookups,
    measuredNeeds,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingsRow &&
          other.id == this.id &&
          other.darkMode == this.darkMode &&
          other.setupDone == this.setupDone &&
          other.solidCards == this.solidCards &&
          other.useLbs == this.useLbs &&
          other.weightGoalKg == this.weightGoalKg &&
          other.calorieGoal == this.calorieGoal &&
          other.reminderMinutes == this.reminderMinutes &&
          other.aiFeatures == this.aiFeatures &&
          other.mealReminders == this.mealReminders &&
          other.burnReminderMinutes == this.burnReminderMinutes &&
          other.healthApps == this.healthApps &&
          other.healthWeight == this.healthWeight &&
          other.shareWorkoutsFrom == this.shareWorkoutsFrom &&
          other.shareWeightsFrom == this.shareWeightsFrom &&
          other.stepGoal == this.stepGoal &&
          other.burnGoal == this.burnGoal &&
          other.burnGoalWeekly == this.burnGoalWeekly &&
          other.homeOrder == this.homeOrder &&
          other.planRotates == this.planRotates &&
          other.trainingReminderMinutes == this.trainingReminderMinutes &&
          other.measureReminderMinutes == this.measureReminderMinutes &&
          other.updateCheckDay == this.updateCheckDay &&
          other.equipment == this.equipment &&
          other.platesKg == this.platesKg &&
          other.platesLb == this.platesLb &&
          other.muscleSetsMin == this.muscleSetsMin &&
          other.muscleSetsMax == this.muscleSetsMax &&
          other.proteinGoal == this.proteinGoal &&
          other.leftOut == this.leftOut &&
          other.productLookups == this.productLookups &&
          other.measuredNeeds == this.measuredNeeds);
}

class SettingsCompanion extends UpdateCompanion<SettingsRow> {
  final Value<int> id;
  final Value<bool> darkMode;
  final Value<bool> setupDone;
  final Value<bool?> solidCards;
  final Value<bool> useLbs;
  final Value<double?> weightGoalKg;
  final Value<int?> calorieGoal;
  final Value<int?> reminderMinutes;
  final Value<bool> aiFeatures;
  final Value<bool> mealReminders;
  final Value<int?> burnReminderMinutes;
  final Value<bool> healthApps;
  final Value<bool> healthWeight;
  final Value<String?> shareWorkoutsFrom;
  final Value<String?> shareWeightsFrom;
  final Value<int?> stepGoal;
  final Value<int?> burnGoal;
  final Value<bool> burnGoalWeekly;
  final Value<String?> homeOrder;
  final Value<bool> planRotates;
  final Value<int?> trainingReminderMinutes;
  final Value<int?> measureReminderMinutes;
  final Value<String?> updateCheckDay;
  final Value<String?> equipment;
  final Value<String?> platesKg;
  final Value<String?> platesLb;
  final Value<int?> muscleSetsMin;
  final Value<int?> muscleSetsMax;
  final Value<int?> proteinGoal;
  final Value<String?> leftOut;
  final Value<bool> productLookups;
  final Value<bool> measuredNeeds;
  const SettingsCompanion({
    this.id = const Value.absent(),
    this.darkMode = const Value.absent(),
    this.setupDone = const Value.absent(),
    this.solidCards = const Value.absent(),
    this.useLbs = const Value.absent(),
    this.weightGoalKg = const Value.absent(),
    this.calorieGoal = const Value.absent(),
    this.reminderMinutes = const Value.absent(),
    this.aiFeatures = const Value.absent(),
    this.mealReminders = const Value.absent(),
    this.burnReminderMinutes = const Value.absent(),
    this.healthApps = const Value.absent(),
    this.healthWeight = const Value.absent(),
    this.shareWorkoutsFrom = const Value.absent(),
    this.shareWeightsFrom = const Value.absent(),
    this.stepGoal = const Value.absent(),
    this.burnGoal = const Value.absent(),
    this.burnGoalWeekly = const Value.absent(),
    this.homeOrder = const Value.absent(),
    this.planRotates = const Value.absent(),
    this.trainingReminderMinutes = const Value.absent(),
    this.measureReminderMinutes = const Value.absent(),
    this.updateCheckDay = const Value.absent(),
    this.equipment = const Value.absent(),
    this.platesKg = const Value.absent(),
    this.platesLb = const Value.absent(),
    this.muscleSetsMin = const Value.absent(),
    this.muscleSetsMax = const Value.absent(),
    this.proteinGoal = const Value.absent(),
    this.leftOut = const Value.absent(),
    this.productLookups = const Value.absent(),
    this.measuredNeeds = const Value.absent(),
  });
  SettingsCompanion.insert({
    this.id = const Value.absent(),
    this.darkMode = const Value.absent(),
    this.setupDone = const Value.absent(),
    this.solidCards = const Value.absent(),
    this.useLbs = const Value.absent(),
    this.weightGoalKg = const Value.absent(),
    this.calorieGoal = const Value.absent(),
    this.reminderMinutes = const Value.absent(),
    this.aiFeatures = const Value.absent(),
    this.mealReminders = const Value.absent(),
    this.burnReminderMinutes = const Value.absent(),
    this.healthApps = const Value.absent(),
    this.healthWeight = const Value.absent(),
    this.shareWorkoutsFrom = const Value.absent(),
    this.shareWeightsFrom = const Value.absent(),
    this.stepGoal = const Value.absent(),
    this.burnGoal = const Value.absent(),
    this.burnGoalWeekly = const Value.absent(),
    this.homeOrder = const Value.absent(),
    this.planRotates = const Value.absent(),
    this.trainingReminderMinutes = const Value.absent(),
    this.measureReminderMinutes = const Value.absent(),
    this.updateCheckDay = const Value.absent(),
    this.equipment = const Value.absent(),
    this.platesKg = const Value.absent(),
    this.platesLb = const Value.absent(),
    this.muscleSetsMin = const Value.absent(),
    this.muscleSetsMax = const Value.absent(),
    this.proteinGoal = const Value.absent(),
    this.leftOut = const Value.absent(),
    this.productLookups = const Value.absent(),
    this.measuredNeeds = const Value.absent(),
  });
  static Insertable<SettingsRow> custom({
    Expression<int>? id,
    Expression<bool>? darkMode,
    Expression<bool>? setupDone,
    Expression<bool>? solidCards,
    Expression<bool>? useLbs,
    Expression<double>? weightGoalKg,
    Expression<int>? calorieGoal,
    Expression<int>? reminderMinutes,
    Expression<bool>? aiFeatures,
    Expression<bool>? mealReminders,
    Expression<int>? burnReminderMinutes,
    Expression<bool>? healthApps,
    Expression<bool>? healthWeight,
    Expression<String>? shareWorkoutsFrom,
    Expression<String>? shareWeightsFrom,
    Expression<int>? stepGoal,
    Expression<int>? burnGoal,
    Expression<bool>? burnGoalWeekly,
    Expression<String>? homeOrder,
    Expression<bool>? planRotates,
    Expression<int>? trainingReminderMinutes,
    Expression<int>? measureReminderMinutes,
    Expression<String>? updateCheckDay,
    Expression<String>? equipment,
    Expression<String>? platesKg,
    Expression<String>? platesLb,
    Expression<int>? muscleSetsMin,
    Expression<int>? muscleSetsMax,
    Expression<int>? proteinGoal,
    Expression<String>? leftOut,
    Expression<bool>? productLookups,
    Expression<bool>? measuredNeeds,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (darkMode != null) 'dark_mode': darkMode,
      if (setupDone != null) 'setup_done': setupDone,
      if (solidCards != null) 'solid_cards': solidCards,
      if (useLbs != null) 'use_lbs': useLbs,
      if (weightGoalKg != null) 'weight_goal_kg': weightGoalKg,
      if (calorieGoal != null) 'calorie_goal': calorieGoal,
      if (reminderMinutes != null) 'reminder_minutes': reminderMinutes,
      if (aiFeatures != null) 'ai_features': aiFeatures,
      if (mealReminders != null) 'meal_reminders': mealReminders,
      if (burnReminderMinutes != null)
        'burn_reminder_minutes': burnReminderMinutes,
      if (healthApps != null) 'health_apps': healthApps,
      if (healthWeight != null) 'health_weight': healthWeight,
      if (shareWorkoutsFrom != null) 'share_workouts_from': shareWorkoutsFrom,
      if (shareWeightsFrom != null) 'share_weights_from': shareWeightsFrom,
      if (stepGoal != null) 'step_goal': stepGoal,
      if (burnGoal != null) 'burn_goal': burnGoal,
      if (burnGoalWeekly != null) 'burn_goal_weekly': burnGoalWeekly,
      if (homeOrder != null) 'home_order': homeOrder,
      if (planRotates != null) 'plan_rotates': planRotates,
      if (trainingReminderMinutes != null)
        'training_reminder_minutes': trainingReminderMinutes,
      if (measureReminderMinutes != null)
        'measure_reminder_minutes': measureReminderMinutes,
      if (updateCheckDay != null) 'update_check_day': updateCheckDay,
      if (equipment != null) 'equipment': equipment,
      if (platesKg != null) 'plates_kg': platesKg,
      if (platesLb != null) 'plates_lb': platesLb,
      if (muscleSetsMin != null) 'muscle_sets_min': muscleSetsMin,
      if (muscleSetsMax != null) 'muscle_sets_max': muscleSetsMax,
      if (proteinGoal != null) 'protein_goal': proteinGoal,
      if (leftOut != null) 'left_out': leftOut,
      if (productLookups != null) 'product_lookups': productLookups,
      if (measuredNeeds != null) 'measured_needs': measuredNeeds,
    });
  }

  SettingsCompanion copyWith({
    Value<int>? id,
    Value<bool>? darkMode,
    Value<bool>? setupDone,
    Value<bool?>? solidCards,
    Value<bool>? useLbs,
    Value<double?>? weightGoalKg,
    Value<int?>? calorieGoal,
    Value<int?>? reminderMinutes,
    Value<bool>? aiFeatures,
    Value<bool>? mealReminders,
    Value<int?>? burnReminderMinutes,
    Value<bool>? healthApps,
    Value<bool>? healthWeight,
    Value<String?>? shareWorkoutsFrom,
    Value<String?>? shareWeightsFrom,
    Value<int?>? stepGoal,
    Value<int?>? burnGoal,
    Value<bool>? burnGoalWeekly,
    Value<String?>? homeOrder,
    Value<bool>? planRotates,
    Value<int?>? trainingReminderMinutes,
    Value<int?>? measureReminderMinutes,
    Value<String?>? updateCheckDay,
    Value<String?>? equipment,
    Value<String?>? platesKg,
    Value<String?>? platesLb,
    Value<int?>? muscleSetsMin,
    Value<int?>? muscleSetsMax,
    Value<int?>? proteinGoal,
    Value<String?>? leftOut,
    Value<bool>? productLookups,
    Value<bool>? measuredNeeds,
  }) {
    return SettingsCompanion(
      id: id ?? this.id,
      darkMode: darkMode ?? this.darkMode,
      setupDone: setupDone ?? this.setupDone,
      solidCards: solidCards ?? this.solidCards,
      useLbs: useLbs ?? this.useLbs,
      weightGoalKg: weightGoalKg ?? this.weightGoalKg,
      calorieGoal: calorieGoal ?? this.calorieGoal,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      aiFeatures: aiFeatures ?? this.aiFeatures,
      mealReminders: mealReminders ?? this.mealReminders,
      burnReminderMinutes: burnReminderMinutes ?? this.burnReminderMinutes,
      healthApps: healthApps ?? this.healthApps,
      healthWeight: healthWeight ?? this.healthWeight,
      shareWorkoutsFrom: shareWorkoutsFrom ?? this.shareWorkoutsFrom,
      shareWeightsFrom: shareWeightsFrom ?? this.shareWeightsFrom,
      stepGoal: stepGoal ?? this.stepGoal,
      burnGoal: burnGoal ?? this.burnGoal,
      burnGoalWeekly: burnGoalWeekly ?? this.burnGoalWeekly,
      homeOrder: homeOrder ?? this.homeOrder,
      planRotates: planRotates ?? this.planRotates,
      trainingReminderMinutes:
          trainingReminderMinutes ?? this.trainingReminderMinutes,
      measureReminderMinutes:
          measureReminderMinutes ?? this.measureReminderMinutes,
      updateCheckDay: updateCheckDay ?? this.updateCheckDay,
      equipment: equipment ?? this.equipment,
      platesKg: platesKg ?? this.platesKg,
      platesLb: platesLb ?? this.platesLb,
      muscleSetsMin: muscleSetsMin ?? this.muscleSetsMin,
      muscleSetsMax: muscleSetsMax ?? this.muscleSetsMax,
      proteinGoal: proteinGoal ?? this.proteinGoal,
      leftOut: leftOut ?? this.leftOut,
      productLookups: productLookups ?? this.productLookups,
      measuredNeeds: measuredNeeds ?? this.measuredNeeds,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (darkMode.present) {
      map['dark_mode'] = Variable<bool>(darkMode.value);
    }
    if (setupDone.present) {
      map['setup_done'] = Variable<bool>(setupDone.value);
    }
    if (solidCards.present) {
      map['solid_cards'] = Variable<bool>(solidCards.value);
    }
    if (useLbs.present) {
      map['use_lbs'] = Variable<bool>(useLbs.value);
    }
    if (weightGoalKg.present) {
      map['weight_goal_kg'] = Variable<double>(weightGoalKg.value);
    }
    if (calorieGoal.present) {
      map['calorie_goal'] = Variable<int>(calorieGoal.value);
    }
    if (reminderMinutes.present) {
      map['reminder_minutes'] = Variable<int>(reminderMinutes.value);
    }
    if (aiFeatures.present) {
      map['ai_features'] = Variable<bool>(aiFeatures.value);
    }
    if (mealReminders.present) {
      map['meal_reminders'] = Variable<bool>(mealReminders.value);
    }
    if (burnReminderMinutes.present) {
      map['burn_reminder_minutes'] = Variable<int>(burnReminderMinutes.value);
    }
    if (healthApps.present) {
      map['health_apps'] = Variable<bool>(healthApps.value);
    }
    if (healthWeight.present) {
      map['health_weight'] = Variable<bool>(healthWeight.value);
    }
    if (shareWorkoutsFrom.present) {
      map['share_workouts_from'] = Variable<String>(shareWorkoutsFrom.value);
    }
    if (shareWeightsFrom.present) {
      map['share_weights_from'] = Variable<String>(shareWeightsFrom.value);
    }
    if (stepGoal.present) {
      map['step_goal'] = Variable<int>(stepGoal.value);
    }
    if (burnGoal.present) {
      map['burn_goal'] = Variable<int>(burnGoal.value);
    }
    if (burnGoalWeekly.present) {
      map['burn_goal_weekly'] = Variable<bool>(burnGoalWeekly.value);
    }
    if (homeOrder.present) {
      map['home_order'] = Variable<String>(homeOrder.value);
    }
    if (planRotates.present) {
      map['plan_rotates'] = Variable<bool>(planRotates.value);
    }
    if (trainingReminderMinutes.present) {
      map['training_reminder_minutes'] = Variable<int>(
        trainingReminderMinutes.value,
      );
    }
    if (measureReminderMinutes.present) {
      map['measure_reminder_minutes'] = Variable<int>(
        measureReminderMinutes.value,
      );
    }
    if (updateCheckDay.present) {
      map['update_check_day'] = Variable<String>(updateCheckDay.value);
    }
    if (equipment.present) {
      map['equipment'] = Variable<String>(equipment.value);
    }
    if (platesKg.present) {
      map['plates_kg'] = Variable<String>(platesKg.value);
    }
    if (platesLb.present) {
      map['plates_lb'] = Variable<String>(platesLb.value);
    }
    if (muscleSetsMin.present) {
      map['muscle_sets_min'] = Variable<int>(muscleSetsMin.value);
    }
    if (muscleSetsMax.present) {
      map['muscle_sets_max'] = Variable<int>(muscleSetsMax.value);
    }
    if (proteinGoal.present) {
      map['protein_goal'] = Variable<int>(proteinGoal.value);
    }
    if (leftOut.present) {
      map['left_out'] = Variable<String>(leftOut.value);
    }
    if (productLookups.present) {
      map['product_lookups'] = Variable<bool>(productLookups.value);
    }
    if (measuredNeeds.present) {
      map['measured_needs'] = Variable<bool>(measuredNeeds.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('id: $id, ')
          ..write('darkMode: $darkMode, ')
          ..write('setupDone: $setupDone, ')
          ..write('solidCards: $solidCards, ')
          ..write('useLbs: $useLbs, ')
          ..write('weightGoalKg: $weightGoalKg, ')
          ..write('calorieGoal: $calorieGoal, ')
          ..write('reminderMinutes: $reminderMinutes, ')
          ..write('aiFeatures: $aiFeatures, ')
          ..write('mealReminders: $mealReminders, ')
          ..write('burnReminderMinutes: $burnReminderMinutes, ')
          ..write('healthApps: $healthApps, ')
          ..write('healthWeight: $healthWeight, ')
          ..write('shareWorkoutsFrom: $shareWorkoutsFrom, ')
          ..write('shareWeightsFrom: $shareWeightsFrom, ')
          ..write('stepGoal: $stepGoal, ')
          ..write('burnGoal: $burnGoal, ')
          ..write('burnGoalWeekly: $burnGoalWeekly, ')
          ..write('homeOrder: $homeOrder, ')
          ..write('planRotates: $planRotates, ')
          ..write('trainingReminderMinutes: $trainingReminderMinutes, ')
          ..write('measureReminderMinutes: $measureReminderMinutes, ')
          ..write('updateCheckDay: $updateCheckDay, ')
          ..write('equipment: $equipment, ')
          ..write('platesKg: $platesKg, ')
          ..write('platesLb: $platesLb, ')
          ..write('muscleSetsMin: $muscleSetsMin, ')
          ..write('muscleSetsMax: $muscleSetsMax, ')
          ..write('proteinGoal: $proteinGoal, ')
          ..write('leftOut: $leftOut, ')
          ..write('productLookups: $productLookups, ')
          ..write('measuredNeeds: $measuredNeeds')
          ..write(')'))
        .toString();
  }
}

class $WeightsTable extends Weights with TableInfo<$WeightsTable, WeightRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeightsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appMeta = const VerificationMeta('app');
  @override
  late final GeneratedColumn<String> app = GeneratedColumn<String>(
    'app',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [day, weightKg, app];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weights';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeightRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('app')) {
      context.handle(
        _appMeta,
        app.isAcceptableOrUnknown(data['app']!, _appMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  WeightRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeightRow(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      )!,
      app: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app'],
      ),
    );
  }

  @override
  $WeightsTable createAlias(String alias) {
    return $WeightsTable(attachedDatabase, alias);
  }
}

class WeightRow extends DataClass implements Insertable<WeightRow> {
  final String day;
  final double weightKg;
  final String? app;
  const WeightRow({required this.day, required this.weightKg, this.app});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['weight_kg'] = Variable<double>(weightKg);
    if (!nullToAbsent || app != null) {
      map['app'] = Variable<String>(app);
    }
    return map;
  }

  WeightsCompanion toCompanion(bool nullToAbsent) {
    return WeightsCompanion(
      day: Value(day),
      weightKg: Value(weightKg),
      app: app == null && nullToAbsent ? const Value.absent() : Value(app),
    );
  }

  factory WeightRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeightRow(
      day: serializer.fromJson<String>(json['day']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      app: serializer.fromJson<String?>(json['app']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'weightKg': serializer.toJson<double>(weightKg),
      'app': serializer.toJson<String?>(app),
    };
  }

  WeightRow copyWith({
    String? day,
    double? weightKg,
    Value<String?> app = const Value.absent(),
  }) => WeightRow(
    day: day ?? this.day,
    weightKg: weightKg ?? this.weightKg,
    app: app.present ? app.value : this.app,
  );
  WeightRow copyWithCompanion(WeightsCompanion data) {
    return WeightRow(
      day: data.day.present ? data.day.value : this.day,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      app: data.app.present ? data.app.value : this.app,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeightRow(')
          ..write('day: $day, ')
          ..write('weightKg: $weightKg, ')
          ..write('app: $app')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, weightKg, app);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeightRow &&
          other.day == this.day &&
          other.weightKg == this.weightKg &&
          other.app == this.app);
}

class WeightsCompanion extends UpdateCompanion<WeightRow> {
  final Value<String> day;
  final Value<double> weightKg;
  final Value<String?> app;
  final Value<int> rowid;
  const WeightsCompanion({
    this.day = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.app = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WeightsCompanion.insert({
    required String day,
    required double weightKg,
    this.app = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       weightKg = Value(weightKg);
  static Insertable<WeightRow> custom({
    Expression<String>? day,
    Expression<double>? weightKg,
    Expression<String>? app,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (weightKg != null) 'weight_kg': weightKg,
      if (app != null) 'app': app,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WeightsCompanion copyWith({
    Value<String>? day,
    Value<double>? weightKg,
    Value<String?>? app,
    Value<int>? rowid,
  }) {
    return WeightsCompanion(
      day: day ?? this.day,
      weightKg: weightKg ?? this.weightKg,
      app: app ?? this.app,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (app.present) {
      map['app'] = Variable<String>(app.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeightsCompanion(')
          ..write('day: $day, ')
          ..write('weightKg: $weightKg, ')
          ..write('app: $app, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TemplatesTable extends Templates
    with TableInfo<$TemplatesTable, TemplateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TemplatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<TemplateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TemplateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TemplateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TemplatesTable createAlias(String alias) {
    return $TemplatesTable(attachedDatabase, alias);
  }
}

class TemplateRow extends DataClass implements Insertable<TemplateRow> {
  final String id;
  final String name;
  final DateTime createdAt;
  const TemplateRow({
    required this.id,
    required this.name,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TemplatesCompanion toCompanion(bool nullToAbsent) {
    return TemplatesCompanion(
      id: Value(id),
      name: Value(name),
      createdAt: Value(createdAt),
    );
  }

  factory TemplateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TemplateRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  TemplateRow copyWith({String? id, String? name, DateTime? createdAt}) =>
      TemplateRow(
        id: id ?? this.id,
        name: name ?? this.name,
        createdAt: createdAt ?? this.createdAt,
      );
  TemplateRow copyWithCompanion(TemplatesCompanion data) {
    return TemplateRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TemplateRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TemplateRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAt == this.createdAt);
}

class TemplatesCompanion extends UpdateCompanion<TemplateRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const TemplatesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TemplatesCompanion.insert({
    required String id,
    required String name,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<TemplateRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TemplatesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return TemplatesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TemplatesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TemplateExercisesTable extends TemplateExercises
    with TableInfo<$TemplateExercisesTable, TemplateExerciseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TemplateExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES templates (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<String> target = GeneratedColumn<String>(
    'target',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supersetMeta = const VerificationMeta(
    'superset',
  );
  @override
  late final GeneratedColumn<bool> superset = GeneratedColumn<bool>(
    'superset',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("superset" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    templateId,
    position,
    exerciseId,
    name,
    target,
    superset,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'template_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<TemplateExerciseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_templateIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    }
    if (data.containsKey('superset')) {
      context.handle(
        _supersetMeta,
        superset.isAcceptableOrUnknown(data['superset']!, _supersetMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {templateId, position};
  @override
  TemplateExerciseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TemplateExerciseRow(
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target'],
      ),
      superset: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}superset'],
      )!,
    );
  }

  @override
  $TemplateExercisesTable createAlias(String alias) {
    return $TemplateExercisesTable(attachedDatabase, alias);
  }
}

class TemplateExerciseRow extends DataClass
    implements Insertable<TemplateExerciseRow> {
  final String templateId;
  final int position;
  final String exerciseId;
  final String name;
  final String? target;
  final bool superset;
  const TemplateExerciseRow({
    required this.templateId,
    required this.position,
    required this.exerciseId,
    required this.name,
    this.target,
    required this.superset,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['template_id'] = Variable<String>(templateId);
    map['position'] = Variable<int>(position);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || target != null) {
      map['target'] = Variable<String>(target);
    }
    map['superset'] = Variable<bool>(superset);
    return map;
  }

  TemplateExercisesCompanion toCompanion(bool nullToAbsent) {
    return TemplateExercisesCompanion(
      templateId: Value(templateId),
      position: Value(position),
      exerciseId: Value(exerciseId),
      name: Value(name),
      target: target == null && nullToAbsent
          ? const Value.absent()
          : Value(target),
      superset: Value(superset),
    );
  }

  factory TemplateExerciseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TemplateExerciseRow(
      templateId: serializer.fromJson<String>(json['templateId']),
      position: serializer.fromJson<int>(json['position']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      name: serializer.fromJson<String>(json['name']),
      target: serializer.fromJson<String?>(json['target']),
      superset: serializer.fromJson<bool>(json['superset']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'templateId': serializer.toJson<String>(templateId),
      'position': serializer.toJson<int>(position),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'name': serializer.toJson<String>(name),
      'target': serializer.toJson<String?>(target),
      'superset': serializer.toJson<bool>(superset),
    };
  }

  TemplateExerciseRow copyWith({
    String? templateId,
    int? position,
    String? exerciseId,
    String? name,
    Value<String?> target = const Value.absent(),
    bool? superset,
  }) => TemplateExerciseRow(
    templateId: templateId ?? this.templateId,
    position: position ?? this.position,
    exerciseId: exerciseId ?? this.exerciseId,
    name: name ?? this.name,
    target: target.present ? target.value : this.target,
    superset: superset ?? this.superset,
  );
  TemplateExerciseRow copyWithCompanion(TemplateExercisesCompanion data) {
    return TemplateExerciseRow(
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      position: data.position.present ? data.position.value : this.position,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      name: data.name.present ? data.name.value : this.name,
      target: data.target.present ? data.target.value : this.target,
      superset: data.superset.present ? data.superset.value : this.superset,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TemplateExerciseRow(')
          ..write('templateId: $templateId, ')
          ..write('position: $position, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('name: $name, ')
          ..write('target: $target, ')
          ..write('superset: $superset')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(templateId, position, exerciseId, name, target, superset);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TemplateExerciseRow &&
          other.templateId == this.templateId &&
          other.position == this.position &&
          other.exerciseId == this.exerciseId &&
          other.name == this.name &&
          other.target == this.target &&
          other.superset == this.superset);
}

class TemplateExercisesCompanion extends UpdateCompanion<TemplateExerciseRow> {
  final Value<String> templateId;
  final Value<int> position;
  final Value<String> exerciseId;
  final Value<String> name;
  final Value<String?> target;
  final Value<bool> superset;
  final Value<int> rowid;
  const TemplateExercisesCompanion({
    this.templateId = const Value.absent(),
    this.position = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.name = const Value.absent(),
    this.target = const Value.absent(),
    this.superset = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TemplateExercisesCompanion.insert({
    required String templateId,
    required int position,
    required String exerciseId,
    required String name,
    this.target = const Value.absent(),
    this.superset = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : templateId = Value(templateId),
       position = Value(position),
       exerciseId = Value(exerciseId),
       name = Value(name);
  static Insertable<TemplateExerciseRow> custom({
    Expression<String>? templateId,
    Expression<int>? position,
    Expression<String>? exerciseId,
    Expression<String>? name,
    Expression<String>? target,
    Expression<bool>? superset,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (templateId != null) 'template_id': templateId,
      if (position != null) 'position': position,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (name != null) 'name': name,
      if (target != null) 'target': target,
      if (superset != null) 'superset': superset,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TemplateExercisesCompanion copyWith({
    Value<String>? templateId,
    Value<int>? position,
    Value<String>? exerciseId,
    Value<String>? name,
    Value<String?>? target,
    Value<bool>? superset,
    Value<int>? rowid,
  }) {
    return TemplateExercisesCompanion(
      templateId: templateId ?? this.templateId,
      position: position ?? this.position,
      exerciseId: exerciseId ?? this.exerciseId,
      name: name ?? this.name,
      target: target ?? this.target,
      superset: superset ?? this.superset,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (superset.present) {
      map['superset'] = Variable<bool>(superset.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TemplateExercisesCompanion(')
          ..write('templateId: $templateId, ')
          ..write('position: $position, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('name: $name, ')
          ..write('target: $target, ')
          ..write('superset: $superset, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutsTable extends Workouts
    with TableInfo<$WorkoutsTable, WorkoutRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishedMeta = const VerificationMeta(
    'finished',
  );
  @override
  late final GeneratedColumn<bool> finished = GeneratedColumn<bool>(
    'finished',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("finished" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _trainedSecondsMeta = const VerificationMeta(
    'trainedSeconds',
  );
  @override
  late final GeneratedColumn<int> trainedSeconds = GeneratedColumn<int>(
    'trained_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSetAtMeta = const VerificationMeta(
    'lastSetAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSetAt = GeneratedColumn<DateTime>(
    'last_set_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyWeightKgMeta = const VerificationMeta(
    'bodyWeightKg',
  );
  @override
  late final GeneratedColumn<double> bodyWeightKg = GeneratedColumn<double>(
    'body_weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    templateId,
    name,
    day,
    createdAt,
    finished,
    trainedSeconds,
    lastSetAt,
    note,
    bodyWeightKg,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workouts';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('finished')) {
      context.handle(
        _finishedMeta,
        finished.isAcceptableOrUnknown(data['finished']!, _finishedMeta),
      );
    }
    if (data.containsKey('trained_seconds')) {
      context.handle(
        _trainedSecondsMeta,
        trainedSeconds.isAcceptableOrUnknown(
          data['trained_seconds']!,
          _trainedSecondsMeta,
        ),
      );
    }
    if (data.containsKey('last_set_at')) {
      context.handle(
        _lastSetAtMeta,
        lastSetAt.isAcceptableOrUnknown(data['last_set_at']!, _lastSetAtMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('body_weight_kg')) {
      context.handle(
        _bodyWeightKgMeta,
        bodyWeightKg.isAcceptableOrUnknown(
          data['body_weight_kg']!,
          _bodyWeightKgMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      finished: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}finished'],
      )!,
      trainedSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}trained_seconds'],
      ),
      lastSetAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_set_at'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      bodyWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}body_weight_kg'],
      ),
    );
  }

  @override
  $WorkoutsTable createAlias(String alias) {
    return $WorkoutsTable(attachedDatabase, alias);
  }
}

class WorkoutRow extends DataClass implements Insertable<WorkoutRow> {
  final String id;
  final String? templateId;
  final String? name;
  final String day;
  final DateTime createdAt;
  final bool finished;
  final int? trainedSeconds;
  final DateTime? lastSetAt;
  final String? note;
  final double? bodyWeightKg;
  const WorkoutRow({
    required this.id,
    this.templateId,
    this.name,
    required this.day,
    required this.createdAt,
    required this.finished,
    this.trainedSeconds,
    this.lastSetAt,
    this.note,
    this.bodyWeightKg,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || templateId != null) {
      map['template_id'] = Variable<String>(templateId);
    }
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    map['day'] = Variable<String>(day);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['finished'] = Variable<bool>(finished);
    if (!nullToAbsent || trainedSeconds != null) {
      map['trained_seconds'] = Variable<int>(trainedSeconds);
    }
    if (!nullToAbsent || lastSetAt != null) {
      map['last_set_at'] = Variable<DateTime>(lastSetAt);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || bodyWeightKg != null) {
      map['body_weight_kg'] = Variable<double>(bodyWeightKg);
    }
    return map;
  }

  WorkoutsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutsCompanion(
      id: Value(id),
      templateId: templateId == null && nullToAbsent
          ? const Value.absent()
          : Value(templateId),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      day: Value(day),
      createdAt: Value(createdAt),
      finished: Value(finished),
      trainedSeconds: trainedSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(trainedSeconds),
      lastSetAt: lastSetAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSetAt),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      bodyWeightKg: bodyWeightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(bodyWeightKg),
    );
  }

  factory WorkoutRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutRow(
      id: serializer.fromJson<String>(json['id']),
      templateId: serializer.fromJson<String?>(json['templateId']),
      name: serializer.fromJson<String?>(json['name']),
      day: serializer.fromJson<String>(json['day']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      finished: serializer.fromJson<bool>(json['finished']),
      trainedSeconds: serializer.fromJson<int?>(json['trainedSeconds']),
      lastSetAt: serializer.fromJson<DateTime?>(json['lastSetAt']),
      note: serializer.fromJson<String?>(json['note']),
      bodyWeightKg: serializer.fromJson<double?>(json['bodyWeightKg']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'templateId': serializer.toJson<String?>(templateId),
      'name': serializer.toJson<String?>(name),
      'day': serializer.toJson<String>(day),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'finished': serializer.toJson<bool>(finished),
      'trainedSeconds': serializer.toJson<int?>(trainedSeconds),
      'lastSetAt': serializer.toJson<DateTime?>(lastSetAt),
      'note': serializer.toJson<String?>(note),
      'bodyWeightKg': serializer.toJson<double?>(bodyWeightKg),
    };
  }

  WorkoutRow copyWith({
    String? id,
    Value<String?> templateId = const Value.absent(),
    Value<String?> name = const Value.absent(),
    String? day,
    DateTime? createdAt,
    bool? finished,
    Value<int?> trainedSeconds = const Value.absent(),
    Value<DateTime?> lastSetAt = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<double?> bodyWeightKg = const Value.absent(),
  }) => WorkoutRow(
    id: id ?? this.id,
    templateId: templateId.present ? templateId.value : this.templateId,
    name: name.present ? name.value : this.name,
    day: day ?? this.day,
    createdAt: createdAt ?? this.createdAt,
    finished: finished ?? this.finished,
    trainedSeconds: trainedSeconds.present
        ? trainedSeconds.value
        : this.trainedSeconds,
    lastSetAt: lastSetAt.present ? lastSetAt.value : this.lastSetAt,
    note: note.present ? note.value : this.note,
    bodyWeightKg: bodyWeightKg.present ? bodyWeightKg.value : this.bodyWeightKg,
  );
  WorkoutRow copyWithCompanion(WorkoutsCompanion data) {
    return WorkoutRow(
      id: data.id.present ? data.id.value : this.id,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      name: data.name.present ? data.name.value : this.name,
      day: data.day.present ? data.day.value : this.day,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      finished: data.finished.present ? data.finished.value : this.finished,
      trainedSeconds: data.trainedSeconds.present
          ? data.trainedSeconds.value
          : this.trainedSeconds,
      lastSetAt: data.lastSetAt.present ? data.lastSetAt.value : this.lastSetAt,
      note: data.note.present ? data.note.value : this.note,
      bodyWeightKg: data.bodyWeightKg.present
          ? data.bodyWeightKg.value
          : this.bodyWeightKg,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutRow(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('name: $name, ')
          ..write('day: $day, ')
          ..write('createdAt: $createdAt, ')
          ..write('finished: $finished, ')
          ..write('trainedSeconds: $trainedSeconds, ')
          ..write('lastSetAt: $lastSetAt, ')
          ..write('note: $note, ')
          ..write('bodyWeightKg: $bodyWeightKg')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    templateId,
    name,
    day,
    createdAt,
    finished,
    trainedSeconds,
    lastSetAt,
    note,
    bodyWeightKg,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutRow &&
          other.id == this.id &&
          other.templateId == this.templateId &&
          other.name == this.name &&
          other.day == this.day &&
          other.createdAt == this.createdAt &&
          other.finished == this.finished &&
          other.trainedSeconds == this.trainedSeconds &&
          other.lastSetAt == this.lastSetAt &&
          other.note == this.note &&
          other.bodyWeightKg == this.bodyWeightKg);
}

class WorkoutsCompanion extends UpdateCompanion<WorkoutRow> {
  final Value<String> id;
  final Value<String?> templateId;
  final Value<String?> name;
  final Value<String> day;
  final Value<DateTime> createdAt;
  final Value<bool> finished;
  final Value<int?> trainedSeconds;
  final Value<DateTime?> lastSetAt;
  final Value<String?> note;
  final Value<double?> bodyWeightKg;
  final Value<int> rowid;
  const WorkoutsCompanion({
    this.id = const Value.absent(),
    this.templateId = const Value.absent(),
    this.name = const Value.absent(),
    this.day = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.finished = const Value.absent(),
    this.trainedSeconds = const Value.absent(),
    this.lastSetAt = const Value.absent(),
    this.note = const Value.absent(),
    this.bodyWeightKg = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutsCompanion.insert({
    required String id,
    this.templateId = const Value.absent(),
    this.name = const Value.absent(),
    required String day,
    required DateTime createdAt,
    this.finished = const Value.absent(),
    this.trainedSeconds = const Value.absent(),
    this.lastSetAt = const Value.absent(),
    this.note = const Value.absent(),
    this.bodyWeightKg = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       day = Value(day),
       createdAt = Value(createdAt);
  static Insertable<WorkoutRow> custom({
    Expression<String>? id,
    Expression<String>? templateId,
    Expression<String>? name,
    Expression<String>? day,
    Expression<DateTime>? createdAt,
    Expression<bool>? finished,
    Expression<int>? trainedSeconds,
    Expression<DateTime>? lastSetAt,
    Expression<String>? note,
    Expression<double>? bodyWeightKg,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (templateId != null) 'template_id': templateId,
      if (name != null) 'name': name,
      if (day != null) 'day': day,
      if (createdAt != null) 'created_at': createdAt,
      if (finished != null) 'finished': finished,
      if (trainedSeconds != null) 'trained_seconds': trainedSeconds,
      if (lastSetAt != null) 'last_set_at': lastSetAt,
      if (note != null) 'note': note,
      if (bodyWeightKg != null) 'body_weight_kg': bodyWeightKg,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutsCompanion copyWith({
    Value<String>? id,
    Value<String?>? templateId,
    Value<String?>? name,
    Value<String>? day,
    Value<DateTime>? createdAt,
    Value<bool>? finished,
    Value<int?>? trainedSeconds,
    Value<DateTime?>? lastSetAt,
    Value<String?>? note,
    Value<double?>? bodyWeightKg,
    Value<int>? rowid,
  }) {
    return WorkoutsCompanion(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      name: name ?? this.name,
      day: day ?? this.day,
      createdAt: createdAt ?? this.createdAt,
      finished: finished ?? this.finished,
      trainedSeconds: trainedSeconds ?? this.trainedSeconds,
      lastSetAt: lastSetAt ?? this.lastSetAt,
      note: note ?? this.note,
      bodyWeightKg: bodyWeightKg ?? this.bodyWeightKg,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (finished.present) {
      map['finished'] = Variable<bool>(finished.value);
    }
    if (trainedSeconds.present) {
      map['trained_seconds'] = Variable<int>(trainedSeconds.value);
    }
    if (lastSetAt.present) {
      map['last_set_at'] = Variable<DateTime>(lastSetAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (bodyWeightKg.present) {
      map['body_weight_kg'] = Variable<double>(bodyWeightKg.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutsCompanion(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('name: $name, ')
          ..write('day: $day, ')
          ..write('createdAt: $createdAt, ')
          ..write('finished: $finished, ')
          ..write('trainedSeconds: $trainedSeconds, ')
          ..write('lastSetAt: $lastSetAt, ')
          ..write('note: $note, ')
          ..write('bodyWeightKg: $bodyWeightKg, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutExercisesTable extends WorkoutExercises
    with TableInfo<$WorkoutExercisesTable, WorkoutExerciseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _workoutIdMeta = const VerificationMeta(
    'workoutId',
  );
  @override
  late final GeneratedColumn<String> workoutId = GeneratedColumn<String>(
    'workout_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workouts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<String> target = GeneratedColumn<String>(
    'target',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supersetMeta = const VerificationMeta(
    'superset',
  );
  @override
  late final GeneratedColumn<bool> superset = GeneratedColumn<bool>(
    'superset',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("superset" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    workoutId,
    position,
    exerciseId,
    name,
    createdAt,
    target,
    note,
    superset,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutExerciseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('workout_id')) {
      context.handle(
        _workoutIdMeta,
        workoutId.isAcceptableOrUnknown(data['workout_id']!, _workoutIdMeta),
      );
    } else if (isInserting) {
      context.missing(_workoutIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('superset')) {
      context.handle(
        _supersetMeta,
        superset.isAcceptableOrUnknown(data['superset']!, _supersetMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {workoutId, position},
  ];
  @override
  WorkoutExerciseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutExerciseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      workoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workout_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      superset: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}superset'],
      )!,
    );
  }

  @override
  $WorkoutExercisesTable createAlias(String alias) {
    return $WorkoutExercisesTable(attachedDatabase, alias);
  }
}

class WorkoutExerciseRow extends DataClass
    implements Insertable<WorkoutExerciseRow> {
  final int id;
  final String workoutId;
  final int position;
  final String exerciseId;
  final String name;
  final DateTime createdAt;
  final String? target;
  final String? note;
  final bool superset;
  const WorkoutExerciseRow({
    required this.id,
    required this.workoutId,
    required this.position,
    required this.exerciseId,
    required this.name,
    required this.createdAt,
    this.target,
    this.note,
    required this.superset,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['workout_id'] = Variable<String>(workoutId);
    map['position'] = Variable<int>(position);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || target != null) {
      map['target'] = Variable<String>(target);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['superset'] = Variable<bool>(superset);
    return map;
  }

  WorkoutExercisesCompanion toCompanion(bool nullToAbsent) {
    return WorkoutExercisesCompanion(
      id: Value(id),
      workoutId: Value(workoutId),
      position: Value(position),
      exerciseId: Value(exerciseId),
      name: Value(name),
      createdAt: Value(createdAt),
      target: target == null && nullToAbsent
          ? const Value.absent()
          : Value(target),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      superset: Value(superset),
    );
  }

  factory WorkoutExerciseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutExerciseRow(
      id: serializer.fromJson<int>(json['id']),
      workoutId: serializer.fromJson<String>(json['workoutId']),
      position: serializer.fromJson<int>(json['position']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      target: serializer.fromJson<String?>(json['target']),
      note: serializer.fromJson<String?>(json['note']),
      superset: serializer.fromJson<bool>(json['superset']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'workoutId': serializer.toJson<String>(workoutId),
      'position': serializer.toJson<int>(position),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'target': serializer.toJson<String?>(target),
      'note': serializer.toJson<String?>(note),
      'superset': serializer.toJson<bool>(superset),
    };
  }

  WorkoutExerciseRow copyWith({
    int? id,
    String? workoutId,
    int? position,
    String? exerciseId,
    String? name,
    DateTime? createdAt,
    Value<String?> target = const Value.absent(),
    Value<String?> note = const Value.absent(),
    bool? superset,
  }) => WorkoutExerciseRow(
    id: id ?? this.id,
    workoutId: workoutId ?? this.workoutId,
    position: position ?? this.position,
    exerciseId: exerciseId ?? this.exerciseId,
    name: name ?? this.name,
    createdAt: createdAt ?? this.createdAt,
    target: target.present ? target.value : this.target,
    note: note.present ? note.value : this.note,
    superset: superset ?? this.superset,
  );
  WorkoutExerciseRow copyWithCompanion(WorkoutExercisesCompanion data) {
    return WorkoutExerciseRow(
      id: data.id.present ? data.id.value : this.id,
      workoutId: data.workoutId.present ? data.workoutId.value : this.workoutId,
      position: data.position.present ? data.position.value : this.position,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      target: data.target.present ? data.target.value : this.target,
      note: data.note.present ? data.note.value : this.note,
      superset: data.superset.present ? data.superset.value : this.superset,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutExerciseRow(')
          ..write('id: $id, ')
          ..write('workoutId: $workoutId, ')
          ..write('position: $position, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('target: $target, ')
          ..write('note: $note, ')
          ..write('superset: $superset')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    workoutId,
    position,
    exerciseId,
    name,
    createdAt,
    target,
    note,
    superset,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutExerciseRow &&
          other.id == this.id &&
          other.workoutId == this.workoutId &&
          other.position == this.position &&
          other.exerciseId == this.exerciseId &&
          other.name == this.name &&
          other.createdAt == this.createdAt &&
          other.target == this.target &&
          other.note == this.note &&
          other.superset == this.superset);
}

class WorkoutExercisesCompanion extends UpdateCompanion<WorkoutExerciseRow> {
  final Value<int> id;
  final Value<String> workoutId;
  final Value<int> position;
  final Value<String> exerciseId;
  final Value<String> name;
  final Value<DateTime> createdAt;
  final Value<String?> target;
  final Value<String?> note;
  final Value<bool> superset;
  const WorkoutExercisesCompanion({
    this.id = const Value.absent(),
    this.workoutId = const Value.absent(),
    this.position = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.target = const Value.absent(),
    this.note = const Value.absent(),
    this.superset = const Value.absent(),
  });
  WorkoutExercisesCompanion.insert({
    this.id = const Value.absent(),
    required String workoutId,
    required int position,
    required String exerciseId,
    required String name,
    required DateTime createdAt,
    this.target = const Value.absent(),
    this.note = const Value.absent(),
    this.superset = const Value.absent(),
  }) : workoutId = Value(workoutId),
       position = Value(position),
       exerciseId = Value(exerciseId),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<WorkoutExerciseRow> custom({
    Expression<int>? id,
    Expression<String>? workoutId,
    Expression<int>? position,
    Expression<String>? exerciseId,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
    Expression<String>? target,
    Expression<String>? note,
    Expression<bool>? superset,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workoutId != null) 'workout_id': workoutId,
      if (position != null) 'position': position,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
      if (target != null) 'target': target,
      if (note != null) 'note': note,
      if (superset != null) 'superset': superset,
    });
  }

  WorkoutExercisesCompanion copyWith({
    Value<int>? id,
    Value<String>? workoutId,
    Value<int>? position,
    Value<String>? exerciseId,
    Value<String>? name,
    Value<DateTime>? createdAt,
    Value<String?>? target,
    Value<String?>? note,
    Value<bool>? superset,
  }) {
    return WorkoutExercisesCompanion(
      id: id ?? this.id,
      workoutId: workoutId ?? this.workoutId,
      position: position ?? this.position,
      exerciseId: exerciseId ?? this.exerciseId,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      target: target ?? this.target,
      note: note ?? this.note,
      superset: superset ?? this.superset,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (workoutId.present) {
      map['workout_id'] = Variable<String>(workoutId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (superset.present) {
      map['superset'] = Variable<bool>(superset.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutExercisesCompanion(')
          ..write('id: $id, ')
          ..write('workoutId: $workoutId, ')
          ..write('position: $position, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('target: $target, ')
          ..write('note: $note, ')
          ..write('superset: $superset')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSetsTable extends WorkoutSets
    with TableInfo<$WorkoutSetsTable, WorkoutSetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workoutExerciseIdMeta = const VerificationMeta(
    'workoutExerciseId',
  );
  @override
  late final GeneratedColumn<int> workoutExerciseId = GeneratedColumn<int>(
    'workout_exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_exercises (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SetKind?, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<SetKind?>($WorkoutSetsTable.$converterkindn);
  static const VerificationMeta _repsLeftMeta = const VerificationMeta(
    'repsLeft',
  );
  @override
  late final GeneratedColumn<int> repsLeft = GeneratedColumn<int>(
    'reps_left',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    workoutExerciseId,
    position,
    weightKg,
    reps,
    durationSeconds,
    kind,
    repsLeft,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_sets';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutSetRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workout_exercise_id')) {
      context.handle(
        _workoutExerciseIdMeta,
        workoutExerciseId.isAcceptableOrUnknown(
          data['workout_exercise_id']!,
          _workoutExerciseIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workoutExerciseIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    } else if (isInserting) {
      context.missing(_repsMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('reps_left')) {
      context.handle(
        _repsLeftMeta,
        repsLeft.isAcceptableOrUnknown(data['reps_left']!, _repsLeftMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workoutExerciseId, position};
  @override
  WorkoutSetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSetRow(
      workoutExerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}workout_exercise_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      ),
      kind: $WorkoutSetsTable.$converterkindn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        ),
      ),
      repsLeft: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps_left'],
      ),
    );
  }

  @override
  $WorkoutSetsTable createAlias(String alias) {
    return $WorkoutSetsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SetKind, String, String> $converterkind =
      const EnumNameConverter<SetKind>(SetKind.values);
  static JsonTypeConverter2<SetKind?, String?, String?> $converterkindn =
      JsonTypeConverter2.asNullable($converterkind);
}

class WorkoutSetRow extends DataClass implements Insertable<WorkoutSetRow> {
  final int workoutExerciseId;
  final int position;
  final double weightKg;
  final int reps;
  final int? durationSeconds;
  final SetKind? kind;
  final int? repsLeft;
  const WorkoutSetRow({
    required this.workoutExerciseId,
    required this.position,
    required this.weightKg,
    required this.reps,
    this.durationSeconds,
    this.kind,
    this.repsLeft,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workout_exercise_id'] = Variable<int>(workoutExerciseId);
    map['position'] = Variable<int>(position);
    map['weight_kg'] = Variable<double>(weightKg);
    map['reps'] = Variable<int>(reps);
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    if (!nullToAbsent || kind != null) {
      map['kind'] = Variable<String>(
        $WorkoutSetsTable.$converterkindn.toSql(kind),
      );
    }
    if (!nullToAbsent || repsLeft != null) {
      map['reps_left'] = Variable<int>(repsLeft);
    }
    return map;
  }

  WorkoutSetsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSetsCompanion(
      workoutExerciseId: Value(workoutExerciseId),
      position: Value(position),
      weightKg: Value(weightKg),
      reps: Value(reps),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      kind: kind == null && nullToAbsent ? const Value.absent() : Value(kind),
      repsLeft: repsLeft == null && nullToAbsent
          ? const Value.absent()
          : Value(repsLeft),
    );
  }

  factory WorkoutSetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSetRow(
      workoutExerciseId: serializer.fromJson<int>(json['workoutExerciseId']),
      position: serializer.fromJson<int>(json['position']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      reps: serializer.fromJson<int>(json['reps']),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
      kind: $WorkoutSetsTable.$converterkindn.fromJson(
        serializer.fromJson<String?>(json['kind']),
      ),
      repsLeft: serializer.fromJson<int?>(json['repsLeft']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workoutExerciseId': serializer.toJson<int>(workoutExerciseId),
      'position': serializer.toJson<int>(position),
      'weightKg': serializer.toJson<double>(weightKg),
      'reps': serializer.toJson<int>(reps),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
      'kind': serializer.toJson<String?>(
        $WorkoutSetsTable.$converterkindn.toJson(kind),
      ),
      'repsLeft': serializer.toJson<int?>(repsLeft),
    };
  }

  WorkoutSetRow copyWith({
    int? workoutExerciseId,
    int? position,
    double? weightKg,
    int? reps,
    Value<int?> durationSeconds = const Value.absent(),
    Value<SetKind?> kind = const Value.absent(),
    Value<int?> repsLeft = const Value.absent(),
  }) => WorkoutSetRow(
    workoutExerciseId: workoutExerciseId ?? this.workoutExerciseId,
    position: position ?? this.position,
    weightKg: weightKg ?? this.weightKg,
    reps: reps ?? this.reps,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
    kind: kind.present ? kind.value : this.kind,
    repsLeft: repsLeft.present ? repsLeft.value : this.repsLeft,
  );
  WorkoutSetRow copyWithCompanion(WorkoutSetsCompanion data) {
    return WorkoutSetRow(
      workoutExerciseId: data.workoutExerciseId.present
          ? data.workoutExerciseId.value
          : this.workoutExerciseId,
      position: data.position.present ? data.position.value : this.position,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      reps: data.reps.present ? data.reps.value : this.reps,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      kind: data.kind.present ? data.kind.value : this.kind,
      repsLeft: data.repsLeft.present ? data.repsLeft.value : this.repsLeft,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSetRow(')
          ..write('workoutExerciseId: $workoutExerciseId, ')
          ..write('position: $position, ')
          ..write('weightKg: $weightKg, ')
          ..write('reps: $reps, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('kind: $kind, ')
          ..write('repsLeft: $repsLeft')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    workoutExerciseId,
    position,
    weightKg,
    reps,
    durationSeconds,
    kind,
    repsLeft,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSetRow &&
          other.workoutExerciseId == this.workoutExerciseId &&
          other.position == this.position &&
          other.weightKg == this.weightKg &&
          other.reps == this.reps &&
          other.durationSeconds == this.durationSeconds &&
          other.kind == this.kind &&
          other.repsLeft == this.repsLeft);
}

class WorkoutSetsCompanion extends UpdateCompanion<WorkoutSetRow> {
  final Value<int> workoutExerciseId;
  final Value<int> position;
  final Value<double> weightKg;
  final Value<int> reps;
  final Value<int?> durationSeconds;
  final Value<SetKind?> kind;
  final Value<int?> repsLeft;
  final Value<int> rowid;
  const WorkoutSetsCompanion({
    this.workoutExerciseId = const Value.absent(),
    this.position = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.reps = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.kind = const Value.absent(),
    this.repsLeft = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutSetsCompanion.insert({
    required int workoutExerciseId,
    required int position,
    required double weightKg,
    required int reps,
    this.durationSeconds = const Value.absent(),
    this.kind = const Value.absent(),
    this.repsLeft = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : workoutExerciseId = Value(workoutExerciseId),
       position = Value(position),
       weightKg = Value(weightKg),
       reps = Value(reps);
  static Insertable<WorkoutSetRow> custom({
    Expression<int>? workoutExerciseId,
    Expression<int>? position,
    Expression<double>? weightKg,
    Expression<int>? reps,
    Expression<int>? durationSeconds,
    Expression<String>? kind,
    Expression<int>? repsLeft,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workoutExerciseId != null) 'workout_exercise_id': workoutExerciseId,
      if (position != null) 'position': position,
      if (weightKg != null) 'weight_kg': weightKg,
      if (reps != null) 'reps': reps,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (kind != null) 'kind': kind,
      if (repsLeft != null) 'reps_left': repsLeft,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutSetsCompanion copyWith({
    Value<int>? workoutExerciseId,
    Value<int>? position,
    Value<double>? weightKg,
    Value<int>? reps,
    Value<int?>? durationSeconds,
    Value<SetKind?>? kind,
    Value<int?>? repsLeft,
    Value<int>? rowid,
  }) {
    return WorkoutSetsCompanion(
      workoutExerciseId: workoutExerciseId ?? this.workoutExerciseId,
      position: position ?? this.position,
      weightKg: weightKg ?? this.weightKg,
      reps: reps ?? this.reps,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      kind: kind ?? this.kind,
      repsLeft: repsLeft ?? this.repsLeft,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workoutExerciseId.present) {
      map['workout_exercise_id'] = Variable<int>(workoutExerciseId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $WorkoutSetsTable.$converterkindn.toSql(kind.value),
      );
    }
    if (repsLeft.present) {
      map['reps_left'] = Variable<int>(repsLeft.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSetsCompanion(')
          ..write('workoutExerciseId: $workoutExerciseId, ')
          ..write('position: $position, ')
          ..write('weightKg: $weightKg, ')
          ..write('reps: $reps, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('kind: $kind, ')
          ..write('repsLeft: $repsLeft, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomExercisesTable extends CustomExercises
    with TableInfo<$CustomExercisesTable, CustomExerciseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _muscleMeta = const VerificationMeta('muscle');
  @override
  late final GeneratedColumn<String> muscle = GeneratedColumn<String>(
    'muscle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _videoUrlMeta = const VerificationMeta(
    'videoUrl',
  );
  @override
  late final GeneratedColumn<String> videoUrl = GeneratedColumn<String>(
    'video_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Equipment?, String> equipment =
      GeneratedColumn<String>(
        'equipment',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Equipment?>($CustomExercisesTable.$converterequipmentn);
  @override
  late final GeneratedColumnWithTypeConverter<ExerciseKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('weight'),
      ).withConverter<ExerciseKind>($CustomExercisesTable.$converterkind);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    muscle,
    description,
    videoUrl,
    equipment,
    kind,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomExerciseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('muscle')) {
      context.handle(
        _muscleMeta,
        muscle.isAcceptableOrUnknown(data['muscle']!, _muscleMeta),
      );
    } else if (isInserting) {
      context.missing(_muscleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('video_url')) {
      context.handle(
        _videoUrlMeta,
        videoUrl.isAcceptableOrUnknown(data['video_url']!, _videoUrlMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomExerciseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomExerciseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      muscle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}muscle'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      videoUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_url'],
      ),
      equipment: $CustomExercisesTable.$converterequipmentn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}equipment'],
        ),
      ),
      kind: $CustomExercisesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
    );
  }

  @override
  $CustomExercisesTable createAlias(String alias) {
    return $CustomExercisesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Equipment, String, String> $converterequipment =
      const EnumNameConverter<Equipment>(Equipment.values);
  static JsonTypeConverter2<Equipment?, String?, String?> $converterequipmentn =
      JsonTypeConverter2.asNullable($converterequipment);
  static JsonTypeConverter2<ExerciseKind, String, String> $converterkind =
      const EnumNameConverter<ExerciseKind>(ExerciseKind.values);
}

class CustomExerciseRow extends DataClass
    implements Insertable<CustomExerciseRow> {
  final String id;
  final String name;
  final String muscle;
  final String description;
  final String? videoUrl;
  final Equipment? equipment;
  final ExerciseKind kind;
  const CustomExerciseRow({
    required this.id,
    required this.name,
    required this.muscle,
    required this.description,
    this.videoUrl,
    this.equipment,
    required this.kind,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['muscle'] = Variable<String>(muscle);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || videoUrl != null) {
      map['video_url'] = Variable<String>(videoUrl);
    }
    if (!nullToAbsent || equipment != null) {
      map['equipment'] = Variable<String>(
        $CustomExercisesTable.$converterequipmentn.toSql(equipment),
      );
    }
    {
      map['kind'] = Variable<String>(
        $CustomExercisesTable.$converterkind.toSql(kind),
      );
    }
    return map;
  }

  CustomExercisesCompanion toCompanion(bool nullToAbsent) {
    return CustomExercisesCompanion(
      id: Value(id),
      name: Value(name),
      muscle: Value(muscle),
      description: Value(description),
      videoUrl: videoUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(videoUrl),
      equipment: equipment == null && nullToAbsent
          ? const Value.absent()
          : Value(equipment),
      kind: Value(kind),
    );
  }

  factory CustomExerciseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomExerciseRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      muscle: serializer.fromJson<String>(json['muscle']),
      description: serializer.fromJson<String>(json['description']),
      videoUrl: serializer.fromJson<String?>(json['videoUrl']),
      equipment: $CustomExercisesTable.$converterequipmentn.fromJson(
        serializer.fromJson<String?>(json['equipment']),
      ),
      kind: $CustomExercisesTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'muscle': serializer.toJson<String>(muscle),
      'description': serializer.toJson<String>(description),
      'videoUrl': serializer.toJson<String?>(videoUrl),
      'equipment': serializer.toJson<String?>(
        $CustomExercisesTable.$converterequipmentn.toJson(equipment),
      ),
      'kind': serializer.toJson<String>(
        $CustomExercisesTable.$converterkind.toJson(kind),
      ),
    };
  }

  CustomExerciseRow copyWith({
    String? id,
    String? name,
    String? muscle,
    String? description,
    Value<String?> videoUrl = const Value.absent(),
    Value<Equipment?> equipment = const Value.absent(),
    ExerciseKind? kind,
  }) => CustomExerciseRow(
    id: id ?? this.id,
    name: name ?? this.name,
    muscle: muscle ?? this.muscle,
    description: description ?? this.description,
    videoUrl: videoUrl.present ? videoUrl.value : this.videoUrl,
    equipment: equipment.present ? equipment.value : this.equipment,
    kind: kind ?? this.kind,
  );
  CustomExerciseRow copyWithCompanion(CustomExercisesCompanion data) {
    return CustomExerciseRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      muscle: data.muscle.present ? data.muscle.value : this.muscle,
      description: data.description.present
          ? data.description.value
          : this.description,
      videoUrl: data.videoUrl.present ? data.videoUrl.value : this.videoUrl,
      equipment: data.equipment.present ? data.equipment.value : this.equipment,
      kind: data.kind.present ? data.kind.value : this.kind,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomExerciseRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('muscle: $muscle, ')
          ..write('description: $description, ')
          ..write('videoUrl: $videoUrl, ')
          ..write('equipment: $equipment, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, muscle, description, videoUrl, equipment, kind);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomExerciseRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.muscle == this.muscle &&
          other.description == this.description &&
          other.videoUrl == this.videoUrl &&
          other.equipment == this.equipment &&
          other.kind == this.kind);
}

class CustomExercisesCompanion extends UpdateCompanion<CustomExerciseRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> muscle;
  final Value<String> description;
  final Value<String?> videoUrl;
  final Value<Equipment?> equipment;
  final Value<ExerciseKind> kind;
  final Value<int> rowid;
  const CustomExercisesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.muscle = const Value.absent(),
    this.description = const Value.absent(),
    this.videoUrl = const Value.absent(),
    this.equipment = const Value.absent(),
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomExercisesCompanion.insert({
    required String id,
    required String name,
    required String muscle,
    this.description = const Value.absent(),
    this.videoUrl = const Value.absent(),
    this.equipment = const Value.absent(),
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       muscle = Value(muscle);
  static Insertable<CustomExerciseRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? muscle,
    Expression<String>? description,
    Expression<String>? videoUrl,
    Expression<String>? equipment,
    Expression<String>? kind,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (muscle != null) 'muscle': muscle,
      if (description != null) 'description': description,
      if (videoUrl != null) 'video_url': videoUrl,
      if (equipment != null) 'equipment': equipment,
      if (kind != null) 'kind': kind,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomExercisesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? muscle,
    Value<String>? description,
    Value<String?>? videoUrl,
    Value<Equipment?>? equipment,
    Value<ExerciseKind>? kind,
    Value<int>? rowid,
  }) {
    return CustomExercisesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      muscle: muscle ?? this.muscle,
      description: description ?? this.description,
      videoUrl: videoUrl ?? this.videoUrl,
      equipment: equipment ?? this.equipment,
      kind: kind ?? this.kind,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (muscle.present) {
      map['muscle'] = Variable<String>(muscle.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (videoUrl.present) {
      map['video_url'] = Variable<String>(videoUrl.value);
    }
    if (equipment.present) {
      map['equipment'] = Variable<String>(
        $CustomExercisesTable.$converterequipmentn.toSql(equipment.value),
      );
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $CustomExercisesTable.$converterkind.toSql(kind.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomExercisesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('muscle: $muscle, ')
          ..write('description: $description, ')
          ..write('videoUrl: $videoUrl, ')
          ..write('equipment: $equipment, ')
          ..write('kind: $kind, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CaloriesTable extends Calories
    with TableInfo<$CaloriesTable, CaloriesRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CaloriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kcalMeta = const VerificationMeta('kcal');
  @override
  late final GeneratedColumn<int> kcal = GeneratedColumn<int>(
    'kcal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [day, kcal];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'calories';
  @override
  VerificationContext validateIntegrity(
    Insertable<CaloriesRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('kcal')) {
      context.handle(
        _kcalMeta,
        kcal.isAcceptableOrUnknown(data['kcal']!, _kcalMeta),
      );
    } else if (isInserting) {
      context.missing(_kcalMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  CaloriesRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CaloriesRow(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      kcal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kcal'],
      )!,
    );
  }

  @override
  $CaloriesTable createAlias(String alias) {
    return $CaloriesTable(attachedDatabase, alias);
  }
}

class CaloriesRow extends DataClass implements Insertable<CaloriesRow> {
  final String day;
  final int kcal;
  const CaloriesRow({required this.day, required this.kcal});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['kcal'] = Variable<int>(kcal);
    return map;
  }

  CaloriesCompanion toCompanion(bool nullToAbsent) {
    return CaloriesCompanion(day: Value(day), kcal: Value(kcal));
  }

  factory CaloriesRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CaloriesRow(
      day: serializer.fromJson<String>(json['day']),
      kcal: serializer.fromJson<int>(json['kcal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'kcal': serializer.toJson<int>(kcal),
    };
  }

  CaloriesRow copyWith({String? day, int? kcal}) =>
      CaloriesRow(day: day ?? this.day, kcal: kcal ?? this.kcal);
  CaloriesRow copyWithCompanion(CaloriesCompanion data) {
    return CaloriesRow(
      day: data.day.present ? data.day.value : this.day,
      kcal: data.kcal.present ? data.kcal.value : this.kcal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CaloriesRow(')
          ..write('day: $day, ')
          ..write('kcal: $kcal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, kcal);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CaloriesRow &&
          other.day == this.day &&
          other.kcal == this.kcal);
}

class CaloriesCompanion extends UpdateCompanion<CaloriesRow> {
  final Value<String> day;
  final Value<int> kcal;
  final Value<int> rowid;
  const CaloriesCompanion({
    this.day = const Value.absent(),
    this.kcal = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CaloriesCompanion.insert({
    required String day,
    required int kcal,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       kcal = Value(kcal);
  static Insertable<CaloriesRow> custom({
    Expression<String>? day,
    Expression<int>? kcal,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (kcal != null) 'kcal': kcal,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CaloriesCompanion copyWith({
    Value<String>? day,
    Value<int>? kcal,
    Value<int>? rowid,
  }) {
    return CaloriesCompanion(
      day: day ?? this.day,
      kcal: kcal ?? this.kcal,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (kcal.present) {
      map['kcal'] = Variable<int>(kcal.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CaloriesCompanion(')
          ..write('day: $day, ')
          ..write('kcal: $kcal, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FoodEntriesTable extends FoodEntries
    with TableInfo<$FoodEntriesTable, FoodEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mealMeta = const VerificationMeta('meal');
  @override
  late final GeneratedColumn<String> meal = GeneratedColumn<String>(
    'meal',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gramsMeta = const VerificationMeta('grams');
  @override
  late final GeneratedColumn<double> grams = GeneratedColumn<double>(
    'grams',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kcalMeta = const VerificationMeta('kcal');
  @override
  late final GeneratedColumn<int> kcal = GeneratedColumn<int>(
    'kcal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proteinMeta = const VerificationMeta(
    'protein',
  );
  @override
  late final GeneratedColumn<double> protein = GeneratedColumn<double>(
    'protein',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    day,
    minutes,
    meal,
    name,
    grams,
    kcal,
    protein,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<FoodEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    }
    if (data.containsKey('meal')) {
      context.handle(
        _mealMeta,
        meal.isAcceptableOrUnknown(data['meal']!, _mealMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('grams')) {
      context.handle(
        _gramsMeta,
        grams.isAcceptableOrUnknown(data['grams']!, _gramsMeta),
      );
    }
    if (data.containsKey('kcal')) {
      context.handle(
        _kcalMeta,
        kcal.isAcceptableOrUnknown(data['kcal']!, _kcalMeta),
      );
    } else if (isInserting) {
      context.missing(_kcalMeta);
    }
    if (data.containsKey('protein')) {
      context.handle(
        _proteinMeta,
        protein.isAcceptableOrUnknown(data['protein']!, _proteinMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FoodEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodEntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes'],
      ),
      meal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meal'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      grams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grams'],
      ),
      kcal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kcal'],
      )!,
      protein: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein'],
      ),
    );
  }

  @override
  $FoodEntriesTable createAlias(String alias) {
    return $FoodEntriesTable(attachedDatabase, alias);
  }
}

class FoodEntryRow extends DataClass implements Insertable<FoodEntryRow> {
  final int id;
  final String day;
  final int? minutes;
  final String? meal;
  final String? name;
  final double? grams;
  final int kcal;
  final double? protein;
  const FoodEntryRow({
    required this.id,
    required this.day,
    this.minutes,
    this.meal,
    this.name,
    this.grams,
    required this.kcal,
    this.protein,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['day'] = Variable<String>(day);
    if (!nullToAbsent || minutes != null) {
      map['minutes'] = Variable<int>(minutes);
    }
    if (!nullToAbsent || meal != null) {
      map['meal'] = Variable<String>(meal);
    }
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || grams != null) {
      map['grams'] = Variable<double>(grams);
    }
    map['kcal'] = Variable<int>(kcal);
    if (!nullToAbsent || protein != null) {
      map['protein'] = Variable<double>(protein);
    }
    return map;
  }

  FoodEntriesCompanion toCompanion(bool nullToAbsent) {
    return FoodEntriesCompanion(
      id: Value(id),
      day: Value(day),
      minutes: minutes == null && nullToAbsent
          ? const Value.absent()
          : Value(minutes),
      meal: meal == null && nullToAbsent ? const Value.absent() : Value(meal),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      grams: grams == null && nullToAbsent
          ? const Value.absent()
          : Value(grams),
      kcal: Value(kcal),
      protein: protein == null && nullToAbsent
          ? const Value.absent()
          : Value(protein),
    );
  }

  factory FoodEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodEntryRow(
      id: serializer.fromJson<int>(json['id']),
      day: serializer.fromJson<String>(json['day']),
      minutes: serializer.fromJson<int?>(json['minutes']),
      meal: serializer.fromJson<String?>(json['meal']),
      name: serializer.fromJson<String?>(json['name']),
      grams: serializer.fromJson<double?>(json['grams']),
      kcal: serializer.fromJson<int>(json['kcal']),
      protein: serializer.fromJson<double?>(json['protein']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'day': serializer.toJson<String>(day),
      'minutes': serializer.toJson<int?>(minutes),
      'meal': serializer.toJson<String?>(meal),
      'name': serializer.toJson<String?>(name),
      'grams': serializer.toJson<double?>(grams),
      'kcal': serializer.toJson<int>(kcal),
      'protein': serializer.toJson<double?>(protein),
    };
  }

  FoodEntryRow copyWith({
    int? id,
    String? day,
    Value<int?> minutes = const Value.absent(),
    Value<String?> meal = const Value.absent(),
    Value<String?> name = const Value.absent(),
    Value<double?> grams = const Value.absent(),
    int? kcal,
    Value<double?> protein = const Value.absent(),
  }) => FoodEntryRow(
    id: id ?? this.id,
    day: day ?? this.day,
    minutes: minutes.present ? minutes.value : this.minutes,
    meal: meal.present ? meal.value : this.meal,
    name: name.present ? name.value : this.name,
    grams: grams.present ? grams.value : this.grams,
    kcal: kcal ?? this.kcal,
    protein: protein.present ? protein.value : this.protein,
  );
  FoodEntryRow copyWithCompanion(FoodEntriesCompanion data) {
    return FoodEntryRow(
      id: data.id.present ? data.id.value : this.id,
      day: data.day.present ? data.day.value : this.day,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
      meal: data.meal.present ? data.meal.value : this.meal,
      name: data.name.present ? data.name.value : this.name,
      grams: data.grams.present ? data.grams.value : this.grams,
      kcal: data.kcal.present ? data.kcal.value : this.kcal,
      protein: data.protein.present ? data.protein.value : this.protein,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodEntryRow(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('minutes: $minutes, ')
          ..write('meal: $meal, ')
          ..write('name: $name, ')
          ..write('grams: $grams, ')
          ..write('kcal: $kcal, ')
          ..write('protein: $protein')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, day, minutes, meal, name, grams, kcal, protein);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodEntryRow &&
          other.id == this.id &&
          other.day == this.day &&
          other.minutes == this.minutes &&
          other.meal == this.meal &&
          other.name == this.name &&
          other.grams == this.grams &&
          other.kcal == this.kcal &&
          other.protein == this.protein);
}

class FoodEntriesCompanion extends UpdateCompanion<FoodEntryRow> {
  final Value<int> id;
  final Value<String> day;
  final Value<int?> minutes;
  final Value<String?> meal;
  final Value<String?> name;
  final Value<double?> grams;
  final Value<int> kcal;
  final Value<double?> protein;
  const FoodEntriesCompanion({
    this.id = const Value.absent(),
    this.day = const Value.absent(),
    this.minutes = const Value.absent(),
    this.meal = const Value.absent(),
    this.name = const Value.absent(),
    this.grams = const Value.absent(),
    this.kcal = const Value.absent(),
    this.protein = const Value.absent(),
  });
  FoodEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String day,
    this.minutes = const Value.absent(),
    this.meal = const Value.absent(),
    this.name = const Value.absent(),
    this.grams = const Value.absent(),
    required int kcal,
    this.protein = const Value.absent(),
  }) : day = Value(day),
       kcal = Value(kcal);
  static Insertable<FoodEntryRow> custom({
    Expression<int>? id,
    Expression<String>? day,
    Expression<int>? minutes,
    Expression<String>? meal,
    Expression<String>? name,
    Expression<double>? grams,
    Expression<int>? kcal,
    Expression<double>? protein,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (day != null) 'day': day,
      if (minutes != null) 'minutes': minutes,
      if (meal != null) 'meal': meal,
      if (name != null) 'name': name,
      if (grams != null) 'grams': grams,
      if (kcal != null) 'kcal': kcal,
      if (protein != null) 'protein': protein,
    });
  }

  FoodEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? day,
    Value<int?>? minutes,
    Value<String?>? meal,
    Value<String?>? name,
    Value<double?>? grams,
    Value<int>? kcal,
    Value<double?>? protein,
  }) {
    return FoodEntriesCompanion(
      id: id ?? this.id,
      day: day ?? this.day,
      minutes: minutes ?? this.minutes,
      meal: meal ?? this.meal,
      name: name ?? this.name,
      grams: grams ?? this.grams,
      kcal: kcal ?? this.kcal,
      protein: protein ?? this.protein,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    if (meal.present) {
      map['meal'] = Variable<String>(meal.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (grams.present) {
      map['grams'] = Variable<double>(grams.value);
    }
    if (kcal.present) {
      map['kcal'] = Variable<int>(kcal.value);
    }
    if (protein.present) {
      map['protein'] = Variable<double>(protein.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodEntriesCompanion(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('minutes: $minutes, ')
          ..write('meal: $meal, ')
          ..write('name: $name, ')
          ..write('grams: $grams, ')
          ..write('kcal: $kcal, ')
          ..write('protein: $protein')
          ..write(')'))
        .toString();
  }
}

class $FoodProductsTable extends FoodProducts
    with TableInfo<$FoodProductsTable, ProductRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodProductsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kcalMeta = const VerificationMeta('kcal');
  @override
  late final GeneratedColumn<double> kcal = GeneratedColumn<double>(
    'kcal',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proteinMeta = const VerificationMeta(
    'protein',
  );
  @override
  late final GeneratedColumn<double> protein = GeneratedColumn<double>(
    'protein',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _servingGramsMeta = const VerificationMeta(
    'servingGrams',
  );
  @override
  late final GeneratedColumn<double> servingGrams = GeneratedColumn<double>(
    'serving_grams',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lookedUpMeta = const VerificationMeta(
    'lookedUp',
  );
  @override
  late final GeneratedColumn<bool> lookedUp = GeneratedColumn<bool>(
    'looked_up',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("looked_up" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    barcode,
    name,
    kcal,
    protein,
    servingGrams,
    lookedUp,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_products';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    } else if (isInserting) {
      context.missing(_barcodeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('kcal')) {
      context.handle(
        _kcalMeta,
        kcal.isAcceptableOrUnknown(data['kcal']!, _kcalMeta),
      );
    }
    if (data.containsKey('protein')) {
      context.handle(
        _proteinMeta,
        protein.isAcceptableOrUnknown(data['protein']!, _proteinMeta),
      );
    }
    if (data.containsKey('serving_grams')) {
      context.handle(
        _servingGramsMeta,
        servingGrams.isAcceptableOrUnknown(
          data['serving_grams']!,
          _servingGramsMeta,
        ),
      );
    }
    if (data.containsKey('looked_up')) {
      context.handle(
        _lookedUpMeta,
        lookedUp.isAcceptableOrUnknown(data['looked_up']!, _lookedUpMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {barcode};
  @override
  ProductRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductRow(
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}kcal'],
      ),
      protein: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein'],
      ),
      servingGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}serving_grams'],
      ),
      lookedUp: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}looked_up'],
      )!,
    );
  }

  @override
  $FoodProductsTable createAlias(String alias) {
    return $FoodProductsTable(attachedDatabase, alias);
  }
}

class ProductRow extends DataClass implements Insertable<ProductRow> {
  final String barcode;
  final String name;
  final double? kcal;
  final double? protein;
  final double? servingGrams;
  final bool lookedUp;
  const ProductRow({
    required this.barcode,
    required this.name,
    this.kcal,
    this.protein,
    this.servingGrams,
    required this.lookedUp,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['barcode'] = Variable<String>(barcode);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || kcal != null) {
      map['kcal'] = Variable<double>(kcal);
    }
    if (!nullToAbsent || protein != null) {
      map['protein'] = Variable<double>(protein);
    }
    if (!nullToAbsent || servingGrams != null) {
      map['serving_grams'] = Variable<double>(servingGrams);
    }
    map['looked_up'] = Variable<bool>(lookedUp);
    return map;
  }

  FoodProductsCompanion toCompanion(bool nullToAbsent) {
    return FoodProductsCompanion(
      barcode: Value(barcode),
      name: Value(name),
      kcal: kcal == null && nullToAbsent ? const Value.absent() : Value(kcal),
      protein: protein == null && nullToAbsent
          ? const Value.absent()
          : Value(protein),
      servingGrams: servingGrams == null && nullToAbsent
          ? const Value.absent()
          : Value(servingGrams),
      lookedUp: Value(lookedUp),
    );
  }

  factory ProductRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductRow(
      barcode: serializer.fromJson<String>(json['barcode']),
      name: serializer.fromJson<String>(json['name']),
      kcal: serializer.fromJson<double?>(json['kcal']),
      protein: serializer.fromJson<double?>(json['protein']),
      servingGrams: serializer.fromJson<double?>(json['servingGrams']),
      lookedUp: serializer.fromJson<bool>(json['lookedUp']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'barcode': serializer.toJson<String>(barcode),
      'name': serializer.toJson<String>(name),
      'kcal': serializer.toJson<double?>(kcal),
      'protein': serializer.toJson<double?>(protein),
      'servingGrams': serializer.toJson<double?>(servingGrams),
      'lookedUp': serializer.toJson<bool>(lookedUp),
    };
  }

  ProductRow copyWith({
    String? barcode,
    String? name,
    Value<double?> kcal = const Value.absent(),
    Value<double?> protein = const Value.absent(),
    Value<double?> servingGrams = const Value.absent(),
    bool? lookedUp,
  }) => ProductRow(
    barcode: barcode ?? this.barcode,
    name: name ?? this.name,
    kcal: kcal.present ? kcal.value : this.kcal,
    protein: protein.present ? protein.value : this.protein,
    servingGrams: servingGrams.present ? servingGrams.value : this.servingGrams,
    lookedUp: lookedUp ?? this.lookedUp,
  );
  ProductRow copyWithCompanion(FoodProductsCompanion data) {
    return ProductRow(
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      name: data.name.present ? data.name.value : this.name,
      kcal: data.kcal.present ? data.kcal.value : this.kcal,
      protein: data.protein.present ? data.protein.value : this.protein,
      servingGrams: data.servingGrams.present
          ? data.servingGrams.value
          : this.servingGrams,
      lookedUp: data.lookedUp.present ? data.lookedUp.value : this.lookedUp,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductRow(')
          ..write('barcode: $barcode, ')
          ..write('name: $name, ')
          ..write('kcal: $kcal, ')
          ..write('protein: $protein, ')
          ..write('servingGrams: $servingGrams, ')
          ..write('lookedUp: $lookedUp')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(barcode, name, kcal, protein, servingGrams, lookedUp);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductRow &&
          other.barcode == this.barcode &&
          other.name == this.name &&
          other.kcal == this.kcal &&
          other.protein == this.protein &&
          other.servingGrams == this.servingGrams &&
          other.lookedUp == this.lookedUp);
}

class FoodProductsCompanion extends UpdateCompanion<ProductRow> {
  final Value<String> barcode;
  final Value<String> name;
  final Value<double?> kcal;
  final Value<double?> protein;
  final Value<double?> servingGrams;
  final Value<bool> lookedUp;
  final Value<int> rowid;
  const FoodProductsCompanion({
    this.barcode = const Value.absent(),
    this.name = const Value.absent(),
    this.kcal = const Value.absent(),
    this.protein = const Value.absent(),
    this.servingGrams = const Value.absent(),
    this.lookedUp = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FoodProductsCompanion.insert({
    required String barcode,
    required String name,
    this.kcal = const Value.absent(),
    this.protein = const Value.absent(),
    this.servingGrams = const Value.absent(),
    this.lookedUp = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : barcode = Value(barcode),
       name = Value(name);
  static Insertable<ProductRow> custom({
    Expression<String>? barcode,
    Expression<String>? name,
    Expression<double>? kcal,
    Expression<double>? protein,
    Expression<double>? servingGrams,
    Expression<bool>? lookedUp,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (barcode != null) 'barcode': barcode,
      if (name != null) 'name': name,
      if (kcal != null) 'kcal': kcal,
      if (protein != null) 'protein': protein,
      if (servingGrams != null) 'serving_grams': servingGrams,
      if (lookedUp != null) 'looked_up': lookedUp,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FoodProductsCompanion copyWith({
    Value<String>? barcode,
    Value<String>? name,
    Value<double?>? kcal,
    Value<double?>? protein,
    Value<double?>? servingGrams,
    Value<bool>? lookedUp,
    Value<int>? rowid,
  }) {
    return FoodProductsCompanion(
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      kcal: kcal ?? this.kcal,
      protein: protein ?? this.protein,
      servingGrams: servingGrams ?? this.servingGrams,
      lookedUp: lookedUp ?? this.lookedUp,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kcal.present) {
      map['kcal'] = Variable<double>(kcal.value);
    }
    if (protein.present) {
      map['protein'] = Variable<double>(protein.value);
    }
    if (servingGrams.present) {
      map['serving_grams'] = Variable<double>(servingGrams.value);
    }
    if (lookedUp.present) {
      map['looked_up'] = Variable<bool>(lookedUp.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodProductsCompanion(')
          ..write('barcode: $barcode, ')
          ..write('name: $name, ')
          ..write('kcal: $kcal, ')
          ..write('protein: $protein, ')
          ..write('servingGrams: $servingGrams, ')
          ..write('lookedUp: $lookedUp, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HiddenDishesTable extends HiddenDishes
    with TableInfo<$HiddenDishesTable, HiddenDishRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HiddenDishesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hidden_dishes';
  @override
  VerificationContext validateIntegrity(
    Insertable<HiddenDishRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  HiddenDishRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HiddenDishRow(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $HiddenDishesTable createAlias(String alias) {
    return $HiddenDishesTable(attachedDatabase, alias);
  }
}

class HiddenDishRow extends DataClass implements Insertable<HiddenDishRow> {
  final String name;
  const HiddenDishRow({required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    return map;
  }

  HiddenDishesCompanion toCompanion(bool nullToAbsent) {
    return HiddenDishesCompanion(name: Value(name));
  }

  factory HiddenDishRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HiddenDishRow(name: serializer.fromJson<String>(json['name']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'name': serializer.toJson<String>(name)};
  }

  HiddenDishRow copyWith({String? name}) =>
      HiddenDishRow(name: name ?? this.name);
  HiddenDishRow copyWithCompanion(HiddenDishesCompanion data) {
    return HiddenDishRow(name: data.name.present ? data.name.value : this.name);
  }

  @override
  String toString() {
    return (StringBuffer('HiddenDishRow(')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => name.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HiddenDishRow && other.name == this.name);
}

class HiddenDishesCompanion extends UpdateCompanion<HiddenDishRow> {
  final Value<String> name;
  final Value<int> rowid;
  const HiddenDishesCompanion({
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HiddenDishesCompanion.insert({
    required String name,
    this.rowid = const Value.absent(),
  }) : name = Value(name);
  static Insertable<HiddenDishRow> custom({
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HiddenDishesCompanion copyWith({Value<String>? name, Value<int>? rowid}) {
    return HiddenDishesCompanion(
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HiddenDishesCompanion(')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OwnDishesTable extends OwnDishes
    with TableInfo<$OwnDishesTable, OwnDishRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OwnDishesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mealsMeta = const VerificationMeta('meals');
  @override
  late final GeneratedColumn<String> meals = GeneratedColumn<String>(
    'meals',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, meals];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'own_dishes';
  @override
  VerificationContext validateIntegrity(
    Insertable<OwnDishRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('meals')) {
      context.handle(
        _mealsMeta,
        meals.isAcceptableOrUnknown(data['meals']!, _mealsMeta),
      );
    } else if (isInserting) {
      context.missing(_mealsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OwnDishRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OwnDishRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      meals: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meals'],
      )!,
    );
  }

  @override
  $OwnDishesTable createAlias(String alias) {
    return $OwnDishesTable(attachedDatabase, alias);
  }
}

class OwnDishRow extends DataClass implements Insertable<OwnDishRow> {
  final int id;
  final String name;
  final String meals;
  const OwnDishRow({required this.id, required this.name, required this.meals});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['meals'] = Variable<String>(meals);
    return map;
  }

  OwnDishesCompanion toCompanion(bool nullToAbsent) {
    return OwnDishesCompanion(
      id: Value(id),
      name: Value(name),
      meals: Value(meals),
    );
  }

  factory OwnDishRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OwnDishRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      meals: serializer.fromJson<String>(json['meals']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'meals': serializer.toJson<String>(meals),
    };
  }

  OwnDishRow copyWith({int? id, String? name, String? meals}) => OwnDishRow(
    id: id ?? this.id,
    name: name ?? this.name,
    meals: meals ?? this.meals,
  );
  OwnDishRow copyWithCompanion(OwnDishesCompanion data) {
    return OwnDishRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      meals: data.meals.present ? data.meals.value : this.meals,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OwnDishRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('meals: $meals')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, meals);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OwnDishRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.meals == this.meals);
}

class OwnDishesCompanion extends UpdateCompanion<OwnDishRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> meals;
  const OwnDishesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.meals = const Value.absent(),
  });
  OwnDishesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String meals,
  }) : name = Value(name),
       meals = Value(meals);
  static Insertable<OwnDishRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? meals,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (meals != null) 'meals': meals,
    });
  }

  OwnDishesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? meals,
  }) {
    return OwnDishesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      meals: meals ?? this.meals,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (meals.present) {
      map['meals'] = Variable<String>(meals.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OwnDishesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('meals: $meals')
          ..write(')'))
        .toString();
  }
}

class $OwnDishFoodsTable extends OwnDishFoods
    with TableInfo<$OwnDishFoodsTable, OwnDishFoodRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OwnDishFoodsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dishIdMeta = const VerificationMeta('dishId');
  @override
  late final GeneratedColumn<int> dishId = GeneratedColumn<int>(
    'dish_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES own_dishes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _foodMeta = const VerificationMeta('food');
  @override
  late final GeneratedColumn<String> food = GeneratedColumn<String>(
    'food',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gramsMeta = const VerificationMeta('grams');
  @override
  late final GeneratedColumn<double> grams = GeneratedColumn<double>(
    'grams',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [dishId, position, food, grams];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'own_dish_foods';
  @override
  VerificationContext validateIntegrity(
    Insertable<OwnDishFoodRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('dish_id')) {
      context.handle(
        _dishIdMeta,
        dishId.isAcceptableOrUnknown(data['dish_id']!, _dishIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dishIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('food')) {
      context.handle(
        _foodMeta,
        food.isAcceptableOrUnknown(data['food']!, _foodMeta),
      );
    } else if (isInserting) {
      context.missing(_foodMeta);
    }
    if (data.containsKey('grams')) {
      context.handle(
        _gramsMeta,
        grams.isAcceptableOrUnknown(data['grams']!, _gramsMeta),
      );
    } else if (isInserting) {
      context.missing(_gramsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dishId, position};
  @override
  OwnDishFoodRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OwnDishFoodRow(
      dishId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dish_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      food: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food'],
      )!,
      grams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grams'],
      )!,
    );
  }

  @override
  $OwnDishFoodsTable createAlias(String alias) {
    return $OwnDishFoodsTable(attachedDatabase, alias);
  }
}

class OwnDishFoodRow extends DataClass implements Insertable<OwnDishFoodRow> {
  final int dishId;
  final int position;
  final String food;
  final double grams;
  const OwnDishFoodRow({
    required this.dishId,
    required this.position,
    required this.food,
    required this.grams,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['dish_id'] = Variable<int>(dishId);
    map['position'] = Variable<int>(position);
    map['food'] = Variable<String>(food);
    map['grams'] = Variable<double>(grams);
    return map;
  }

  OwnDishFoodsCompanion toCompanion(bool nullToAbsent) {
    return OwnDishFoodsCompanion(
      dishId: Value(dishId),
      position: Value(position),
      food: Value(food),
      grams: Value(grams),
    );
  }

  factory OwnDishFoodRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OwnDishFoodRow(
      dishId: serializer.fromJson<int>(json['dishId']),
      position: serializer.fromJson<int>(json['position']),
      food: serializer.fromJson<String>(json['food']),
      grams: serializer.fromJson<double>(json['grams']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dishId': serializer.toJson<int>(dishId),
      'position': serializer.toJson<int>(position),
      'food': serializer.toJson<String>(food),
      'grams': serializer.toJson<double>(grams),
    };
  }

  OwnDishFoodRow copyWith({
    int? dishId,
    int? position,
    String? food,
    double? grams,
  }) => OwnDishFoodRow(
    dishId: dishId ?? this.dishId,
    position: position ?? this.position,
    food: food ?? this.food,
    grams: grams ?? this.grams,
  );
  OwnDishFoodRow copyWithCompanion(OwnDishFoodsCompanion data) {
    return OwnDishFoodRow(
      dishId: data.dishId.present ? data.dishId.value : this.dishId,
      position: data.position.present ? data.position.value : this.position,
      food: data.food.present ? data.food.value : this.food,
      grams: data.grams.present ? data.grams.value : this.grams,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OwnDishFoodRow(')
          ..write('dishId: $dishId, ')
          ..write('position: $position, ')
          ..write('food: $food, ')
          ..write('grams: $grams')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(dishId, position, food, grams);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OwnDishFoodRow &&
          other.dishId == this.dishId &&
          other.position == this.position &&
          other.food == this.food &&
          other.grams == this.grams);
}

class OwnDishFoodsCompanion extends UpdateCompanion<OwnDishFoodRow> {
  final Value<int> dishId;
  final Value<int> position;
  final Value<String> food;
  final Value<double> grams;
  final Value<int> rowid;
  const OwnDishFoodsCompanion({
    this.dishId = const Value.absent(),
    this.position = const Value.absent(),
    this.food = const Value.absent(),
    this.grams = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OwnDishFoodsCompanion.insert({
    required int dishId,
    required int position,
    required String food,
    required double grams,
    this.rowid = const Value.absent(),
  }) : dishId = Value(dishId),
       position = Value(position),
       food = Value(food),
       grams = Value(grams);
  static Insertable<OwnDishFoodRow> custom({
    Expression<int>? dishId,
    Expression<int>? position,
    Expression<String>? food,
    Expression<double>? grams,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dishId != null) 'dish_id': dishId,
      if (position != null) 'position': position,
      if (food != null) 'food': food,
      if (grams != null) 'grams': grams,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OwnDishFoodsCompanion copyWith({
    Value<int>? dishId,
    Value<int>? position,
    Value<String>? food,
    Value<double>? grams,
    Value<int>? rowid,
  }) {
    return OwnDishFoodsCompanion(
      dishId: dishId ?? this.dishId,
      position: position ?? this.position,
      food: food ?? this.food,
      grams: grams ?? this.grams,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dishId.present) {
      map['dish_id'] = Variable<int>(dishId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (food.present) {
      map['food'] = Variable<String>(food.value);
    }
    if (grams.present) {
      map['grams'] = Variable<double>(grams.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OwnDishFoodsCompanion(')
          ..write('dishId: $dishId, ')
          ..write('position: $position, ')
          ..write('food: $food, ')
          ..write('grams: $grams, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProfilesTable extends Profiles
    with TableInfo<$ProfilesTable, ProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _birthDayMeta = const VerificationMeta(
    'birthDay',
  );
  @override
  late final GeneratedColumn<String> birthDay = GeneratedColumn<String>(
    'birth_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightCmMeta = const VerificationMeta(
    'heightCm',
  );
  @override
  late final GeneratedColumn<double> heightCm = GeneratedColumn<double>(
    'height_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _neckCmMeta = const VerificationMeta('neckCm');
  @override
  late final GeneratedColumn<double> neckCm = GeneratedColumn<double>(
    'neck_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chestCmMeta = const VerificationMeta(
    'chestCm',
  );
  @override
  late final GeneratedColumn<double> chestCm = GeneratedColumn<double>(
    'chest_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waistCmMeta = const VerificationMeta(
    'waistCm',
  );
  @override
  late final GeneratedColumn<double> waistCm = GeneratedColumn<double>(
    'waist_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hipsCmMeta = const VerificationMeta('hipsCm');
  @override
  late final GeneratedColumn<double> hipsCm = GeneratedColumn<double>(
    'hips_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _armCmMeta = const VerificationMeta('armCm');
  @override
  late final GeneratedColumn<double> armCm = GeneratedColumn<double>(
    'arm_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thighCmMeta = const VerificationMeta(
    'thighCm',
  );
  @override
  late final GeneratedColumn<double> thighCm = GeneratedColumn<double>(
    'thigh_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyFatPercentMeta = const VerificationMeta(
    'bodyFatPercent',
  );
  @override
  late final GeneratedColumn<double> bodyFatPercent = GeneratedColumn<double>(
    'body_fat_percent',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dailyLifeMeta = const VerificationMeta(
    'dailyLife',
  );
  @override
  late final GeneratedColumn<String> dailyLife = GeneratedColumn<String>(
    'daily_life',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trainingMeta = const VerificationMeta(
    'training',
  );
  @override
  late final GeneratedColumn<String> training = GeneratedColumn<String>(
    'training',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    birthDay,
    gender,
    heightCm,
    neckCm,
    chestCm,
    waistCm,
    hipsCm,
    armCm,
    thighCm,
    bodyFatPercent,
    dailyLife,
    training,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('birth_day')) {
      context.handle(
        _birthDayMeta,
        birthDay.isAcceptableOrUnknown(data['birth_day']!, _birthDayMeta),
      );
    }
    if (data.containsKey('gender')) {
      context.handle(
        _genderMeta,
        gender.isAcceptableOrUnknown(data['gender']!, _genderMeta),
      );
    }
    if (data.containsKey('height_cm')) {
      context.handle(
        _heightCmMeta,
        heightCm.isAcceptableOrUnknown(data['height_cm']!, _heightCmMeta),
      );
    }
    if (data.containsKey('neck_cm')) {
      context.handle(
        _neckCmMeta,
        neckCm.isAcceptableOrUnknown(data['neck_cm']!, _neckCmMeta),
      );
    }
    if (data.containsKey('chest_cm')) {
      context.handle(
        _chestCmMeta,
        chestCm.isAcceptableOrUnknown(data['chest_cm']!, _chestCmMeta),
      );
    }
    if (data.containsKey('waist_cm')) {
      context.handle(
        _waistCmMeta,
        waistCm.isAcceptableOrUnknown(data['waist_cm']!, _waistCmMeta),
      );
    }
    if (data.containsKey('hips_cm')) {
      context.handle(
        _hipsCmMeta,
        hipsCm.isAcceptableOrUnknown(data['hips_cm']!, _hipsCmMeta),
      );
    }
    if (data.containsKey('arm_cm')) {
      context.handle(
        _armCmMeta,
        armCm.isAcceptableOrUnknown(data['arm_cm']!, _armCmMeta),
      );
    }
    if (data.containsKey('thigh_cm')) {
      context.handle(
        _thighCmMeta,
        thighCm.isAcceptableOrUnknown(data['thigh_cm']!, _thighCmMeta),
      );
    }
    if (data.containsKey('body_fat_percent')) {
      context.handle(
        _bodyFatPercentMeta,
        bodyFatPercent.isAcceptableOrUnknown(
          data['body_fat_percent']!,
          _bodyFatPercentMeta,
        ),
      );
    }
    if (data.containsKey('daily_life')) {
      context.handle(
        _dailyLifeMeta,
        dailyLife.isAcceptableOrUnknown(data['daily_life']!, _dailyLifeMeta),
      );
    }
    if (data.containsKey('training')) {
      context.handle(
        _trainingMeta,
        training.isAcceptableOrUnknown(data['training']!, _trainingMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      birthDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}birth_day'],
      ),
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      ),
      heightCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}height_cm'],
      ),
      neckCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}neck_cm'],
      ),
      chestCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}chest_cm'],
      ),
      waistCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}waist_cm'],
      ),
      hipsCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hips_cm'],
      ),
      armCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}arm_cm'],
      ),
      thighCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}thigh_cm'],
      ),
      bodyFatPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}body_fat_percent'],
      ),
      dailyLife: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}daily_life'],
      ),
      training: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}training'],
      ),
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }
}

class ProfileRow extends DataClass implements Insertable<ProfileRow> {
  final int id;
  final String? birthDay;
  final String? gender;
  final double? heightCm;
  final double? neckCm;
  final double? chestCm;
  final double? waistCm;
  final double? hipsCm;
  final double? armCm;
  final double? thighCm;
  final double? bodyFatPercent;
  final String? dailyLife;
  final String? training;
  const ProfileRow({
    required this.id,
    this.birthDay,
    this.gender,
    this.heightCm,
    this.neckCm,
    this.chestCm,
    this.waistCm,
    this.hipsCm,
    this.armCm,
    this.thighCm,
    this.bodyFatPercent,
    this.dailyLife,
    this.training,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || birthDay != null) {
      map['birth_day'] = Variable<String>(birthDay);
    }
    if (!nullToAbsent || gender != null) {
      map['gender'] = Variable<String>(gender);
    }
    if (!nullToAbsent || heightCm != null) {
      map['height_cm'] = Variable<double>(heightCm);
    }
    if (!nullToAbsent || neckCm != null) {
      map['neck_cm'] = Variable<double>(neckCm);
    }
    if (!nullToAbsent || chestCm != null) {
      map['chest_cm'] = Variable<double>(chestCm);
    }
    if (!nullToAbsent || waistCm != null) {
      map['waist_cm'] = Variable<double>(waistCm);
    }
    if (!nullToAbsent || hipsCm != null) {
      map['hips_cm'] = Variable<double>(hipsCm);
    }
    if (!nullToAbsent || armCm != null) {
      map['arm_cm'] = Variable<double>(armCm);
    }
    if (!nullToAbsent || thighCm != null) {
      map['thigh_cm'] = Variable<double>(thighCm);
    }
    if (!nullToAbsent || bodyFatPercent != null) {
      map['body_fat_percent'] = Variable<double>(bodyFatPercent);
    }
    if (!nullToAbsent || dailyLife != null) {
      map['daily_life'] = Variable<String>(dailyLife);
    }
    if (!nullToAbsent || training != null) {
      map['training'] = Variable<String>(training);
    }
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      id: Value(id),
      birthDay: birthDay == null && nullToAbsent
          ? const Value.absent()
          : Value(birthDay),
      gender: gender == null && nullToAbsent
          ? const Value.absent()
          : Value(gender),
      heightCm: heightCm == null && nullToAbsent
          ? const Value.absent()
          : Value(heightCm),
      neckCm: neckCm == null && nullToAbsent
          ? const Value.absent()
          : Value(neckCm),
      chestCm: chestCm == null && nullToAbsent
          ? const Value.absent()
          : Value(chestCm),
      waistCm: waistCm == null && nullToAbsent
          ? const Value.absent()
          : Value(waistCm),
      hipsCm: hipsCm == null && nullToAbsent
          ? const Value.absent()
          : Value(hipsCm),
      armCm: armCm == null && nullToAbsent
          ? const Value.absent()
          : Value(armCm),
      thighCm: thighCm == null && nullToAbsent
          ? const Value.absent()
          : Value(thighCm),
      bodyFatPercent: bodyFatPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(bodyFatPercent),
      dailyLife: dailyLife == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyLife),
      training: training == null && nullToAbsent
          ? const Value.absent()
          : Value(training),
    );
  }

  factory ProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProfileRow(
      id: serializer.fromJson<int>(json['id']),
      birthDay: serializer.fromJson<String?>(json['birthDay']),
      gender: serializer.fromJson<String?>(json['gender']),
      heightCm: serializer.fromJson<double?>(json['heightCm']),
      neckCm: serializer.fromJson<double?>(json['neckCm']),
      chestCm: serializer.fromJson<double?>(json['chestCm']),
      waistCm: serializer.fromJson<double?>(json['waistCm']),
      hipsCm: serializer.fromJson<double?>(json['hipsCm']),
      armCm: serializer.fromJson<double?>(json['armCm']),
      thighCm: serializer.fromJson<double?>(json['thighCm']),
      bodyFatPercent: serializer.fromJson<double?>(json['bodyFatPercent']),
      dailyLife: serializer.fromJson<String?>(json['dailyLife']),
      training: serializer.fromJson<String?>(json['training']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'birthDay': serializer.toJson<String?>(birthDay),
      'gender': serializer.toJson<String?>(gender),
      'heightCm': serializer.toJson<double?>(heightCm),
      'neckCm': serializer.toJson<double?>(neckCm),
      'chestCm': serializer.toJson<double?>(chestCm),
      'waistCm': serializer.toJson<double?>(waistCm),
      'hipsCm': serializer.toJson<double?>(hipsCm),
      'armCm': serializer.toJson<double?>(armCm),
      'thighCm': serializer.toJson<double?>(thighCm),
      'bodyFatPercent': serializer.toJson<double?>(bodyFatPercent),
      'dailyLife': serializer.toJson<String?>(dailyLife),
      'training': serializer.toJson<String?>(training),
    };
  }

  ProfileRow copyWith({
    int? id,
    Value<String?> birthDay = const Value.absent(),
    Value<String?> gender = const Value.absent(),
    Value<double?> heightCm = const Value.absent(),
    Value<double?> neckCm = const Value.absent(),
    Value<double?> chestCm = const Value.absent(),
    Value<double?> waistCm = const Value.absent(),
    Value<double?> hipsCm = const Value.absent(),
    Value<double?> armCm = const Value.absent(),
    Value<double?> thighCm = const Value.absent(),
    Value<double?> bodyFatPercent = const Value.absent(),
    Value<String?> dailyLife = const Value.absent(),
    Value<String?> training = const Value.absent(),
  }) => ProfileRow(
    id: id ?? this.id,
    birthDay: birthDay.present ? birthDay.value : this.birthDay,
    gender: gender.present ? gender.value : this.gender,
    heightCm: heightCm.present ? heightCm.value : this.heightCm,
    neckCm: neckCm.present ? neckCm.value : this.neckCm,
    chestCm: chestCm.present ? chestCm.value : this.chestCm,
    waistCm: waistCm.present ? waistCm.value : this.waistCm,
    hipsCm: hipsCm.present ? hipsCm.value : this.hipsCm,
    armCm: armCm.present ? armCm.value : this.armCm,
    thighCm: thighCm.present ? thighCm.value : this.thighCm,
    bodyFatPercent: bodyFatPercent.present
        ? bodyFatPercent.value
        : this.bodyFatPercent,
    dailyLife: dailyLife.present ? dailyLife.value : this.dailyLife,
    training: training.present ? training.value : this.training,
  );
  ProfileRow copyWithCompanion(ProfilesCompanion data) {
    return ProfileRow(
      id: data.id.present ? data.id.value : this.id,
      birthDay: data.birthDay.present ? data.birthDay.value : this.birthDay,
      gender: data.gender.present ? data.gender.value : this.gender,
      heightCm: data.heightCm.present ? data.heightCm.value : this.heightCm,
      neckCm: data.neckCm.present ? data.neckCm.value : this.neckCm,
      chestCm: data.chestCm.present ? data.chestCm.value : this.chestCm,
      waistCm: data.waistCm.present ? data.waistCm.value : this.waistCm,
      hipsCm: data.hipsCm.present ? data.hipsCm.value : this.hipsCm,
      armCm: data.armCm.present ? data.armCm.value : this.armCm,
      thighCm: data.thighCm.present ? data.thighCm.value : this.thighCm,
      bodyFatPercent: data.bodyFatPercent.present
          ? data.bodyFatPercent.value
          : this.bodyFatPercent,
      dailyLife: data.dailyLife.present ? data.dailyLife.value : this.dailyLife,
      training: data.training.present ? data.training.value : this.training,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProfileRow(')
          ..write('id: $id, ')
          ..write('birthDay: $birthDay, ')
          ..write('gender: $gender, ')
          ..write('heightCm: $heightCm, ')
          ..write('neckCm: $neckCm, ')
          ..write('chestCm: $chestCm, ')
          ..write('waistCm: $waistCm, ')
          ..write('hipsCm: $hipsCm, ')
          ..write('armCm: $armCm, ')
          ..write('thighCm: $thighCm, ')
          ..write('bodyFatPercent: $bodyFatPercent, ')
          ..write('dailyLife: $dailyLife, ')
          ..write('training: $training')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    birthDay,
    gender,
    heightCm,
    neckCm,
    chestCm,
    waistCm,
    hipsCm,
    armCm,
    thighCm,
    bodyFatPercent,
    dailyLife,
    training,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfileRow &&
          other.id == this.id &&
          other.birthDay == this.birthDay &&
          other.gender == this.gender &&
          other.heightCm == this.heightCm &&
          other.neckCm == this.neckCm &&
          other.chestCm == this.chestCm &&
          other.waistCm == this.waistCm &&
          other.hipsCm == this.hipsCm &&
          other.armCm == this.armCm &&
          other.thighCm == this.thighCm &&
          other.bodyFatPercent == this.bodyFatPercent &&
          other.dailyLife == this.dailyLife &&
          other.training == this.training);
}

class ProfilesCompanion extends UpdateCompanion<ProfileRow> {
  final Value<int> id;
  final Value<String?> birthDay;
  final Value<String?> gender;
  final Value<double?> heightCm;
  final Value<double?> neckCm;
  final Value<double?> chestCm;
  final Value<double?> waistCm;
  final Value<double?> hipsCm;
  final Value<double?> armCm;
  final Value<double?> thighCm;
  final Value<double?> bodyFatPercent;
  final Value<String?> dailyLife;
  final Value<String?> training;
  const ProfilesCompanion({
    this.id = const Value.absent(),
    this.birthDay = const Value.absent(),
    this.gender = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.neckCm = const Value.absent(),
    this.chestCm = const Value.absent(),
    this.waistCm = const Value.absent(),
    this.hipsCm = const Value.absent(),
    this.armCm = const Value.absent(),
    this.thighCm = const Value.absent(),
    this.bodyFatPercent = const Value.absent(),
    this.dailyLife = const Value.absent(),
    this.training = const Value.absent(),
  });
  ProfilesCompanion.insert({
    this.id = const Value.absent(),
    this.birthDay = const Value.absent(),
    this.gender = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.neckCm = const Value.absent(),
    this.chestCm = const Value.absent(),
    this.waistCm = const Value.absent(),
    this.hipsCm = const Value.absent(),
    this.armCm = const Value.absent(),
    this.thighCm = const Value.absent(),
    this.bodyFatPercent = const Value.absent(),
    this.dailyLife = const Value.absent(),
    this.training = const Value.absent(),
  });
  static Insertable<ProfileRow> custom({
    Expression<int>? id,
    Expression<String>? birthDay,
    Expression<String>? gender,
    Expression<double>? heightCm,
    Expression<double>? neckCm,
    Expression<double>? chestCm,
    Expression<double>? waistCm,
    Expression<double>? hipsCm,
    Expression<double>? armCm,
    Expression<double>? thighCm,
    Expression<double>? bodyFatPercent,
    Expression<String>? dailyLife,
    Expression<String>? training,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (birthDay != null) 'birth_day': birthDay,
      if (gender != null) 'gender': gender,
      if (heightCm != null) 'height_cm': heightCm,
      if (neckCm != null) 'neck_cm': neckCm,
      if (chestCm != null) 'chest_cm': chestCm,
      if (waistCm != null) 'waist_cm': waistCm,
      if (hipsCm != null) 'hips_cm': hipsCm,
      if (armCm != null) 'arm_cm': armCm,
      if (thighCm != null) 'thigh_cm': thighCm,
      if (bodyFatPercent != null) 'body_fat_percent': bodyFatPercent,
      if (dailyLife != null) 'daily_life': dailyLife,
      if (training != null) 'training': training,
    });
  }

  ProfilesCompanion copyWith({
    Value<int>? id,
    Value<String?>? birthDay,
    Value<String?>? gender,
    Value<double?>? heightCm,
    Value<double?>? neckCm,
    Value<double?>? chestCm,
    Value<double?>? waistCm,
    Value<double?>? hipsCm,
    Value<double?>? armCm,
    Value<double?>? thighCm,
    Value<double?>? bodyFatPercent,
    Value<String?>? dailyLife,
    Value<String?>? training,
  }) {
    return ProfilesCompanion(
      id: id ?? this.id,
      birthDay: birthDay ?? this.birthDay,
      gender: gender ?? this.gender,
      heightCm: heightCm ?? this.heightCm,
      neckCm: neckCm ?? this.neckCm,
      chestCm: chestCm ?? this.chestCm,
      waistCm: waistCm ?? this.waistCm,
      hipsCm: hipsCm ?? this.hipsCm,
      armCm: armCm ?? this.armCm,
      thighCm: thighCm ?? this.thighCm,
      bodyFatPercent: bodyFatPercent ?? this.bodyFatPercent,
      dailyLife: dailyLife ?? this.dailyLife,
      training: training ?? this.training,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (birthDay.present) {
      map['birth_day'] = Variable<String>(birthDay.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (heightCm.present) {
      map['height_cm'] = Variable<double>(heightCm.value);
    }
    if (neckCm.present) {
      map['neck_cm'] = Variable<double>(neckCm.value);
    }
    if (chestCm.present) {
      map['chest_cm'] = Variable<double>(chestCm.value);
    }
    if (waistCm.present) {
      map['waist_cm'] = Variable<double>(waistCm.value);
    }
    if (hipsCm.present) {
      map['hips_cm'] = Variable<double>(hipsCm.value);
    }
    if (armCm.present) {
      map['arm_cm'] = Variable<double>(armCm.value);
    }
    if (thighCm.present) {
      map['thigh_cm'] = Variable<double>(thighCm.value);
    }
    if (bodyFatPercent.present) {
      map['body_fat_percent'] = Variable<double>(bodyFatPercent.value);
    }
    if (dailyLife.present) {
      map['daily_life'] = Variable<String>(dailyLife.value);
    }
    if (training.present) {
      map['training'] = Variable<String>(training.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('id: $id, ')
          ..write('birthDay: $birthDay, ')
          ..write('gender: $gender, ')
          ..write('heightCm: $heightCm, ')
          ..write('neckCm: $neckCm, ')
          ..write('chestCm: $chestCm, ')
          ..write('waistCm: $waistCm, ')
          ..write('hipsCm: $hipsCm, ')
          ..write('armCm: $armCm, ')
          ..write('thighCm: $thighCm, ')
          ..write('bodyFatPercent: $bodyFatPercent, ')
          ..write('dailyLife: $dailyLife, ')
          ..write('training: $training')
          ..write(')'))
        .toString();
  }
}

class $MeasurementsTable extends Measurements
    with TableInfo<$MeasurementsTable, MeasurementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MeasurementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _neckCmMeta = const VerificationMeta('neckCm');
  @override
  late final GeneratedColumn<double> neckCm = GeneratedColumn<double>(
    'neck_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chestCmMeta = const VerificationMeta(
    'chestCm',
  );
  @override
  late final GeneratedColumn<double> chestCm = GeneratedColumn<double>(
    'chest_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waistCmMeta = const VerificationMeta(
    'waistCm',
  );
  @override
  late final GeneratedColumn<double> waistCm = GeneratedColumn<double>(
    'waist_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hipsCmMeta = const VerificationMeta('hipsCm');
  @override
  late final GeneratedColumn<double> hipsCm = GeneratedColumn<double>(
    'hips_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _armCmMeta = const VerificationMeta('armCm');
  @override
  late final GeneratedColumn<double> armCm = GeneratedColumn<double>(
    'arm_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thighCmMeta = const VerificationMeta(
    'thighCm',
  );
  @override
  late final GeneratedColumn<double> thighCm = GeneratedColumn<double>(
    'thigh_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyFatPercentMeta = const VerificationMeta(
    'bodyFatPercent',
  );
  @override
  late final GeneratedColumn<double> bodyFatPercent = GeneratedColumn<double>(
    'body_fat_percent',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    day,
    neckCm,
    chestCm,
    waistCm,
    hipsCm,
    armCm,
    thighCm,
    bodyFatPercent,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'measurements';
  @override
  VerificationContext validateIntegrity(
    Insertable<MeasurementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('neck_cm')) {
      context.handle(
        _neckCmMeta,
        neckCm.isAcceptableOrUnknown(data['neck_cm']!, _neckCmMeta),
      );
    }
    if (data.containsKey('chest_cm')) {
      context.handle(
        _chestCmMeta,
        chestCm.isAcceptableOrUnknown(data['chest_cm']!, _chestCmMeta),
      );
    }
    if (data.containsKey('waist_cm')) {
      context.handle(
        _waistCmMeta,
        waistCm.isAcceptableOrUnknown(data['waist_cm']!, _waistCmMeta),
      );
    }
    if (data.containsKey('hips_cm')) {
      context.handle(
        _hipsCmMeta,
        hipsCm.isAcceptableOrUnknown(data['hips_cm']!, _hipsCmMeta),
      );
    }
    if (data.containsKey('arm_cm')) {
      context.handle(
        _armCmMeta,
        armCm.isAcceptableOrUnknown(data['arm_cm']!, _armCmMeta),
      );
    }
    if (data.containsKey('thigh_cm')) {
      context.handle(
        _thighCmMeta,
        thighCm.isAcceptableOrUnknown(data['thigh_cm']!, _thighCmMeta),
      );
    }
    if (data.containsKey('body_fat_percent')) {
      context.handle(
        _bodyFatPercentMeta,
        bodyFatPercent.isAcceptableOrUnknown(
          data['body_fat_percent']!,
          _bodyFatPercentMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  MeasurementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MeasurementRow(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      neckCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}neck_cm'],
      ),
      chestCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}chest_cm'],
      ),
      waistCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}waist_cm'],
      ),
      hipsCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hips_cm'],
      ),
      armCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}arm_cm'],
      ),
      thighCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}thigh_cm'],
      ),
      bodyFatPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}body_fat_percent'],
      ),
    );
  }

  @override
  $MeasurementsTable createAlias(String alias) {
    return $MeasurementsTable(attachedDatabase, alias);
  }
}

class MeasurementRow extends DataClass implements Insertable<MeasurementRow> {
  final String day;
  final double? neckCm;
  final double? chestCm;
  final double? waistCm;
  final double? hipsCm;
  final double? armCm;
  final double? thighCm;
  final double? bodyFatPercent;
  const MeasurementRow({
    required this.day,
    this.neckCm,
    this.chestCm,
    this.waistCm,
    this.hipsCm,
    this.armCm,
    this.thighCm,
    this.bodyFatPercent,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    if (!nullToAbsent || neckCm != null) {
      map['neck_cm'] = Variable<double>(neckCm);
    }
    if (!nullToAbsent || chestCm != null) {
      map['chest_cm'] = Variable<double>(chestCm);
    }
    if (!nullToAbsent || waistCm != null) {
      map['waist_cm'] = Variable<double>(waistCm);
    }
    if (!nullToAbsent || hipsCm != null) {
      map['hips_cm'] = Variable<double>(hipsCm);
    }
    if (!nullToAbsent || armCm != null) {
      map['arm_cm'] = Variable<double>(armCm);
    }
    if (!nullToAbsent || thighCm != null) {
      map['thigh_cm'] = Variable<double>(thighCm);
    }
    if (!nullToAbsent || bodyFatPercent != null) {
      map['body_fat_percent'] = Variable<double>(bodyFatPercent);
    }
    return map;
  }

  MeasurementsCompanion toCompanion(bool nullToAbsent) {
    return MeasurementsCompanion(
      day: Value(day),
      neckCm: neckCm == null && nullToAbsent
          ? const Value.absent()
          : Value(neckCm),
      chestCm: chestCm == null && nullToAbsent
          ? const Value.absent()
          : Value(chestCm),
      waistCm: waistCm == null && nullToAbsent
          ? const Value.absent()
          : Value(waistCm),
      hipsCm: hipsCm == null && nullToAbsent
          ? const Value.absent()
          : Value(hipsCm),
      armCm: armCm == null && nullToAbsent
          ? const Value.absent()
          : Value(armCm),
      thighCm: thighCm == null && nullToAbsent
          ? const Value.absent()
          : Value(thighCm),
      bodyFatPercent: bodyFatPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(bodyFatPercent),
    );
  }

  factory MeasurementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MeasurementRow(
      day: serializer.fromJson<String>(json['day']),
      neckCm: serializer.fromJson<double?>(json['neckCm']),
      chestCm: serializer.fromJson<double?>(json['chestCm']),
      waistCm: serializer.fromJson<double?>(json['waistCm']),
      hipsCm: serializer.fromJson<double?>(json['hipsCm']),
      armCm: serializer.fromJson<double?>(json['armCm']),
      thighCm: serializer.fromJson<double?>(json['thighCm']),
      bodyFatPercent: serializer.fromJson<double?>(json['bodyFatPercent']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'neckCm': serializer.toJson<double?>(neckCm),
      'chestCm': serializer.toJson<double?>(chestCm),
      'waistCm': serializer.toJson<double?>(waistCm),
      'hipsCm': serializer.toJson<double?>(hipsCm),
      'armCm': serializer.toJson<double?>(armCm),
      'thighCm': serializer.toJson<double?>(thighCm),
      'bodyFatPercent': serializer.toJson<double?>(bodyFatPercent),
    };
  }

  MeasurementRow copyWith({
    String? day,
    Value<double?> neckCm = const Value.absent(),
    Value<double?> chestCm = const Value.absent(),
    Value<double?> waistCm = const Value.absent(),
    Value<double?> hipsCm = const Value.absent(),
    Value<double?> armCm = const Value.absent(),
    Value<double?> thighCm = const Value.absent(),
    Value<double?> bodyFatPercent = const Value.absent(),
  }) => MeasurementRow(
    day: day ?? this.day,
    neckCm: neckCm.present ? neckCm.value : this.neckCm,
    chestCm: chestCm.present ? chestCm.value : this.chestCm,
    waistCm: waistCm.present ? waistCm.value : this.waistCm,
    hipsCm: hipsCm.present ? hipsCm.value : this.hipsCm,
    armCm: armCm.present ? armCm.value : this.armCm,
    thighCm: thighCm.present ? thighCm.value : this.thighCm,
    bodyFatPercent: bodyFatPercent.present
        ? bodyFatPercent.value
        : this.bodyFatPercent,
  );
  MeasurementRow copyWithCompanion(MeasurementsCompanion data) {
    return MeasurementRow(
      day: data.day.present ? data.day.value : this.day,
      neckCm: data.neckCm.present ? data.neckCm.value : this.neckCm,
      chestCm: data.chestCm.present ? data.chestCm.value : this.chestCm,
      waistCm: data.waistCm.present ? data.waistCm.value : this.waistCm,
      hipsCm: data.hipsCm.present ? data.hipsCm.value : this.hipsCm,
      armCm: data.armCm.present ? data.armCm.value : this.armCm,
      thighCm: data.thighCm.present ? data.thighCm.value : this.thighCm,
      bodyFatPercent: data.bodyFatPercent.present
          ? data.bodyFatPercent.value
          : this.bodyFatPercent,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MeasurementRow(')
          ..write('day: $day, ')
          ..write('neckCm: $neckCm, ')
          ..write('chestCm: $chestCm, ')
          ..write('waistCm: $waistCm, ')
          ..write('hipsCm: $hipsCm, ')
          ..write('armCm: $armCm, ')
          ..write('thighCm: $thighCm, ')
          ..write('bodyFatPercent: $bodyFatPercent')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    day,
    neckCm,
    chestCm,
    waistCm,
    hipsCm,
    armCm,
    thighCm,
    bodyFatPercent,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MeasurementRow &&
          other.day == this.day &&
          other.neckCm == this.neckCm &&
          other.chestCm == this.chestCm &&
          other.waistCm == this.waistCm &&
          other.hipsCm == this.hipsCm &&
          other.armCm == this.armCm &&
          other.thighCm == this.thighCm &&
          other.bodyFatPercent == this.bodyFatPercent);
}

class MeasurementsCompanion extends UpdateCompanion<MeasurementRow> {
  final Value<String> day;
  final Value<double?> neckCm;
  final Value<double?> chestCm;
  final Value<double?> waistCm;
  final Value<double?> hipsCm;
  final Value<double?> armCm;
  final Value<double?> thighCm;
  final Value<double?> bodyFatPercent;
  final Value<int> rowid;
  const MeasurementsCompanion({
    this.day = const Value.absent(),
    this.neckCm = const Value.absent(),
    this.chestCm = const Value.absent(),
    this.waistCm = const Value.absent(),
    this.hipsCm = const Value.absent(),
    this.armCm = const Value.absent(),
    this.thighCm = const Value.absent(),
    this.bodyFatPercent = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MeasurementsCompanion.insert({
    required String day,
    this.neckCm = const Value.absent(),
    this.chestCm = const Value.absent(),
    this.waistCm = const Value.absent(),
    this.hipsCm = const Value.absent(),
    this.armCm = const Value.absent(),
    this.thighCm = const Value.absent(),
    this.bodyFatPercent = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day);
  static Insertable<MeasurementRow> custom({
    Expression<String>? day,
    Expression<double>? neckCm,
    Expression<double>? chestCm,
    Expression<double>? waistCm,
    Expression<double>? hipsCm,
    Expression<double>? armCm,
    Expression<double>? thighCm,
    Expression<double>? bodyFatPercent,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (neckCm != null) 'neck_cm': neckCm,
      if (chestCm != null) 'chest_cm': chestCm,
      if (waistCm != null) 'waist_cm': waistCm,
      if (hipsCm != null) 'hips_cm': hipsCm,
      if (armCm != null) 'arm_cm': armCm,
      if (thighCm != null) 'thigh_cm': thighCm,
      if (bodyFatPercent != null) 'body_fat_percent': bodyFatPercent,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MeasurementsCompanion copyWith({
    Value<String>? day,
    Value<double?>? neckCm,
    Value<double?>? chestCm,
    Value<double?>? waistCm,
    Value<double?>? hipsCm,
    Value<double?>? armCm,
    Value<double?>? thighCm,
    Value<double?>? bodyFatPercent,
    Value<int>? rowid,
  }) {
    return MeasurementsCompanion(
      day: day ?? this.day,
      neckCm: neckCm ?? this.neckCm,
      chestCm: chestCm ?? this.chestCm,
      waistCm: waistCm ?? this.waistCm,
      hipsCm: hipsCm ?? this.hipsCm,
      armCm: armCm ?? this.armCm,
      thighCm: thighCm ?? this.thighCm,
      bodyFatPercent: bodyFatPercent ?? this.bodyFatPercent,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (neckCm.present) {
      map['neck_cm'] = Variable<double>(neckCm.value);
    }
    if (chestCm.present) {
      map['chest_cm'] = Variable<double>(chestCm.value);
    }
    if (waistCm.present) {
      map['waist_cm'] = Variable<double>(waistCm.value);
    }
    if (hipsCm.present) {
      map['hips_cm'] = Variable<double>(hipsCm.value);
    }
    if (armCm.present) {
      map['arm_cm'] = Variable<double>(armCm.value);
    }
    if (thighCm.present) {
      map['thigh_cm'] = Variable<double>(thighCm.value);
    }
    if (bodyFatPercent.present) {
      map['body_fat_percent'] = Variable<double>(bodyFatPercent.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MeasurementsCompanion(')
          ..write('day: $day, ')
          ..write('neckCm: $neckCm, ')
          ..write('chestCm: $chestCm, ')
          ..write('waistCm: $waistCm, ')
          ..write('hipsCm: $hipsCm, ')
          ..write('armCm: $armCm, ')
          ..write('thighCm: $thighCm, ')
          ..write('bodyFatPercent: $bodyFatPercent, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MealTimesTable extends MealTimes
    with TableInfo<$MealTimesTable, MealTimeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealTimesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, kind, minutes];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_times';
  @override
  VerificationContext validateIntegrity(
    Insertable<MealTimeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    } else if (isInserting) {
      context.missing(_minutesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MealTimeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealTimeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes'],
      )!,
    );
  }

  @override
  $MealTimesTable createAlias(String alias) {
    return $MealTimesTable(attachedDatabase, alias);
  }
}

class MealTimeRow extends DataClass implements Insertable<MealTimeRow> {
  final int id;
  final String kind;
  final int minutes;
  const MealTimeRow({
    required this.id,
    required this.kind,
    required this.minutes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    map['minutes'] = Variable<int>(minutes);
    return map;
  }

  MealTimesCompanion toCompanion(bool nullToAbsent) {
    return MealTimesCompanion(
      id: Value(id),
      kind: Value(kind),
      minutes: Value(minutes),
    );
  }

  factory MealTimeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealTimeRow(
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      minutes: serializer.fromJson<int>(json['minutes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'minutes': serializer.toJson<int>(minutes),
    };
  }

  MealTimeRow copyWith({int? id, String? kind, int? minutes}) => MealTimeRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    minutes: minutes ?? this.minutes,
  );
  MealTimeRow copyWithCompanion(MealTimesCompanion data) {
    return MealTimeRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealTimeRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('minutes: $minutes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, minutes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealTimeRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.minutes == this.minutes);
}

class MealTimesCompanion extends UpdateCompanion<MealTimeRow> {
  final Value<int> id;
  final Value<String> kind;
  final Value<int> minutes;
  const MealTimesCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.minutes = const Value.absent(),
  });
  MealTimesCompanion.insert({
    this.id = const Value.absent(),
    required String kind,
    required int minutes,
  }) : kind = Value(kind),
       minutes = Value(minutes);
  static Insertable<MealTimeRow> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<int>? minutes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (minutes != null) 'minutes': minutes,
    });
  }

  MealTimesCompanion copyWith({
    Value<int>? id,
    Value<String>? kind,
    Value<int>? minutes,
  }) {
    return MealTimesCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      minutes: minutes ?? this.minutes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealTimesCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('minutes: $minutes')
          ..write(')'))
        .toString();
  }
}

class $ActivitiesTable extends Activities
    with TableInfo<$ActivitiesTable, ActivityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _workoutIdMeta = const VerificationMeta(
    'workoutId',
  );
  @override
  late final GeneratedColumn<String> workoutId = GeneratedColumn<String>(
    'workout_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES workouts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activityMeta = const VerificationMeta(
    'activity',
  );
  @override
  late final GeneratedColumn<String> activity = GeneratedColumn<String>(
    'activity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _metMeta = const VerificationMeta('met');
  @override
  late final GeneratedColumn<double> met = GeneratedColumn<double>(
    'met',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kcalMeta = const VerificationMeta('kcal');
  @override
  late final GeneratedColumn<int> kcal = GeneratedColumn<int>(
    'kcal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    workoutId,
    day,
    activity,
    name,
    met,
    minutes,
    kcal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activities';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActivityRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('workout_id')) {
      context.handle(
        _workoutIdMeta,
        workoutId.isAcceptableOrUnknown(data['workout_id']!, _workoutIdMeta),
      );
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('activity')) {
      context.handle(
        _activityMeta,
        activity.isAcceptableOrUnknown(data['activity']!, _activityMeta),
      );
    } else if (isInserting) {
      context.missing(_activityMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('met')) {
      context.handle(
        _metMeta,
        met.isAcceptableOrUnknown(data['met']!, _metMeta),
      );
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    } else if (isInserting) {
      context.missing(_minutesMeta);
    }
    if (data.containsKey('kcal')) {
      context.handle(
        _kcalMeta,
        kcal.isAcceptableOrUnknown(data['kcal']!, _kcalMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActivityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivityRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      workoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workout_id'],
      ),
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      activity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      met: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}met'],
      ),
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes'],
      )!,
      kcal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kcal'],
      ),
    );
  }

  @override
  $ActivitiesTable createAlias(String alias) {
    return $ActivitiesTable(attachedDatabase, alias);
  }
}

class ActivityRow extends DataClass implements Insertable<ActivityRow> {
  final int id;
  final String? workoutId;
  final String day;
  final String activity;
  final String? name;
  final double? met;
  final int minutes;
  final int? kcal;
  const ActivityRow({
    required this.id,
    this.workoutId,
    required this.day,
    required this.activity,
    this.name,
    this.met,
    required this.minutes,
    this.kcal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || workoutId != null) {
      map['workout_id'] = Variable<String>(workoutId);
    }
    map['day'] = Variable<String>(day);
    map['activity'] = Variable<String>(activity);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || met != null) {
      map['met'] = Variable<double>(met);
    }
    map['minutes'] = Variable<int>(minutes);
    if (!nullToAbsent || kcal != null) {
      map['kcal'] = Variable<int>(kcal);
    }
    return map;
  }

  ActivitiesCompanion toCompanion(bool nullToAbsent) {
    return ActivitiesCompanion(
      id: Value(id),
      workoutId: workoutId == null && nullToAbsent
          ? const Value.absent()
          : Value(workoutId),
      day: Value(day),
      activity: Value(activity),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      met: met == null && nullToAbsent ? const Value.absent() : Value(met),
      minutes: Value(minutes),
      kcal: kcal == null && nullToAbsent ? const Value.absent() : Value(kcal),
    );
  }

  factory ActivityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivityRow(
      id: serializer.fromJson<int>(json['id']),
      workoutId: serializer.fromJson<String?>(json['workoutId']),
      day: serializer.fromJson<String>(json['day']),
      activity: serializer.fromJson<String>(json['activity']),
      name: serializer.fromJson<String?>(json['name']),
      met: serializer.fromJson<double?>(json['met']),
      minutes: serializer.fromJson<int>(json['minutes']),
      kcal: serializer.fromJson<int?>(json['kcal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'workoutId': serializer.toJson<String?>(workoutId),
      'day': serializer.toJson<String>(day),
      'activity': serializer.toJson<String>(activity),
      'name': serializer.toJson<String?>(name),
      'met': serializer.toJson<double?>(met),
      'minutes': serializer.toJson<int>(minutes),
      'kcal': serializer.toJson<int?>(kcal),
    };
  }

  ActivityRow copyWith({
    int? id,
    Value<String?> workoutId = const Value.absent(),
    String? day,
    String? activity,
    Value<String?> name = const Value.absent(),
    Value<double?> met = const Value.absent(),
    int? minutes,
    Value<int?> kcal = const Value.absent(),
  }) => ActivityRow(
    id: id ?? this.id,
    workoutId: workoutId.present ? workoutId.value : this.workoutId,
    day: day ?? this.day,
    activity: activity ?? this.activity,
    name: name.present ? name.value : this.name,
    met: met.present ? met.value : this.met,
    minutes: minutes ?? this.minutes,
    kcal: kcal.present ? kcal.value : this.kcal,
  );
  ActivityRow copyWithCompanion(ActivitiesCompanion data) {
    return ActivityRow(
      id: data.id.present ? data.id.value : this.id,
      workoutId: data.workoutId.present ? data.workoutId.value : this.workoutId,
      day: data.day.present ? data.day.value : this.day,
      activity: data.activity.present ? data.activity.value : this.activity,
      name: data.name.present ? data.name.value : this.name,
      met: data.met.present ? data.met.value : this.met,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
      kcal: data.kcal.present ? data.kcal.value : this.kcal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivityRow(')
          ..write('id: $id, ')
          ..write('workoutId: $workoutId, ')
          ..write('day: $day, ')
          ..write('activity: $activity, ')
          ..write('name: $name, ')
          ..write('met: $met, ')
          ..write('minutes: $minutes, ')
          ..write('kcal: $kcal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, workoutId, day, activity, name, met, minutes, kcal);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivityRow &&
          other.id == this.id &&
          other.workoutId == this.workoutId &&
          other.day == this.day &&
          other.activity == this.activity &&
          other.name == this.name &&
          other.met == this.met &&
          other.minutes == this.minutes &&
          other.kcal == this.kcal);
}

class ActivitiesCompanion extends UpdateCompanion<ActivityRow> {
  final Value<int> id;
  final Value<String?> workoutId;
  final Value<String> day;
  final Value<String> activity;
  final Value<String?> name;
  final Value<double?> met;
  final Value<int> minutes;
  final Value<int?> kcal;
  const ActivitiesCompanion({
    this.id = const Value.absent(),
    this.workoutId = const Value.absent(),
    this.day = const Value.absent(),
    this.activity = const Value.absent(),
    this.name = const Value.absent(),
    this.met = const Value.absent(),
    this.minutes = const Value.absent(),
    this.kcal = const Value.absent(),
  });
  ActivitiesCompanion.insert({
    this.id = const Value.absent(),
    this.workoutId = const Value.absent(),
    required String day,
    required String activity,
    this.name = const Value.absent(),
    this.met = const Value.absent(),
    required int minutes,
    this.kcal = const Value.absent(),
  }) : day = Value(day),
       activity = Value(activity),
       minutes = Value(minutes);
  static Insertable<ActivityRow> custom({
    Expression<int>? id,
    Expression<String>? workoutId,
    Expression<String>? day,
    Expression<String>? activity,
    Expression<String>? name,
    Expression<double>? met,
    Expression<int>? minutes,
    Expression<int>? kcal,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workoutId != null) 'workout_id': workoutId,
      if (day != null) 'day': day,
      if (activity != null) 'activity': activity,
      if (name != null) 'name': name,
      if (met != null) 'met': met,
      if (minutes != null) 'minutes': minutes,
      if (kcal != null) 'kcal': kcal,
    });
  }

  ActivitiesCompanion copyWith({
    Value<int>? id,
    Value<String?>? workoutId,
    Value<String>? day,
    Value<String>? activity,
    Value<String?>? name,
    Value<double?>? met,
    Value<int>? minutes,
    Value<int?>? kcal,
  }) {
    return ActivitiesCompanion(
      id: id ?? this.id,
      workoutId: workoutId ?? this.workoutId,
      day: day ?? this.day,
      activity: activity ?? this.activity,
      name: name ?? this.name,
      met: met ?? this.met,
      minutes: minutes ?? this.minutes,
      kcal: kcal ?? this.kcal,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (workoutId.present) {
      map['workout_id'] = Variable<String>(workoutId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (activity.present) {
      map['activity'] = Variable<String>(activity.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (met.present) {
      map['met'] = Variable<double>(met.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    if (kcal.present) {
      map['kcal'] = Variable<int>(kcal.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivitiesCompanion(')
          ..write('id: $id, ')
          ..write('workoutId: $workoutId, ')
          ..write('day: $day, ')
          ..write('activity: $activity, ')
          ..write('name: $name, ')
          ..write('met: $met, ')
          ..write('minutes: $minutes, ')
          ..write('kcal: $kcal')
          ..write(')'))
        .toString();
  }
}

class $TrainingWeekTable extends TrainingWeek
    with TableInfo<$TrainingWeekTable, TrainingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrainingWeekTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _activityMeta = const VerificationMeta(
    'activity',
  );
  @override
  late final GeneratedColumn<String> activity = GeneratedColumn<String>(
    'activity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metMeta = const VerificationMeta('met');
  @override
  late final GeneratedColumn<double> met = GeneratedColumn<double>(
    'met',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timesPerWeekMeta = const VerificationMeta(
    'timesPerWeek',
  );
  @override
  late final GeneratedColumn<int> timesPerWeek = GeneratedColumn<int>(
    'times_per_week',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    activity,
    met,
    timesPerWeek,
    minutes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'training_week';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrainingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('activity')) {
      context.handle(
        _activityMeta,
        activity.isAcceptableOrUnknown(data['activity']!, _activityMeta),
      );
    } else if (isInserting) {
      context.missing(_activityMeta);
    }
    if (data.containsKey('met')) {
      context.handle(
        _metMeta,
        met.isAcceptableOrUnknown(data['met']!, _metMeta),
      );
    } else if (isInserting) {
      context.missing(_metMeta);
    }
    if (data.containsKey('times_per_week')) {
      context.handle(
        _timesPerWeekMeta,
        timesPerWeek.isAcceptableOrUnknown(
          data['times_per_week']!,
          _timesPerWeekMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timesPerWeekMeta);
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    } else if (isInserting) {
      context.missing(_minutesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrainingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrainingRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      activity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity'],
      )!,
      met: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}met'],
      )!,
      timesPerWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}times_per_week'],
      )!,
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes'],
      )!,
    );
  }

  @override
  $TrainingWeekTable createAlias(String alias) {
    return $TrainingWeekTable(attachedDatabase, alias);
  }
}

class TrainingRow extends DataClass implements Insertable<TrainingRow> {
  final int id;
  final String activity;
  final double met;
  final int timesPerWeek;
  final int minutes;
  const TrainingRow({
    required this.id,
    required this.activity,
    required this.met,
    required this.timesPerWeek,
    required this.minutes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['activity'] = Variable<String>(activity);
    map['met'] = Variable<double>(met);
    map['times_per_week'] = Variable<int>(timesPerWeek);
    map['minutes'] = Variable<int>(minutes);
    return map;
  }

  TrainingWeekCompanion toCompanion(bool nullToAbsent) {
    return TrainingWeekCompanion(
      id: Value(id),
      activity: Value(activity),
      met: Value(met),
      timesPerWeek: Value(timesPerWeek),
      minutes: Value(minutes),
    );
  }

  factory TrainingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrainingRow(
      id: serializer.fromJson<int>(json['id']),
      activity: serializer.fromJson<String>(json['activity']),
      met: serializer.fromJson<double>(json['met']),
      timesPerWeek: serializer.fromJson<int>(json['timesPerWeek']),
      minutes: serializer.fromJson<int>(json['minutes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'activity': serializer.toJson<String>(activity),
      'met': serializer.toJson<double>(met),
      'timesPerWeek': serializer.toJson<int>(timesPerWeek),
      'minutes': serializer.toJson<int>(minutes),
    };
  }

  TrainingRow copyWith({
    int? id,
    String? activity,
    double? met,
    int? timesPerWeek,
    int? minutes,
  }) => TrainingRow(
    id: id ?? this.id,
    activity: activity ?? this.activity,
    met: met ?? this.met,
    timesPerWeek: timesPerWeek ?? this.timesPerWeek,
    minutes: minutes ?? this.minutes,
  );
  TrainingRow copyWithCompanion(TrainingWeekCompanion data) {
    return TrainingRow(
      id: data.id.present ? data.id.value : this.id,
      activity: data.activity.present ? data.activity.value : this.activity,
      met: data.met.present ? data.met.value : this.met,
      timesPerWeek: data.timesPerWeek.present
          ? data.timesPerWeek.value
          : this.timesPerWeek,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrainingRow(')
          ..write('id: $id, ')
          ..write('activity: $activity, ')
          ..write('met: $met, ')
          ..write('timesPerWeek: $timesPerWeek, ')
          ..write('minutes: $minutes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, activity, met, timesPerWeek, minutes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrainingRow &&
          other.id == this.id &&
          other.activity == this.activity &&
          other.met == this.met &&
          other.timesPerWeek == this.timesPerWeek &&
          other.minutes == this.minutes);
}

class TrainingWeekCompanion extends UpdateCompanion<TrainingRow> {
  final Value<int> id;
  final Value<String> activity;
  final Value<double> met;
  final Value<int> timesPerWeek;
  final Value<int> minutes;
  const TrainingWeekCompanion({
    this.id = const Value.absent(),
    this.activity = const Value.absent(),
    this.met = const Value.absent(),
    this.timesPerWeek = const Value.absent(),
    this.minutes = const Value.absent(),
  });
  TrainingWeekCompanion.insert({
    this.id = const Value.absent(),
    required String activity,
    required double met,
    required int timesPerWeek,
    required int minutes,
  }) : activity = Value(activity),
       met = Value(met),
       timesPerWeek = Value(timesPerWeek),
       minutes = Value(minutes);
  static Insertable<TrainingRow> custom({
    Expression<int>? id,
    Expression<String>? activity,
    Expression<double>? met,
    Expression<int>? timesPerWeek,
    Expression<int>? minutes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (activity != null) 'activity': activity,
      if (met != null) 'met': met,
      if (timesPerWeek != null) 'times_per_week': timesPerWeek,
      if (minutes != null) 'minutes': minutes,
    });
  }

  TrainingWeekCompanion copyWith({
    Value<int>? id,
    Value<String>? activity,
    Value<double>? met,
    Value<int>? timesPerWeek,
    Value<int>? minutes,
  }) {
    return TrainingWeekCompanion(
      id: id ?? this.id,
      activity: activity ?? this.activity,
      met: met ?? this.met,
      timesPerWeek: timesPerWeek ?? this.timesPerWeek,
      minutes: minutes ?? this.minutes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (activity.present) {
      map['activity'] = Variable<String>(activity.value);
    }
    if (met.present) {
      map['met'] = Variable<double>(met.value);
    }
    if (timesPerWeek.present) {
      map['times_per_week'] = Variable<int>(timesPerWeek.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrainingWeekCompanion(')
          ..write('id: $id, ')
          ..write('activity: $activity, ')
          ..write('met: $met, ')
          ..write('timesPerWeek: $timesPerWeek, ')
          ..write('minutes: $minutes')
          ..write(')'))
        .toString();
  }
}

class $TrainingGoalsTable extends TrainingGoals
    with TableInfo<$TrainingGoalsTable, TrainingGoalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrainingGoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _weekMeta = const VerificationMeta('week');
  @override
  late final GeneratedColumn<String> week = GeneratedColumn<String>(
    'week',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activityMeta = const VerificationMeta(
    'activity',
  );
  @override
  late final GeneratedColumn<String> activity = GeneratedColumn<String>(
    'activity',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timesPerWeekMeta = const VerificationMeta(
    'timesPerWeek',
  );
  @override
  late final GeneratedColumn<int> timesPerWeek = GeneratedColumn<int>(
    'times_per_week',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    week,
    activity,
    timesPerWeek,
    minutes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'training_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrainingGoalRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('week')) {
      context.handle(
        _weekMeta,
        week.isAcceptableOrUnknown(data['week']!, _weekMeta),
      );
    } else if (isInserting) {
      context.missing(_weekMeta);
    }
    if (data.containsKey('activity')) {
      context.handle(
        _activityMeta,
        activity.isAcceptableOrUnknown(data['activity']!, _activityMeta),
      );
    }
    if (data.containsKey('times_per_week')) {
      context.handle(
        _timesPerWeekMeta,
        timesPerWeek.isAcceptableOrUnknown(
          data['times_per_week']!,
          _timesPerWeekMeta,
        ),
      );
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrainingGoalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrainingGoalRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      week: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}week'],
      )!,
      activity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity'],
      ),
      timesPerWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}times_per_week'],
      )!,
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes'],
      )!,
    );
  }

  @override
  $TrainingGoalsTable createAlias(String alias) {
    return $TrainingGoalsTable(attachedDatabase, alias);
  }
}

class TrainingGoalRow extends DataClass implements Insertable<TrainingGoalRow> {
  final int id;
  final String week;
  final String? activity;
  final int timesPerWeek;
  final int minutes;
  const TrainingGoalRow({
    required this.id,
    required this.week,
    this.activity,
    required this.timesPerWeek,
    required this.minutes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['week'] = Variable<String>(week);
    if (!nullToAbsent || activity != null) {
      map['activity'] = Variable<String>(activity);
    }
    map['times_per_week'] = Variable<int>(timesPerWeek);
    map['minutes'] = Variable<int>(minutes);
    return map;
  }

  TrainingGoalsCompanion toCompanion(bool nullToAbsent) {
    return TrainingGoalsCompanion(
      id: Value(id),
      week: Value(week),
      activity: activity == null && nullToAbsent
          ? const Value.absent()
          : Value(activity),
      timesPerWeek: Value(timesPerWeek),
      minutes: Value(minutes),
    );
  }

  factory TrainingGoalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrainingGoalRow(
      id: serializer.fromJson<int>(json['id']),
      week: serializer.fromJson<String>(json['week']),
      activity: serializer.fromJson<String?>(json['activity']),
      timesPerWeek: serializer.fromJson<int>(json['timesPerWeek']),
      minutes: serializer.fromJson<int>(json['minutes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'week': serializer.toJson<String>(week),
      'activity': serializer.toJson<String?>(activity),
      'timesPerWeek': serializer.toJson<int>(timesPerWeek),
      'minutes': serializer.toJson<int>(minutes),
    };
  }

  TrainingGoalRow copyWith({
    int? id,
    String? week,
    Value<String?> activity = const Value.absent(),
    int? timesPerWeek,
    int? minutes,
  }) => TrainingGoalRow(
    id: id ?? this.id,
    week: week ?? this.week,
    activity: activity.present ? activity.value : this.activity,
    timesPerWeek: timesPerWeek ?? this.timesPerWeek,
    minutes: minutes ?? this.minutes,
  );
  TrainingGoalRow copyWithCompanion(TrainingGoalsCompanion data) {
    return TrainingGoalRow(
      id: data.id.present ? data.id.value : this.id,
      week: data.week.present ? data.week.value : this.week,
      activity: data.activity.present ? data.activity.value : this.activity,
      timesPerWeek: data.timesPerWeek.present
          ? data.timesPerWeek.value
          : this.timesPerWeek,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrainingGoalRow(')
          ..write('id: $id, ')
          ..write('week: $week, ')
          ..write('activity: $activity, ')
          ..write('timesPerWeek: $timesPerWeek, ')
          ..write('minutes: $minutes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, week, activity, timesPerWeek, minutes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrainingGoalRow &&
          other.id == this.id &&
          other.week == this.week &&
          other.activity == this.activity &&
          other.timesPerWeek == this.timesPerWeek &&
          other.minutes == this.minutes);
}

class TrainingGoalsCompanion extends UpdateCompanion<TrainingGoalRow> {
  final Value<int> id;
  final Value<String> week;
  final Value<String?> activity;
  final Value<int> timesPerWeek;
  final Value<int> minutes;
  const TrainingGoalsCompanion({
    this.id = const Value.absent(),
    this.week = const Value.absent(),
    this.activity = const Value.absent(),
    this.timesPerWeek = const Value.absent(),
    this.minutes = const Value.absent(),
  });
  TrainingGoalsCompanion.insert({
    this.id = const Value.absent(),
    required String week,
    this.activity = const Value.absent(),
    this.timesPerWeek = const Value.absent(),
    this.minutes = const Value.absent(),
  }) : week = Value(week);
  static Insertable<TrainingGoalRow> custom({
    Expression<int>? id,
    Expression<String>? week,
    Expression<String>? activity,
    Expression<int>? timesPerWeek,
    Expression<int>? minutes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (week != null) 'week': week,
      if (activity != null) 'activity': activity,
      if (timesPerWeek != null) 'times_per_week': timesPerWeek,
      if (minutes != null) 'minutes': minutes,
    });
  }

  TrainingGoalsCompanion copyWith({
    Value<int>? id,
    Value<String>? week,
    Value<String?>? activity,
    Value<int>? timesPerWeek,
    Value<int>? minutes,
  }) {
    return TrainingGoalsCompanion(
      id: id ?? this.id,
      week: week ?? this.week,
      activity: activity ?? this.activity,
      timesPerWeek: timesPerWeek ?? this.timesPerWeek,
      minutes: minutes ?? this.minutes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (week.present) {
      map['week'] = Variable<String>(week.value);
    }
    if (activity.present) {
      map['activity'] = Variable<String>(activity.value);
    }
    if (timesPerWeek.present) {
      map['times_per_week'] = Variable<int>(timesPerWeek.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrainingGoalsCompanion(')
          ..write('id: $id, ')
          ..write('week: $week, ')
          ..write('activity: $activity, ')
          ..write('timesPerWeek: $timesPerWeek, ')
          ..write('minutes: $minutes')
          ..write(')'))
        .toString();
  }
}

class $WeeksOffTable extends WeeksOff
    with TableInfo<$WeeksOffTable, WeekOffRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeeksOffTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _weekMeta = const VerificationMeta('week');
  @override
  late final GeneratedColumn<String> week = GeneratedColumn<String>(
    'week',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [week];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weeks_off';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeekOffRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('week')) {
      context.handle(
        _weekMeta,
        week.isAcceptableOrUnknown(data['week']!, _weekMeta),
      );
    } else if (isInserting) {
      context.missing(_weekMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {week};
  @override
  WeekOffRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeekOffRow(
      week: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}week'],
      )!,
    );
  }

  @override
  $WeeksOffTable createAlias(String alias) {
    return $WeeksOffTable(attachedDatabase, alias);
  }
}

class WeekOffRow extends DataClass implements Insertable<WeekOffRow> {
  final String week;
  const WeekOffRow({required this.week});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['week'] = Variable<String>(week);
    return map;
  }

  WeeksOffCompanion toCompanion(bool nullToAbsent) {
    return WeeksOffCompanion(week: Value(week));
  }

  factory WeekOffRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeekOffRow(week: serializer.fromJson<String>(json['week']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'week': serializer.toJson<String>(week)};
  }

  WeekOffRow copyWith({String? week}) => WeekOffRow(week: week ?? this.week);
  WeekOffRow copyWithCompanion(WeeksOffCompanion data) {
    return WeekOffRow(week: data.week.present ? data.week.value : this.week);
  }

  @override
  String toString() {
    return (StringBuffer('WeekOffRow(')
          ..write('week: $week')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => week.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeekOffRow && other.week == this.week);
}

class WeeksOffCompanion extends UpdateCompanion<WeekOffRow> {
  final Value<String> week;
  final Value<int> rowid;
  const WeeksOffCompanion({
    this.week = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WeeksOffCompanion.insert({
    required String week,
    this.rowid = const Value.absent(),
  }) : week = Value(week);
  static Insertable<WeekOffRow> custom({
    Expression<String>? week,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (week != null) 'week': week,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WeeksOffCompanion copyWith({Value<String>? week, Value<int>? rowid}) {
    return WeeksOffCompanion(
      week: week ?? this.week,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (week.present) {
      map['week'] = Variable<String>(week.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeeksOffCompanion(')
          ..write('week: $week, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StepsTable extends Steps with TableInfo<$StepsTable, StepsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StepsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepsMeta = const VerificationMeta('steps');
  @override
  late final GeneratedColumn<int> steps = GeneratedColumn<int>(
    'steps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [day, steps];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'steps';
  @override
  VerificationContext validateIntegrity(
    Insertable<StepsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('steps')) {
      context.handle(
        _stepsMeta,
        steps.isAcceptableOrUnknown(data['steps']!, _stepsMeta),
      );
    } else if (isInserting) {
      context.missing(_stepsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  StepsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StepsRow(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      steps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}steps'],
      )!,
    );
  }

  @override
  $StepsTable createAlias(String alias) {
    return $StepsTable(attachedDatabase, alias);
  }
}

class StepsRow extends DataClass implements Insertable<StepsRow> {
  final String day;
  final int steps;
  const StepsRow({required this.day, required this.steps});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['steps'] = Variable<int>(steps);
    return map;
  }

  StepsCompanion toCompanion(bool nullToAbsent) {
    return StepsCompanion(day: Value(day), steps: Value(steps));
  }

  factory StepsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StepsRow(
      day: serializer.fromJson<String>(json['day']),
      steps: serializer.fromJson<int>(json['steps']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'steps': serializer.toJson<int>(steps),
    };
  }

  StepsRow copyWith({String? day, int? steps}) =>
      StepsRow(day: day ?? this.day, steps: steps ?? this.steps);
  StepsRow copyWithCompanion(StepsCompanion data) {
    return StepsRow(
      day: data.day.present ? data.day.value : this.day,
      steps: data.steps.present ? data.steps.value : this.steps,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StepsRow(')
          ..write('day: $day, ')
          ..write('steps: $steps')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, steps);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StepsRow && other.day == this.day && other.steps == this.steps);
}

class StepsCompanion extends UpdateCompanion<StepsRow> {
  final Value<String> day;
  final Value<int> steps;
  final Value<int> rowid;
  const StepsCompanion({
    this.day = const Value.absent(),
    this.steps = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StepsCompanion.insert({
    required String day,
    required int steps,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       steps = Value(steps);
  static Insertable<StepsRow> custom({
    Expression<String>? day,
    Expression<int>? steps,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (steps != null) 'steps': steps,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StepsCompanion copyWith({
    Value<String>? day,
    Value<int>? steps,
    Value<int>? rowid,
  }) {
    return StepsCompanion(
      day: day ?? this.day,
      steps: steps ?? this.steps,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (steps.present) {
      map['steps'] = Variable<int>(steps.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StepsCompanion(')
          ..write('day: $day, ')
          ..write('steps: $steps, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HealthActivitiesTable extends HealthActivities
    with TableInfo<$HealthActivitiesTable, HealthActivityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthActivitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activityMeta = const VerificationMeta(
    'activity',
  );
  @override
  late final GeneratedColumn<String> activity = GeneratedColumn<String>(
    'activity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kcalMeta = const VerificationMeta('kcal');
  @override
  late final GeneratedColumn<int> kcal = GeneratedColumn<int>(
    'kcal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _includesRestMeta = const VerificationMeta(
    'includesRest',
  );
  @override
  late final GeneratedColumn<bool> includesRest = GeneratedColumn<bool>(
    'includes_rest',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("includes_rest" IN (0, 1))',
    ),
  );
  static const VerificationMeta _stepsMeta = const VerificationMeta('steps');
  @override
  late final GeneratedColumn<int> steps = GeneratedColumn<int>(
    'steps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _appMeta = const VerificationMeta('app');
  @override
  late final GeneratedColumn<String> app = GeneratedColumn<String>(
    'app',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hiddenMeta = const VerificationMeta('hidden');
  @override
  late final GeneratedColumn<bool> hidden = GeneratedColumn<bool>(
    'hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hidden" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    day,
    activity,
    name,
    minutes,
    kcal,
    includesRest,
    steps,
    app,
    hidden,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_activities';
  @override
  VerificationContext validateIntegrity(
    Insertable<HealthActivityRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('activity')) {
      context.handle(
        _activityMeta,
        activity.isAcceptableOrUnknown(data['activity']!, _activityMeta),
      );
    } else if (isInserting) {
      context.missing(_activityMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    } else if (isInserting) {
      context.missing(_minutesMeta);
    }
    if (data.containsKey('kcal')) {
      context.handle(
        _kcalMeta,
        kcal.isAcceptableOrUnknown(data['kcal']!, _kcalMeta),
      );
    }
    if (data.containsKey('includes_rest')) {
      context.handle(
        _includesRestMeta,
        includesRest.isAcceptableOrUnknown(
          data['includes_rest']!,
          _includesRestMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_includesRestMeta);
    }
    if (data.containsKey('steps')) {
      context.handle(
        _stepsMeta,
        steps.isAcceptableOrUnknown(data['steps']!, _stepsMeta),
      );
    }
    if (data.containsKey('app')) {
      context.handle(
        _appMeta,
        app.isAcceptableOrUnknown(data['app']!, _appMeta),
      );
    } else if (isInserting) {
      context.missing(_appMeta);
    }
    if (data.containsKey('hidden')) {
      context.handle(
        _hiddenMeta,
        hidden.isAcceptableOrUnknown(data['hidden']!, _hiddenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HealthActivityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthActivityRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      activity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes'],
      )!,
      kcal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kcal'],
      ),
      includesRest: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}includes_rest'],
      )!,
      steps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}steps'],
      ),
      app: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app'],
      )!,
      hidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hidden'],
      )!,
    );
  }

  @override
  $HealthActivitiesTable createAlias(String alias) {
    return $HealthActivitiesTable(attachedDatabase, alias);
  }
}

class HealthActivityRow extends DataClass
    implements Insertable<HealthActivityRow> {
  final String id;
  final String day;
  final String activity;
  final String? name;
  final int minutes;
  final int? kcal;
  final bool includesRest;
  final int? steps;
  final String app;
  final bool hidden;
  const HealthActivityRow({
    required this.id,
    required this.day,
    required this.activity,
    this.name,
    required this.minutes,
    this.kcal,
    required this.includesRest,
    this.steps,
    required this.app,
    required this.hidden,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['day'] = Variable<String>(day);
    map['activity'] = Variable<String>(activity);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    map['minutes'] = Variable<int>(minutes);
    if (!nullToAbsent || kcal != null) {
      map['kcal'] = Variable<int>(kcal);
    }
    map['includes_rest'] = Variable<bool>(includesRest);
    if (!nullToAbsent || steps != null) {
      map['steps'] = Variable<int>(steps);
    }
    map['app'] = Variable<String>(app);
    map['hidden'] = Variable<bool>(hidden);
    return map;
  }

  HealthActivitiesCompanion toCompanion(bool nullToAbsent) {
    return HealthActivitiesCompanion(
      id: Value(id),
      day: Value(day),
      activity: Value(activity),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      minutes: Value(minutes),
      kcal: kcal == null && nullToAbsent ? const Value.absent() : Value(kcal),
      includesRest: Value(includesRest),
      steps: steps == null && nullToAbsent
          ? const Value.absent()
          : Value(steps),
      app: Value(app),
      hidden: Value(hidden),
    );
  }

  factory HealthActivityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthActivityRow(
      id: serializer.fromJson<String>(json['id']),
      day: serializer.fromJson<String>(json['day']),
      activity: serializer.fromJson<String>(json['activity']),
      name: serializer.fromJson<String?>(json['name']),
      minutes: serializer.fromJson<int>(json['minutes']),
      kcal: serializer.fromJson<int?>(json['kcal']),
      includesRest: serializer.fromJson<bool>(json['includesRest']),
      steps: serializer.fromJson<int?>(json['steps']),
      app: serializer.fromJson<String>(json['app']),
      hidden: serializer.fromJson<bool>(json['hidden']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'day': serializer.toJson<String>(day),
      'activity': serializer.toJson<String>(activity),
      'name': serializer.toJson<String?>(name),
      'minutes': serializer.toJson<int>(minutes),
      'kcal': serializer.toJson<int?>(kcal),
      'includesRest': serializer.toJson<bool>(includesRest),
      'steps': serializer.toJson<int?>(steps),
      'app': serializer.toJson<String>(app),
      'hidden': serializer.toJson<bool>(hidden),
    };
  }

  HealthActivityRow copyWith({
    String? id,
    String? day,
    String? activity,
    Value<String?> name = const Value.absent(),
    int? minutes,
    Value<int?> kcal = const Value.absent(),
    bool? includesRest,
    Value<int?> steps = const Value.absent(),
    String? app,
    bool? hidden,
  }) => HealthActivityRow(
    id: id ?? this.id,
    day: day ?? this.day,
    activity: activity ?? this.activity,
    name: name.present ? name.value : this.name,
    minutes: minutes ?? this.minutes,
    kcal: kcal.present ? kcal.value : this.kcal,
    includesRest: includesRest ?? this.includesRest,
    steps: steps.present ? steps.value : this.steps,
    app: app ?? this.app,
    hidden: hidden ?? this.hidden,
  );
  HealthActivityRow copyWithCompanion(HealthActivitiesCompanion data) {
    return HealthActivityRow(
      id: data.id.present ? data.id.value : this.id,
      day: data.day.present ? data.day.value : this.day,
      activity: data.activity.present ? data.activity.value : this.activity,
      name: data.name.present ? data.name.value : this.name,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
      kcal: data.kcal.present ? data.kcal.value : this.kcal,
      includesRest: data.includesRest.present
          ? data.includesRest.value
          : this.includesRest,
      steps: data.steps.present ? data.steps.value : this.steps,
      app: data.app.present ? data.app.value : this.app,
      hidden: data.hidden.present ? data.hidden.value : this.hidden,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthActivityRow(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('activity: $activity, ')
          ..write('name: $name, ')
          ..write('minutes: $minutes, ')
          ..write('kcal: $kcal, ')
          ..write('includesRest: $includesRest, ')
          ..write('steps: $steps, ')
          ..write('app: $app, ')
          ..write('hidden: $hidden')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    day,
    activity,
    name,
    minutes,
    kcal,
    includesRest,
    steps,
    app,
    hidden,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthActivityRow &&
          other.id == this.id &&
          other.day == this.day &&
          other.activity == this.activity &&
          other.name == this.name &&
          other.minutes == this.minutes &&
          other.kcal == this.kcal &&
          other.includesRest == this.includesRest &&
          other.steps == this.steps &&
          other.app == this.app &&
          other.hidden == this.hidden);
}

class HealthActivitiesCompanion extends UpdateCompanion<HealthActivityRow> {
  final Value<String> id;
  final Value<String> day;
  final Value<String> activity;
  final Value<String?> name;
  final Value<int> minutes;
  final Value<int?> kcal;
  final Value<bool> includesRest;
  final Value<int?> steps;
  final Value<String> app;
  final Value<bool> hidden;
  final Value<int> rowid;
  const HealthActivitiesCompanion({
    this.id = const Value.absent(),
    this.day = const Value.absent(),
    this.activity = const Value.absent(),
    this.name = const Value.absent(),
    this.minutes = const Value.absent(),
    this.kcal = const Value.absent(),
    this.includesRest = const Value.absent(),
    this.steps = const Value.absent(),
    this.app = const Value.absent(),
    this.hidden = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HealthActivitiesCompanion.insert({
    required String id,
    required String day,
    required String activity,
    this.name = const Value.absent(),
    required int minutes,
    this.kcal = const Value.absent(),
    required bool includesRest,
    this.steps = const Value.absent(),
    required String app,
    this.hidden = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       day = Value(day),
       activity = Value(activity),
       minutes = Value(minutes),
       includesRest = Value(includesRest),
       app = Value(app);
  static Insertable<HealthActivityRow> custom({
    Expression<String>? id,
    Expression<String>? day,
    Expression<String>? activity,
    Expression<String>? name,
    Expression<int>? minutes,
    Expression<int>? kcal,
    Expression<bool>? includesRest,
    Expression<int>? steps,
    Expression<String>? app,
    Expression<bool>? hidden,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (day != null) 'day': day,
      if (activity != null) 'activity': activity,
      if (name != null) 'name': name,
      if (minutes != null) 'minutes': minutes,
      if (kcal != null) 'kcal': kcal,
      if (includesRest != null) 'includes_rest': includesRest,
      if (steps != null) 'steps': steps,
      if (app != null) 'app': app,
      if (hidden != null) 'hidden': hidden,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HealthActivitiesCompanion copyWith({
    Value<String>? id,
    Value<String>? day,
    Value<String>? activity,
    Value<String?>? name,
    Value<int>? minutes,
    Value<int?>? kcal,
    Value<bool>? includesRest,
    Value<int?>? steps,
    Value<String>? app,
    Value<bool>? hidden,
    Value<int>? rowid,
  }) {
    return HealthActivitiesCompanion(
      id: id ?? this.id,
      day: day ?? this.day,
      activity: activity ?? this.activity,
      name: name ?? this.name,
      minutes: minutes ?? this.minutes,
      kcal: kcal ?? this.kcal,
      includesRest: includesRest ?? this.includesRest,
      steps: steps ?? this.steps,
      app: app ?? this.app,
      hidden: hidden ?? this.hidden,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (activity.present) {
      map['activity'] = Variable<String>(activity.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    if (kcal.present) {
      map['kcal'] = Variable<int>(kcal.value);
    }
    if (includesRest.present) {
      map['includes_rest'] = Variable<bool>(includesRest.value);
    }
    if (steps.present) {
      map['steps'] = Variable<int>(steps.value);
    }
    if (app.present) {
      map['app'] = Variable<String>(app.value);
    }
    if (hidden.present) {
      map['hidden'] = Variable<bool>(hidden.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthActivitiesCompanion(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('activity: $activity, ')
          ..write('name: $name, ')
          ..write('minutes: $minutes, ')
          ..write('kcal: $kcal, ')
          ..write('includesRest: $includesRest, ')
          ..write('steps: $steps, ')
          ..write('app: $app, ')
          ..write('hidden: $hidden, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DeletedScaleDaysTable extends DeletedScaleDays
    with TableInfo<$DeletedScaleDaysTable, DeletedScaleDayRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeletedScaleDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [day, kind];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deleted_scale_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeletedScaleDayRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day, kind};
  @override
  DeletedScaleDayRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeletedScaleDayRow(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
    );
  }

  @override
  $DeletedScaleDaysTable createAlias(String alias) {
    return $DeletedScaleDaysTable(attachedDatabase, alias);
  }
}

class DeletedScaleDayRow extends DataClass
    implements Insertable<DeletedScaleDayRow> {
  final String day;
  final String kind;
  const DeletedScaleDayRow({required this.day, required this.kind});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['kind'] = Variable<String>(kind);
    return map;
  }

  DeletedScaleDaysCompanion toCompanion(bool nullToAbsent) {
    return DeletedScaleDaysCompanion(day: Value(day), kind: Value(kind));
  }

  factory DeletedScaleDayRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeletedScaleDayRow(
      day: serializer.fromJson<String>(json['day']),
      kind: serializer.fromJson<String>(json['kind']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'kind': serializer.toJson<String>(kind),
    };
  }

  DeletedScaleDayRow copyWith({String? day, String? kind}) =>
      DeletedScaleDayRow(day: day ?? this.day, kind: kind ?? this.kind);
  DeletedScaleDayRow copyWithCompanion(DeletedScaleDaysCompanion data) {
    return DeletedScaleDayRow(
      day: data.day.present ? data.day.value : this.day,
      kind: data.kind.present ? data.kind.value : this.kind,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeletedScaleDayRow(')
          ..write('day: $day, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, kind);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeletedScaleDayRow &&
          other.day == this.day &&
          other.kind == this.kind);
}

class DeletedScaleDaysCompanion extends UpdateCompanion<DeletedScaleDayRow> {
  final Value<String> day;
  final Value<String> kind;
  final Value<int> rowid;
  const DeletedScaleDaysCompanion({
    this.day = const Value.absent(),
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeletedScaleDaysCompanion.insert({
    required String day,
    required String kind,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       kind = Value(kind);
  static Insertable<DeletedScaleDayRow> custom({
    Expression<String>? day,
    Expression<String>? kind,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (kind != null) 'kind': kind,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeletedScaleDaysCompanion copyWith({
    Value<String>? day,
    Value<String>? kind,
    Value<int>? rowid,
  }) {
    return DeletedScaleDaysCompanion(
      day: day ?? this.day,
      kind: kind ?? this.kind,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeletedScaleDaysCompanion(')
          ..write('day: $day, ')
          ..write('kind: $kind, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SharedRecordsTable extends SharedRecords
    with TableInfo<$SharedRecordsTable, SharedRecordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SharedRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemMeta = const VerificationMeta('item');
  @override
  late final GeneratedColumn<String> item = GeneratedColumn<String>(
    'item',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordIdMeta = const VerificationMeta(
    'recordId',
  );
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [kind, item, recordId, content];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shared_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<SharedRecordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('item')) {
      context.handle(
        _itemMeta,
        item.isAcceptableOrUnknown(data['item']!, _itemMeta),
      );
    } else if (isInserting) {
      context.missing(_itemMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kind, item};
  @override
  SharedRecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SharedRecordRow(
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      item: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item'],
      )!,
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
    );
  }

  @override
  $SharedRecordsTable createAlias(String alias) {
    return $SharedRecordsTable(attachedDatabase, alias);
  }
}

class SharedRecordRow extends DataClass implements Insertable<SharedRecordRow> {
  final String kind;
  final String item;
  final String recordId;
  final String content;
  const SharedRecordRow({
    required this.kind,
    required this.item,
    required this.recordId,
    required this.content,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kind'] = Variable<String>(kind);
    map['item'] = Variable<String>(item);
    map['record_id'] = Variable<String>(recordId);
    map['content'] = Variable<String>(content);
    return map;
  }

  SharedRecordsCompanion toCompanion(bool nullToAbsent) {
    return SharedRecordsCompanion(
      kind: Value(kind),
      item: Value(item),
      recordId: Value(recordId),
      content: Value(content),
    );
  }

  factory SharedRecordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SharedRecordRow(
      kind: serializer.fromJson<String>(json['kind']),
      item: serializer.fromJson<String>(json['item']),
      recordId: serializer.fromJson<String>(json['recordId']),
      content: serializer.fromJson<String>(json['content']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<String>(kind),
      'item': serializer.toJson<String>(item),
      'recordId': serializer.toJson<String>(recordId),
      'content': serializer.toJson<String>(content),
    };
  }

  SharedRecordRow copyWith({
    String? kind,
    String? item,
    String? recordId,
    String? content,
  }) => SharedRecordRow(
    kind: kind ?? this.kind,
    item: item ?? this.item,
    recordId: recordId ?? this.recordId,
    content: content ?? this.content,
  );
  SharedRecordRow copyWithCompanion(SharedRecordsCompanion data) {
    return SharedRecordRow(
      kind: data.kind.present ? data.kind.value : this.kind,
      item: data.item.present ? data.item.value : this.item,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      content: data.content.present ? data.content.value : this.content,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SharedRecordRow(')
          ..write('kind: $kind, ')
          ..write('item: $item, ')
          ..write('recordId: $recordId, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kind, item, recordId, content);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SharedRecordRow &&
          other.kind == this.kind &&
          other.item == this.item &&
          other.recordId == this.recordId &&
          other.content == this.content);
}

class SharedRecordsCompanion extends UpdateCompanion<SharedRecordRow> {
  final Value<String> kind;
  final Value<String> item;
  final Value<String> recordId;
  final Value<String> content;
  final Value<int> rowid;
  const SharedRecordsCompanion({
    this.kind = const Value.absent(),
    this.item = const Value.absent(),
    this.recordId = const Value.absent(),
    this.content = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SharedRecordsCompanion.insert({
    required String kind,
    required String item,
    required String recordId,
    required String content,
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       item = Value(item),
       recordId = Value(recordId),
       content = Value(content);
  static Insertable<SharedRecordRow> custom({
    Expression<String>? kind,
    Expression<String>? item,
    Expression<String>? recordId,
    Expression<String>? content,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (item != null) 'item': item,
      if (recordId != null) 'record_id': recordId,
      if (content != null) 'content': content,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SharedRecordsCompanion copyWith({
    Value<String>? kind,
    Value<String>? item,
    Value<String>? recordId,
    Value<String>? content,
    Value<int>? rowid,
  }) {
    return SharedRecordsCompanion(
      kind: kind ?? this.kind,
      item: item ?? this.item,
      recordId: recordId ?? this.recordId,
      content: content ?? this.content,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (item.present) {
      map['item'] = Variable<String>(item.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SharedRecordsCompanion(')
          ..write('kind: $kind, ')
          ..write('item: $item, ')
          ..write('recordId: $recordId, ')
          ..write('content: $content, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExerciseOptionsTable extends ExerciseOptions
    with TableInfo<$ExerciseOptionsTable, ExerciseOptionsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExerciseOptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _restSecondsMeta = const VerificationMeta(
    'restSeconds',
  );
  @override
  late final GeneratedColumn<int> restSeconds = GeneratedColumn<int>(
    'rest_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weightStepKgMeta = const VerificationMeta(
    'weightStepKg',
  );
  @override
  late final GeneratedColumn<double> weightStepKg = GeneratedColumn<double>(
    'weight_step_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [name, restSeconds, weightStepKg, note];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercise_options';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExerciseOptionsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('rest_seconds')) {
      context.handle(
        _restSecondsMeta,
        restSeconds.isAcceptableOrUnknown(
          data['rest_seconds']!,
          _restSecondsMeta,
        ),
      );
    }
    if (data.containsKey('weight_step_kg')) {
      context.handle(
        _weightStepKgMeta,
        weightStepKg.isAcceptableOrUnknown(
          data['weight_step_kg']!,
          _weightStepKgMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  ExerciseOptionsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExerciseOptionsRow(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      restSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_seconds'],
      ),
      weightStepKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_step_kg'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $ExerciseOptionsTable createAlias(String alias) {
    return $ExerciseOptionsTable(attachedDatabase, alias);
  }
}

class ExerciseOptionsRow extends DataClass
    implements Insertable<ExerciseOptionsRow> {
  final String name;
  final int? restSeconds;
  final double? weightStepKg;
  final String? note;
  const ExerciseOptionsRow({
    required this.name,
    this.restSeconds,
    this.weightStepKg,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || restSeconds != null) {
      map['rest_seconds'] = Variable<int>(restSeconds);
    }
    if (!nullToAbsent || weightStepKg != null) {
      map['weight_step_kg'] = Variable<double>(weightStepKg);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  ExerciseOptionsCompanion toCompanion(bool nullToAbsent) {
    return ExerciseOptionsCompanion(
      name: Value(name),
      restSeconds: restSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(restSeconds),
      weightStepKg: weightStepKg == null && nullToAbsent
          ? const Value.absent()
          : Value(weightStepKg),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory ExerciseOptionsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseOptionsRow(
      name: serializer.fromJson<String>(json['name']),
      restSeconds: serializer.fromJson<int?>(json['restSeconds']),
      weightStepKg: serializer.fromJson<double?>(json['weightStepKg']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'restSeconds': serializer.toJson<int?>(restSeconds),
      'weightStepKg': serializer.toJson<double?>(weightStepKg),
      'note': serializer.toJson<String?>(note),
    };
  }

  ExerciseOptionsRow copyWith({
    String? name,
    Value<int?> restSeconds = const Value.absent(),
    Value<double?> weightStepKg = const Value.absent(),
    Value<String?> note = const Value.absent(),
  }) => ExerciseOptionsRow(
    name: name ?? this.name,
    restSeconds: restSeconds.present ? restSeconds.value : this.restSeconds,
    weightStepKg: weightStepKg.present ? weightStepKg.value : this.weightStepKg,
    note: note.present ? note.value : this.note,
  );
  ExerciseOptionsRow copyWithCompanion(ExerciseOptionsCompanion data) {
    return ExerciseOptionsRow(
      name: data.name.present ? data.name.value : this.name,
      restSeconds: data.restSeconds.present
          ? data.restSeconds.value
          : this.restSeconds,
      weightStepKg: data.weightStepKg.present
          ? data.weightStepKg.value
          : this.weightStepKg,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseOptionsRow(')
          ..write('name: $name, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('weightStepKg: $weightStepKg, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, restSeconds, weightStepKg, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseOptionsRow &&
          other.name == this.name &&
          other.restSeconds == this.restSeconds &&
          other.weightStepKg == this.weightStepKg &&
          other.note == this.note);
}

class ExerciseOptionsCompanion extends UpdateCompanion<ExerciseOptionsRow> {
  final Value<String> name;
  final Value<int?> restSeconds;
  final Value<double?> weightStepKg;
  final Value<String?> note;
  final Value<int> rowid;
  const ExerciseOptionsCompanion({
    this.name = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.weightStepKg = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExerciseOptionsCompanion.insert({
    required String name,
    this.restSeconds = const Value.absent(),
    this.weightStepKg = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name);
  static Insertable<ExerciseOptionsRow> custom({
    Expression<String>? name,
    Expression<int>? restSeconds,
    Expression<double>? weightStepKg,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (restSeconds != null) 'rest_seconds': restSeconds,
      if (weightStepKg != null) 'weight_step_kg': weightStepKg,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExerciseOptionsCompanion copyWith({
    Value<String>? name,
    Value<int?>? restSeconds,
    Value<double?>? weightStepKg,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return ExerciseOptionsCompanion(
      name: name ?? this.name,
      restSeconds: restSeconds ?? this.restSeconds,
      weightStepKg: weightStepKg ?? this.weightStepKg,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (restSeconds.present) {
      map['rest_seconds'] = Variable<int>(restSeconds.value);
    }
    if (weightStepKg.present) {
      map['weight_step_kg'] = Variable<double>(weightStepKg.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseOptionsCompanion(')
          ..write('name: $name, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('weightStepKg: $weightStepKg, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlannedWorkoutsTable extends PlannedWorkouts
    with TableInfo<$PlannedWorkoutsTable, PlannedWorkoutRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlannedWorkoutsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _rotationMeta = const VerificationMeta(
    'rotation',
  );
  @override
  late final GeneratedColumn<bool> rotation = GeneratedColumn<bool>(
    'rotation',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("rotation" IN (0, 1))',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [rotation, position, templateId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'planned_workouts';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlannedWorkoutRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('rotation')) {
      context.handle(
        _rotationMeta,
        rotation.isAcceptableOrUnknown(data['rotation']!, _rotationMeta),
      );
    } else if (isInserting) {
      context.missing(_rotationMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_templateIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {rotation, position};
  @override
  PlannedWorkoutRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlannedWorkoutRow(
      rotation: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}rotation'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      )!,
    );
  }

  @override
  $PlannedWorkoutsTable createAlias(String alias) {
    return $PlannedWorkoutsTable(attachedDatabase, alias);
  }
}

class PlannedWorkoutRow extends DataClass
    implements Insertable<PlannedWorkoutRow> {
  final bool rotation;
  final int position;
  final String templateId;
  const PlannedWorkoutRow({
    required this.rotation,
    required this.position,
    required this.templateId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['rotation'] = Variable<bool>(rotation);
    map['position'] = Variable<int>(position);
    map['template_id'] = Variable<String>(templateId);
    return map;
  }

  PlannedWorkoutsCompanion toCompanion(bool nullToAbsent) {
    return PlannedWorkoutsCompanion(
      rotation: Value(rotation),
      position: Value(position),
      templateId: Value(templateId),
    );
  }

  factory PlannedWorkoutRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlannedWorkoutRow(
      rotation: serializer.fromJson<bool>(json['rotation']),
      position: serializer.fromJson<int>(json['position']),
      templateId: serializer.fromJson<String>(json['templateId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'rotation': serializer.toJson<bool>(rotation),
      'position': serializer.toJson<int>(position),
      'templateId': serializer.toJson<String>(templateId),
    };
  }

  PlannedWorkoutRow copyWith({
    bool? rotation,
    int? position,
    String? templateId,
  }) => PlannedWorkoutRow(
    rotation: rotation ?? this.rotation,
    position: position ?? this.position,
    templateId: templateId ?? this.templateId,
  );
  PlannedWorkoutRow copyWithCompanion(PlannedWorkoutsCompanion data) {
    return PlannedWorkoutRow(
      rotation: data.rotation.present ? data.rotation.value : this.rotation,
      position: data.position.present ? data.position.value : this.position,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlannedWorkoutRow(')
          ..write('rotation: $rotation, ')
          ..write('position: $position, ')
          ..write('templateId: $templateId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(rotation, position, templateId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlannedWorkoutRow &&
          other.rotation == this.rotation &&
          other.position == this.position &&
          other.templateId == this.templateId);
}

class PlannedWorkoutsCompanion extends UpdateCompanion<PlannedWorkoutRow> {
  final Value<bool> rotation;
  final Value<int> position;
  final Value<String> templateId;
  final Value<int> rowid;
  const PlannedWorkoutsCompanion({
    this.rotation = const Value.absent(),
    this.position = const Value.absent(),
    this.templateId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlannedWorkoutsCompanion.insert({
    required bool rotation,
    required int position,
    required String templateId,
    this.rowid = const Value.absent(),
  }) : rotation = Value(rotation),
       position = Value(position),
       templateId = Value(templateId);
  static Insertable<PlannedWorkoutRow> custom({
    Expression<bool>? rotation,
    Expression<int>? position,
    Expression<String>? templateId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (rotation != null) 'rotation': rotation,
      if (position != null) 'position': position,
      if (templateId != null) 'template_id': templateId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlannedWorkoutsCompanion copyWith({
    Value<bool>? rotation,
    Value<int>? position,
    Value<String>? templateId,
    Value<int>? rowid,
  }) {
    return PlannedWorkoutsCompanion(
      rotation: rotation ?? this.rotation,
      position: position ?? this.position,
      templateId: templateId ?? this.templateId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (rotation.present) {
      map['rotation'] = Variable<bool>(rotation.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlannedWorkoutsCompanion(')
          ..write('rotation: $rotation, ')
          ..write('position: $position, ')
          ..write('templateId: $templateId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PreviousDataTable extends PreviousData
    with TableInfo<$PreviousDataTable, PreviousDataRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PreviousDataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
    'saved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, savedAt, content];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'previous_data';
  @override
  VerificationContext validateIntegrity(
    Insertable<PreviousDataRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PreviousDataRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PreviousDataRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}saved_at'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
    );
  }

  @override
  $PreviousDataTable createAlias(String alias) {
    return $PreviousDataTable(attachedDatabase, alias);
  }
}

class PreviousDataRow extends DataClass implements Insertable<PreviousDataRow> {
  final int id;
  final DateTime savedAt;
  final String content;
  const PreviousDataRow({
    required this.id,
    required this.savedAt,
    required this.content,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['saved_at'] = Variable<DateTime>(savedAt);
    map['content'] = Variable<String>(content);
    return map;
  }

  PreviousDataCompanion toCompanion(bool nullToAbsent) {
    return PreviousDataCompanion(
      id: Value(id),
      savedAt: Value(savedAt),
      content: Value(content),
    );
  }

  factory PreviousDataRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PreviousDataRow(
      id: serializer.fromJson<int>(json['id']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
      content: serializer.fromJson<String>(json['content']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'savedAt': serializer.toJson<DateTime>(savedAt),
      'content': serializer.toJson<String>(content),
    };
  }

  PreviousDataRow copyWith({int? id, DateTime? savedAt, String? content}) =>
      PreviousDataRow(
        id: id ?? this.id,
        savedAt: savedAt ?? this.savedAt,
        content: content ?? this.content,
      );
  PreviousDataRow copyWithCompanion(PreviousDataCompanion data) {
    return PreviousDataRow(
      id: data.id.present ? data.id.value : this.id,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
      content: data.content.present ? data.content.value : this.content,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PreviousDataRow(')
          ..write('id: $id, ')
          ..write('savedAt: $savedAt, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, savedAt, content);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PreviousDataRow &&
          other.id == this.id &&
          other.savedAt == this.savedAt &&
          other.content == this.content);
}

class PreviousDataCompanion extends UpdateCompanion<PreviousDataRow> {
  final Value<int> id;
  final Value<DateTime> savedAt;
  final Value<String> content;
  const PreviousDataCompanion({
    this.id = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.content = const Value.absent(),
  });
  PreviousDataCompanion.insert({
    this.id = const Value.absent(),
    required DateTime savedAt,
    required String content,
  }) : savedAt = Value(savedAt),
       content = Value(content);
  static Insertable<PreviousDataRow> custom({
    Expression<int>? id,
    Expression<DateTime>? savedAt,
    Expression<String>? content,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (savedAt != null) 'saved_at': savedAt,
      if (content != null) 'content': content,
    });
  }

  PreviousDataCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? savedAt,
    Value<String>? content,
  }) {
    return PreviousDataCompanion(
      id: id ?? this.id,
      savedAt: savedAt ?? this.savedAt,
      content: content ?? this.content,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<DateTime>(savedAt.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PreviousDataCompanion(')
          ..write('id: $id, ')
          ..write('savedAt: $savedAt, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }
}

class $BackupStateTable extends BackupState
    with TableInfo<$BackupStateTable, BackupStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BackupStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
    'saved_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _folderMeta = const VerificationMeta('folder');
  @override
  late final GeneratedColumn<String> folder = GeneratedColumn<String>(
    'folder',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _folderNameMeta = const VerificationMeta(
    'folderName',
  );
  @override
  late final GeneratedColumn<String> folderName = GeneratedColumn<String>(
    'folder_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagMeta = const VerificationMeta('tag');
  @override
  late final GeneratedColumn<String> tag = GeneratedColumn<String>(
    'tag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _folderSavedAtMeta = const VerificationMeta(
    'folderSavedAt',
  );
  @override
  late final GeneratedColumn<DateTime> folderSavedAt =
      GeneratedColumn<DateTime>(
        'folder_saved_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _folderContentMeta = const VerificationMeta(
    'folderContent',
  );
  @override
  late final GeneratedColumn<String> folderContent = GeneratedColumn<String>(
    'folder_content',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _failedMeta = const VerificationMeta('failed');
  @override
  late final GeneratedColumn<bool> failed = GeneratedColumn<bool>(
    'failed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("failed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _remindsMeta = const VerificationMeta(
    'reminds',
  );
  @override
  late final GeneratedColumn<bool> reminds = GeneratedColumn<bool>(
    'reminds',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminds" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _remindedAtMeta = const VerificationMeta(
    'remindedAt',
  );
  @override
  late final GeneratedColumn<DateTime> remindedAt = GeneratedColumn<DateTime>(
    'reminded_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    savedAt,
    content,
    folder,
    folderName,
    tag,
    folderSavedAt,
    folderContent,
    failed,
    reminds,
    remindedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'backup_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<BackupStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    }
    if (data.containsKey('folder')) {
      context.handle(
        _folderMeta,
        folder.isAcceptableOrUnknown(data['folder']!, _folderMeta),
      );
    }
    if (data.containsKey('folder_name')) {
      context.handle(
        _folderNameMeta,
        folderName.isAcceptableOrUnknown(data['folder_name']!, _folderNameMeta),
      );
    }
    if (data.containsKey('tag')) {
      context.handle(
        _tagMeta,
        tag.isAcceptableOrUnknown(data['tag']!, _tagMeta),
      );
    }
    if (data.containsKey('folder_saved_at')) {
      context.handle(
        _folderSavedAtMeta,
        folderSavedAt.isAcceptableOrUnknown(
          data['folder_saved_at']!,
          _folderSavedAtMeta,
        ),
      );
    }
    if (data.containsKey('folder_content')) {
      context.handle(
        _folderContentMeta,
        folderContent.isAcceptableOrUnknown(
          data['folder_content']!,
          _folderContentMeta,
        ),
      );
    }
    if (data.containsKey('failed')) {
      context.handle(
        _failedMeta,
        failed.isAcceptableOrUnknown(data['failed']!, _failedMeta),
      );
    }
    if (data.containsKey('reminds')) {
      context.handle(
        _remindsMeta,
        reminds.isAcceptableOrUnknown(data['reminds']!, _remindsMeta),
      );
    }
    if (data.containsKey('reminded_at')) {
      context.handle(
        _remindedAtMeta,
        remindedAt.isAcceptableOrUnknown(data['reminded_at']!, _remindedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BackupStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BackupStateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}saved_at'],
      ),
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      ),
      folder: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder'],
      ),
      folderName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_name'],
      ),
      tag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag'],
      ),
      folderSavedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}folder_saved_at'],
      ),
      folderContent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_content'],
      ),
      failed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}failed'],
      )!,
      reminds: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminds'],
      )!,
      remindedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reminded_at'],
      ),
    );
  }

  @override
  $BackupStateTable createAlias(String alias) {
    return $BackupStateTable(attachedDatabase, alias);
  }
}

class BackupStateRow extends DataClass implements Insertable<BackupStateRow> {
  final int id;
  final DateTime? savedAt;
  final String? content;
  final String? folder;
  final String? folderName;
  final String? tag;
  final DateTime? folderSavedAt;
  final String? folderContent;
  final bool failed;
  final bool reminds;
  final DateTime? remindedAt;
  const BackupStateRow({
    required this.id,
    this.savedAt,
    this.content,
    this.folder,
    this.folderName,
    this.tag,
    this.folderSavedAt,
    this.folderContent,
    required this.failed,
    required this.reminds,
    this.remindedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || savedAt != null) {
      map['saved_at'] = Variable<DateTime>(savedAt);
    }
    if (!nullToAbsent || content != null) {
      map['content'] = Variable<String>(content);
    }
    if (!nullToAbsent || folder != null) {
      map['folder'] = Variable<String>(folder);
    }
    if (!nullToAbsent || folderName != null) {
      map['folder_name'] = Variable<String>(folderName);
    }
    if (!nullToAbsent || tag != null) {
      map['tag'] = Variable<String>(tag);
    }
    if (!nullToAbsent || folderSavedAt != null) {
      map['folder_saved_at'] = Variable<DateTime>(folderSavedAt);
    }
    if (!nullToAbsent || folderContent != null) {
      map['folder_content'] = Variable<String>(folderContent);
    }
    map['failed'] = Variable<bool>(failed);
    map['reminds'] = Variable<bool>(reminds);
    if (!nullToAbsent || remindedAt != null) {
      map['reminded_at'] = Variable<DateTime>(remindedAt);
    }
    return map;
  }

  BackupStateCompanion toCompanion(bool nullToAbsent) {
    return BackupStateCompanion(
      id: Value(id),
      savedAt: savedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(savedAt),
      content: content == null && nullToAbsent
          ? const Value.absent()
          : Value(content),
      folder: folder == null && nullToAbsent
          ? const Value.absent()
          : Value(folder),
      folderName: folderName == null && nullToAbsent
          ? const Value.absent()
          : Value(folderName),
      tag: tag == null && nullToAbsent ? const Value.absent() : Value(tag),
      folderSavedAt: folderSavedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(folderSavedAt),
      folderContent: folderContent == null && nullToAbsent
          ? const Value.absent()
          : Value(folderContent),
      failed: Value(failed),
      reminds: Value(reminds),
      remindedAt: remindedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(remindedAt),
    );
  }

  factory BackupStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BackupStateRow(
      id: serializer.fromJson<int>(json['id']),
      savedAt: serializer.fromJson<DateTime?>(json['savedAt']),
      content: serializer.fromJson<String?>(json['content']),
      folder: serializer.fromJson<String?>(json['folder']),
      folderName: serializer.fromJson<String?>(json['folderName']),
      tag: serializer.fromJson<String?>(json['tag']),
      folderSavedAt: serializer.fromJson<DateTime?>(json['folderSavedAt']),
      folderContent: serializer.fromJson<String?>(json['folderContent']),
      failed: serializer.fromJson<bool>(json['failed']),
      reminds: serializer.fromJson<bool>(json['reminds']),
      remindedAt: serializer.fromJson<DateTime?>(json['remindedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'savedAt': serializer.toJson<DateTime?>(savedAt),
      'content': serializer.toJson<String?>(content),
      'folder': serializer.toJson<String?>(folder),
      'folderName': serializer.toJson<String?>(folderName),
      'tag': serializer.toJson<String?>(tag),
      'folderSavedAt': serializer.toJson<DateTime?>(folderSavedAt),
      'folderContent': serializer.toJson<String?>(folderContent),
      'failed': serializer.toJson<bool>(failed),
      'reminds': serializer.toJson<bool>(reminds),
      'remindedAt': serializer.toJson<DateTime?>(remindedAt),
    };
  }

  BackupStateRow copyWith({
    int? id,
    Value<DateTime?> savedAt = const Value.absent(),
    Value<String?> content = const Value.absent(),
    Value<String?> folder = const Value.absent(),
    Value<String?> folderName = const Value.absent(),
    Value<String?> tag = const Value.absent(),
    Value<DateTime?> folderSavedAt = const Value.absent(),
    Value<String?> folderContent = const Value.absent(),
    bool? failed,
    bool? reminds,
    Value<DateTime?> remindedAt = const Value.absent(),
  }) => BackupStateRow(
    id: id ?? this.id,
    savedAt: savedAt.present ? savedAt.value : this.savedAt,
    content: content.present ? content.value : this.content,
    folder: folder.present ? folder.value : this.folder,
    folderName: folderName.present ? folderName.value : this.folderName,
    tag: tag.present ? tag.value : this.tag,
    folderSavedAt: folderSavedAt.present
        ? folderSavedAt.value
        : this.folderSavedAt,
    folderContent: folderContent.present
        ? folderContent.value
        : this.folderContent,
    failed: failed ?? this.failed,
    reminds: reminds ?? this.reminds,
    remindedAt: remindedAt.present ? remindedAt.value : this.remindedAt,
  );
  BackupStateRow copyWithCompanion(BackupStateCompanion data) {
    return BackupStateRow(
      id: data.id.present ? data.id.value : this.id,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
      content: data.content.present ? data.content.value : this.content,
      folder: data.folder.present ? data.folder.value : this.folder,
      folderName: data.folderName.present
          ? data.folderName.value
          : this.folderName,
      tag: data.tag.present ? data.tag.value : this.tag,
      folderSavedAt: data.folderSavedAt.present
          ? data.folderSavedAt.value
          : this.folderSavedAt,
      folderContent: data.folderContent.present
          ? data.folderContent.value
          : this.folderContent,
      failed: data.failed.present ? data.failed.value : this.failed,
      reminds: data.reminds.present ? data.reminds.value : this.reminds,
      remindedAt: data.remindedAt.present
          ? data.remindedAt.value
          : this.remindedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BackupStateRow(')
          ..write('id: $id, ')
          ..write('savedAt: $savedAt, ')
          ..write('content: $content, ')
          ..write('folder: $folder, ')
          ..write('folderName: $folderName, ')
          ..write('tag: $tag, ')
          ..write('folderSavedAt: $folderSavedAt, ')
          ..write('folderContent: $folderContent, ')
          ..write('failed: $failed, ')
          ..write('reminds: $reminds, ')
          ..write('remindedAt: $remindedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    savedAt,
    content,
    folder,
    folderName,
    tag,
    folderSavedAt,
    folderContent,
    failed,
    reminds,
    remindedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BackupStateRow &&
          other.id == this.id &&
          other.savedAt == this.savedAt &&
          other.content == this.content &&
          other.folder == this.folder &&
          other.folderName == this.folderName &&
          other.tag == this.tag &&
          other.folderSavedAt == this.folderSavedAt &&
          other.folderContent == this.folderContent &&
          other.failed == this.failed &&
          other.reminds == this.reminds &&
          other.remindedAt == this.remindedAt);
}

class BackupStateCompanion extends UpdateCompanion<BackupStateRow> {
  final Value<int> id;
  final Value<DateTime?> savedAt;
  final Value<String?> content;
  final Value<String?> folder;
  final Value<String?> folderName;
  final Value<String?> tag;
  final Value<DateTime?> folderSavedAt;
  final Value<String?> folderContent;
  final Value<bool> failed;
  final Value<bool> reminds;
  final Value<DateTime?> remindedAt;
  const BackupStateCompanion({
    this.id = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.content = const Value.absent(),
    this.folder = const Value.absent(),
    this.folderName = const Value.absent(),
    this.tag = const Value.absent(),
    this.folderSavedAt = const Value.absent(),
    this.folderContent = const Value.absent(),
    this.failed = const Value.absent(),
    this.reminds = const Value.absent(),
    this.remindedAt = const Value.absent(),
  });
  BackupStateCompanion.insert({
    this.id = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.content = const Value.absent(),
    this.folder = const Value.absent(),
    this.folderName = const Value.absent(),
    this.tag = const Value.absent(),
    this.folderSavedAt = const Value.absent(),
    this.folderContent = const Value.absent(),
    this.failed = const Value.absent(),
    this.reminds = const Value.absent(),
    this.remindedAt = const Value.absent(),
  });
  static Insertable<BackupStateRow> custom({
    Expression<int>? id,
    Expression<DateTime>? savedAt,
    Expression<String>? content,
    Expression<String>? folder,
    Expression<String>? folderName,
    Expression<String>? tag,
    Expression<DateTime>? folderSavedAt,
    Expression<String>? folderContent,
    Expression<bool>? failed,
    Expression<bool>? reminds,
    Expression<DateTime>? remindedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (savedAt != null) 'saved_at': savedAt,
      if (content != null) 'content': content,
      if (folder != null) 'folder': folder,
      if (folderName != null) 'folder_name': folderName,
      if (tag != null) 'tag': tag,
      if (folderSavedAt != null) 'folder_saved_at': folderSavedAt,
      if (folderContent != null) 'folder_content': folderContent,
      if (failed != null) 'failed': failed,
      if (reminds != null) 'reminds': reminds,
      if (remindedAt != null) 'reminded_at': remindedAt,
    });
  }

  BackupStateCompanion copyWith({
    Value<int>? id,
    Value<DateTime?>? savedAt,
    Value<String?>? content,
    Value<String?>? folder,
    Value<String?>? folderName,
    Value<String?>? tag,
    Value<DateTime?>? folderSavedAt,
    Value<String?>? folderContent,
    Value<bool>? failed,
    Value<bool>? reminds,
    Value<DateTime?>? remindedAt,
  }) {
    return BackupStateCompanion(
      id: id ?? this.id,
      savedAt: savedAt ?? this.savedAt,
      content: content ?? this.content,
      folder: folder ?? this.folder,
      folderName: folderName ?? this.folderName,
      tag: tag ?? this.tag,
      folderSavedAt: folderSavedAt ?? this.folderSavedAt,
      folderContent: folderContent ?? this.folderContent,
      failed: failed ?? this.failed,
      reminds: reminds ?? this.reminds,
      remindedAt: remindedAt ?? this.remindedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<DateTime>(savedAt.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (folder.present) {
      map['folder'] = Variable<String>(folder.value);
    }
    if (folderName.present) {
      map['folder_name'] = Variable<String>(folderName.value);
    }
    if (tag.present) {
      map['tag'] = Variable<String>(tag.value);
    }
    if (folderSavedAt.present) {
      map['folder_saved_at'] = Variable<DateTime>(folderSavedAt.value);
    }
    if (folderContent.present) {
      map['folder_content'] = Variable<String>(folderContent.value);
    }
    if (failed.present) {
      map['failed'] = Variable<bool>(failed.value);
    }
    if (reminds.present) {
      map['reminds'] = Variable<bool>(reminds.value);
    }
    if (remindedAt.present) {
      map['reminded_at'] = Variable<DateTime>(remindedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BackupStateCompanion(')
          ..write('id: $id, ')
          ..write('savedAt: $savedAt, ')
          ..write('content: $content, ')
          ..write('folder: $folder, ')
          ..write('folderName: $folderName, ')
          ..write('tag: $tag, ')
          ..write('folderSavedAt: $folderSavedAt, ')
          ..write('folderContent: $folderContent, ')
          ..write('failed: $failed, ')
          ..write('reminds: $reminds, ')
          ..write('remindedAt: $remindedAt')
          ..write(')'))
        .toString();
  }
}

class $FavoriteExercisesTable extends FavoriteExercises
    with TableInfo<$FavoriteExercisesTable, FavoriteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoriteExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [exerciseId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorite_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<FavoriteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {exerciseId};
  @override
  FavoriteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FavoriteRow(
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
    );
  }

  @override
  $FavoriteExercisesTable createAlias(String alias) {
    return $FavoriteExercisesTable(attachedDatabase, alias);
  }
}

class FavoriteRow extends DataClass implements Insertable<FavoriteRow> {
  final String exerciseId;
  const FavoriteRow({required this.exerciseId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['exercise_id'] = Variable<String>(exerciseId);
    return map;
  }

  FavoriteExercisesCompanion toCompanion(bool nullToAbsent) {
    return FavoriteExercisesCompanion(exerciseId: Value(exerciseId));
  }

  factory FavoriteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FavoriteRow(
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'exerciseId': serializer.toJson<String>(exerciseId),
    };
  }

  FavoriteRow copyWith({String? exerciseId}) =>
      FavoriteRow(exerciseId: exerciseId ?? this.exerciseId);
  FavoriteRow copyWithCompanion(FavoriteExercisesCompanion data) {
    return FavoriteRow(
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteRow(')
          ..write('exerciseId: $exerciseId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => exerciseId.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FavoriteRow && other.exerciseId == this.exerciseId);
}

class FavoriteExercisesCompanion extends UpdateCompanion<FavoriteRow> {
  final Value<String> exerciseId;
  final Value<int> rowid;
  const FavoriteExercisesCompanion({
    this.exerciseId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FavoriteExercisesCompanion.insert({
    required String exerciseId,
    this.rowid = const Value.absent(),
  }) : exerciseId = Value(exerciseId);
  static Insertable<FavoriteRow> custom({
    Expression<String>? exerciseId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FavoriteExercisesCompanion copyWith({
    Value<String>? exerciseId,
    Value<int>? rowid,
  }) {
    return FavoriteExercisesCompanion(
      exerciseId: exerciseId ?? this.exerciseId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteExercisesCompanion(')
          ..write('exerciseId: $exerciseId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $WeightsTable weights = $WeightsTable(this);
  late final $TemplatesTable templates = $TemplatesTable(this);
  late final $TemplateExercisesTable templateExercises =
      $TemplateExercisesTable(this);
  late final $WorkoutsTable workouts = $WorkoutsTable(this);
  late final $WorkoutExercisesTable workoutExercises = $WorkoutExercisesTable(
    this,
  );
  late final $WorkoutSetsTable workoutSets = $WorkoutSetsTable(this);
  late final $CustomExercisesTable customExercises = $CustomExercisesTable(
    this,
  );
  late final $CaloriesTable calories = $CaloriesTable(this);
  late final $FoodEntriesTable foodEntries = $FoodEntriesTable(this);
  late final $FoodProductsTable foodProducts = $FoodProductsTable(this);
  late final $HiddenDishesTable hiddenDishes = $HiddenDishesTable(this);
  late final $OwnDishesTable ownDishes = $OwnDishesTable(this);
  late final $OwnDishFoodsTable ownDishFoods = $OwnDishFoodsTable(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $MeasurementsTable measurements = $MeasurementsTable(this);
  late final $MealTimesTable mealTimes = $MealTimesTable(this);
  late final $ActivitiesTable activities = $ActivitiesTable(this);
  late final $TrainingWeekTable trainingWeek = $TrainingWeekTable(this);
  late final $TrainingGoalsTable trainingGoals = $TrainingGoalsTable(this);
  late final $WeeksOffTable weeksOff = $WeeksOffTable(this);
  late final $StepsTable steps = $StepsTable(this);
  late final $HealthActivitiesTable healthActivities = $HealthActivitiesTable(
    this,
  );
  late final $DeletedScaleDaysTable deletedScaleDays = $DeletedScaleDaysTable(
    this,
  );
  late final $SharedRecordsTable sharedRecords = $SharedRecordsTable(this);
  late final $ExerciseOptionsTable exerciseOptions = $ExerciseOptionsTable(
    this,
  );
  late final $PlannedWorkoutsTable plannedWorkouts = $PlannedWorkoutsTable(
    this,
  );
  late final $PreviousDataTable previousData = $PreviousDataTable(this);
  late final $BackupStateTable backupState = $BackupStateTable(this);
  late final $FavoriteExercisesTable favoriteExercises =
      $FavoriteExercisesTable(this);
  late final Index workoutsByDay = Index(
    'workouts_by_day',
    'CREATE INDEX workouts_by_day ON workouts (day)',
  );
  late final Index workoutsByTemplate = Index(
    'workouts_by_template',
    'CREATE INDEX workouts_by_template ON workouts (template_id, day)',
  );
  late final Index activitiesByDay = Index(
    'activities_by_day',
    'CREATE INDEX activities_by_day ON activities (day)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    settings,
    weights,
    templates,
    templateExercises,
    workouts,
    workoutExercises,
    workoutSets,
    customExercises,
    calories,
    foodEntries,
    foodProducts,
    hiddenDishes,
    ownDishes,
    ownDishFoods,
    profiles,
    measurements,
    mealTimes,
    activities,
    trainingWeek,
    trainingGoals,
    weeksOff,
    steps,
    healthActivities,
    deletedScaleDays,
    sharedRecords,
    exerciseOptions,
    plannedWorkouts,
    previousData,
    backupState,
    favoriteExercises,
    workoutsByDay,
    workoutsByTemplate,
    activitiesByDay,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'templates',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('template_exercises', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workouts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('workout_exercises', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_exercises',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('workout_sets', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'own_dishes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('own_dish_foods', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workouts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('activities', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$SettingsTableCreateCompanionBuilder =
    SettingsCompanion Function({
      Value<int> id,
      Value<bool> darkMode,
      Value<bool> setupDone,
      Value<bool?> solidCards,
      Value<bool> useLbs,
      Value<double?> weightGoalKg,
      Value<int?> calorieGoal,
      Value<int?> reminderMinutes,
      Value<bool> aiFeatures,
      Value<bool> mealReminders,
      Value<int?> burnReminderMinutes,
      Value<bool> healthApps,
      Value<bool> healthWeight,
      Value<String?> shareWorkoutsFrom,
      Value<String?> shareWeightsFrom,
      Value<int?> stepGoal,
      Value<int?> burnGoal,
      Value<bool> burnGoalWeekly,
      Value<String?> homeOrder,
      Value<bool> planRotates,
      Value<int?> trainingReminderMinutes,
      Value<int?> measureReminderMinutes,
      Value<String?> updateCheckDay,
      Value<String?> equipment,
      Value<String?> platesKg,
      Value<String?> platesLb,
      Value<int?> muscleSetsMin,
      Value<int?> muscleSetsMax,
      Value<int?> proteinGoal,
      Value<String?> leftOut,
      Value<bool> productLookups,
      Value<bool> measuredNeeds,
    });
typedef $$SettingsTableUpdateCompanionBuilder =
    SettingsCompanion Function({
      Value<int> id,
      Value<bool> darkMode,
      Value<bool> setupDone,
      Value<bool?> solidCards,
      Value<bool> useLbs,
      Value<double?> weightGoalKg,
      Value<int?> calorieGoal,
      Value<int?> reminderMinutes,
      Value<bool> aiFeatures,
      Value<bool> mealReminders,
      Value<int?> burnReminderMinutes,
      Value<bool> healthApps,
      Value<bool> healthWeight,
      Value<String?> shareWorkoutsFrom,
      Value<String?> shareWeightsFrom,
      Value<int?> stepGoal,
      Value<int?> burnGoal,
      Value<bool> burnGoalWeekly,
      Value<String?> homeOrder,
      Value<bool> planRotates,
      Value<int?> trainingReminderMinutes,
      Value<int?> measureReminderMinutes,
      Value<String?> updateCheckDay,
      Value<String?> equipment,
      Value<String?> platesKg,
      Value<String?> platesLb,
      Value<int?> muscleSetsMin,
      Value<int?> muscleSetsMax,
      Value<int?> proteinGoal,
      Value<String?> leftOut,
      Value<bool> productLookups,
      Value<bool> measuredNeeds,
    });

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get darkMode => $composableBuilder(
    column: $table.darkMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get setupDone => $composableBuilder(
    column: $table.setupDone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get solidCards => $composableBuilder(
    column: $table.solidCards,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get useLbs => $composableBuilder(
    column: $table.useLbs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightGoalKg => $composableBuilder(
    column: $table.weightGoalKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get calorieGoal => $composableBuilder(
    column: $table.calorieGoal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderMinutes => $composableBuilder(
    column: $table.reminderMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get aiFeatures => $composableBuilder(
    column: $table.aiFeatures,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get mealReminders => $composableBuilder(
    column: $table.mealReminders,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get burnReminderMinutes => $composableBuilder(
    column: $table.burnReminderMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get healthApps => $composableBuilder(
    column: $table.healthApps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get healthWeight => $composableBuilder(
    column: $table.healthWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shareWorkoutsFrom => $composableBuilder(
    column: $table.shareWorkoutsFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shareWeightsFrom => $composableBuilder(
    column: $table.shareWeightsFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stepGoal => $composableBuilder(
    column: $table.stepGoal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get burnGoal => $composableBuilder(
    column: $table.burnGoal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get burnGoalWeekly => $composableBuilder(
    column: $table.burnGoalWeekly,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get homeOrder => $composableBuilder(
    column: $table.homeOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get planRotates => $composableBuilder(
    column: $table.planRotates,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trainingReminderMinutes => $composableBuilder(
    column: $table.trainingReminderMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get measureReminderMinutes => $composableBuilder(
    column: $table.measureReminderMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updateCheckDay => $composableBuilder(
    column: $table.updateCheckDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get platesKg => $composableBuilder(
    column: $table.platesKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get platesLb => $composableBuilder(
    column: $table.platesLb,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get muscleSetsMin => $composableBuilder(
    column: $table.muscleSetsMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get muscleSetsMax => $composableBuilder(
    column: $table.muscleSetsMax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get proteinGoal => $composableBuilder(
    column: $table.proteinGoal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get leftOut => $composableBuilder(
    column: $table.leftOut,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get productLookups => $composableBuilder(
    column: $table.productLookups,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get measuredNeeds => $composableBuilder(
    column: $table.measuredNeeds,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get darkMode => $composableBuilder(
    column: $table.darkMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get setupDone => $composableBuilder(
    column: $table.setupDone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get solidCards => $composableBuilder(
    column: $table.solidCards,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get useLbs => $composableBuilder(
    column: $table.useLbs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightGoalKg => $composableBuilder(
    column: $table.weightGoalKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get calorieGoal => $composableBuilder(
    column: $table.calorieGoal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderMinutes => $composableBuilder(
    column: $table.reminderMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get aiFeatures => $composableBuilder(
    column: $table.aiFeatures,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get mealReminders => $composableBuilder(
    column: $table.mealReminders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get burnReminderMinutes => $composableBuilder(
    column: $table.burnReminderMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get healthApps => $composableBuilder(
    column: $table.healthApps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get healthWeight => $composableBuilder(
    column: $table.healthWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shareWorkoutsFrom => $composableBuilder(
    column: $table.shareWorkoutsFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shareWeightsFrom => $composableBuilder(
    column: $table.shareWeightsFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stepGoal => $composableBuilder(
    column: $table.stepGoal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get burnGoal => $composableBuilder(
    column: $table.burnGoal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get burnGoalWeekly => $composableBuilder(
    column: $table.burnGoalWeekly,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get homeOrder => $composableBuilder(
    column: $table.homeOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get planRotates => $composableBuilder(
    column: $table.planRotates,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trainingReminderMinutes => $composableBuilder(
    column: $table.trainingReminderMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get measureReminderMinutes => $composableBuilder(
    column: $table.measureReminderMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updateCheckDay => $composableBuilder(
    column: $table.updateCheckDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get platesKg => $composableBuilder(
    column: $table.platesKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get platesLb => $composableBuilder(
    column: $table.platesLb,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get muscleSetsMin => $composableBuilder(
    column: $table.muscleSetsMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get muscleSetsMax => $composableBuilder(
    column: $table.muscleSetsMax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get proteinGoal => $composableBuilder(
    column: $table.proteinGoal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get leftOut => $composableBuilder(
    column: $table.leftOut,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get productLookups => $composableBuilder(
    column: $table.productLookups,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get measuredNeeds => $composableBuilder(
    column: $table.measuredNeeds,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get darkMode =>
      $composableBuilder(column: $table.darkMode, builder: (column) => column);

  GeneratedColumn<bool> get setupDone =>
      $composableBuilder(column: $table.setupDone, builder: (column) => column);

  GeneratedColumn<bool> get solidCards => $composableBuilder(
    column: $table.solidCards,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get useLbs =>
      $composableBuilder(column: $table.useLbs, builder: (column) => column);

  GeneratedColumn<double> get weightGoalKg => $composableBuilder(
    column: $table.weightGoalKg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get calorieGoal => $composableBuilder(
    column: $table.calorieGoal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderMinutes => $composableBuilder(
    column: $table.reminderMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get aiFeatures => $composableBuilder(
    column: $table.aiFeatures,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get mealReminders => $composableBuilder(
    column: $table.mealReminders,
    builder: (column) => column,
  );

  GeneratedColumn<int> get burnReminderMinutes => $composableBuilder(
    column: $table.burnReminderMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get healthApps => $composableBuilder(
    column: $table.healthApps,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get healthWeight => $composableBuilder(
    column: $table.healthWeight,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shareWorkoutsFrom => $composableBuilder(
    column: $table.shareWorkoutsFrom,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shareWeightsFrom => $composableBuilder(
    column: $table.shareWeightsFrom,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stepGoal =>
      $composableBuilder(column: $table.stepGoal, builder: (column) => column);

  GeneratedColumn<int> get burnGoal =>
      $composableBuilder(column: $table.burnGoal, builder: (column) => column);

  GeneratedColumn<bool> get burnGoalWeekly => $composableBuilder(
    column: $table.burnGoalWeekly,
    builder: (column) => column,
  );

  GeneratedColumn<String> get homeOrder =>
      $composableBuilder(column: $table.homeOrder, builder: (column) => column);

  GeneratedColumn<bool> get planRotates => $composableBuilder(
    column: $table.planRotates,
    builder: (column) => column,
  );

  GeneratedColumn<int> get trainingReminderMinutes => $composableBuilder(
    column: $table.trainingReminderMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get measureReminderMinutes => $composableBuilder(
    column: $table.measureReminderMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updateCheckDay => $composableBuilder(
    column: $table.updateCheckDay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get equipment =>
      $composableBuilder(column: $table.equipment, builder: (column) => column);

  GeneratedColumn<String> get platesKg =>
      $composableBuilder(column: $table.platesKg, builder: (column) => column);

  GeneratedColumn<String> get platesLb =>
      $composableBuilder(column: $table.platesLb, builder: (column) => column);

  GeneratedColumn<int> get muscleSetsMin => $composableBuilder(
    column: $table.muscleSetsMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get muscleSetsMax => $composableBuilder(
    column: $table.muscleSetsMax,
    builder: (column) => column,
  );

  GeneratedColumn<int> get proteinGoal => $composableBuilder(
    column: $table.proteinGoal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get leftOut =>
      $composableBuilder(column: $table.leftOut, builder: (column) => column);

  GeneratedColumn<bool> get productLookups => $composableBuilder(
    column: $table.productLookups,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get measuredNeeds => $composableBuilder(
    column: $table.measuredNeeds,
    builder: (column) => column,
  );
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          SettingsRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingsRow,
            BaseReferences<_$AppDatabase, $SettingsTable, SettingsRow>,
          ),
          SettingsRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> darkMode = const Value.absent(),
                Value<bool> setupDone = const Value.absent(),
                Value<bool?> solidCards = const Value.absent(),
                Value<bool> useLbs = const Value.absent(),
                Value<double?> weightGoalKg = const Value.absent(),
                Value<int?> calorieGoal = const Value.absent(),
                Value<int?> reminderMinutes = const Value.absent(),
                Value<bool> aiFeatures = const Value.absent(),
                Value<bool> mealReminders = const Value.absent(),
                Value<int?> burnReminderMinutes = const Value.absent(),
                Value<bool> healthApps = const Value.absent(),
                Value<bool> healthWeight = const Value.absent(),
                Value<String?> shareWorkoutsFrom = const Value.absent(),
                Value<String?> shareWeightsFrom = const Value.absent(),
                Value<int?> stepGoal = const Value.absent(),
                Value<int?> burnGoal = const Value.absent(),
                Value<bool> burnGoalWeekly = const Value.absent(),
                Value<String?> homeOrder = const Value.absent(),
                Value<bool> planRotates = const Value.absent(),
                Value<int?> trainingReminderMinutes = const Value.absent(),
                Value<int?> measureReminderMinutes = const Value.absent(),
                Value<String?> updateCheckDay = const Value.absent(),
                Value<String?> equipment = const Value.absent(),
                Value<String?> platesKg = const Value.absent(),
                Value<String?> platesLb = const Value.absent(),
                Value<int?> muscleSetsMin = const Value.absent(),
                Value<int?> muscleSetsMax = const Value.absent(),
                Value<int?> proteinGoal = const Value.absent(),
                Value<String?> leftOut = const Value.absent(),
                Value<bool> productLookups = const Value.absent(),
                Value<bool> measuredNeeds = const Value.absent(),
              }) => SettingsCompanion(
                id: id,
                darkMode: darkMode,
                setupDone: setupDone,
                solidCards: solidCards,
                useLbs: useLbs,
                weightGoalKg: weightGoalKg,
                calorieGoal: calorieGoal,
                reminderMinutes: reminderMinutes,
                aiFeatures: aiFeatures,
                mealReminders: mealReminders,
                burnReminderMinutes: burnReminderMinutes,
                healthApps: healthApps,
                healthWeight: healthWeight,
                shareWorkoutsFrom: shareWorkoutsFrom,
                shareWeightsFrom: shareWeightsFrom,
                stepGoal: stepGoal,
                burnGoal: burnGoal,
                burnGoalWeekly: burnGoalWeekly,
                homeOrder: homeOrder,
                planRotates: planRotates,
                trainingReminderMinutes: trainingReminderMinutes,
                measureReminderMinutes: measureReminderMinutes,
                updateCheckDay: updateCheckDay,
                equipment: equipment,
                platesKg: platesKg,
                platesLb: platesLb,
                muscleSetsMin: muscleSetsMin,
                muscleSetsMax: muscleSetsMax,
                proteinGoal: proteinGoal,
                leftOut: leftOut,
                productLookups: productLookups,
                measuredNeeds: measuredNeeds,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> darkMode = const Value.absent(),
                Value<bool> setupDone = const Value.absent(),
                Value<bool?> solidCards = const Value.absent(),
                Value<bool> useLbs = const Value.absent(),
                Value<double?> weightGoalKg = const Value.absent(),
                Value<int?> calorieGoal = const Value.absent(),
                Value<int?> reminderMinutes = const Value.absent(),
                Value<bool> aiFeatures = const Value.absent(),
                Value<bool> mealReminders = const Value.absent(),
                Value<int?> burnReminderMinutes = const Value.absent(),
                Value<bool> healthApps = const Value.absent(),
                Value<bool> healthWeight = const Value.absent(),
                Value<String?> shareWorkoutsFrom = const Value.absent(),
                Value<String?> shareWeightsFrom = const Value.absent(),
                Value<int?> stepGoal = const Value.absent(),
                Value<int?> burnGoal = const Value.absent(),
                Value<bool> burnGoalWeekly = const Value.absent(),
                Value<String?> homeOrder = const Value.absent(),
                Value<bool> planRotates = const Value.absent(),
                Value<int?> trainingReminderMinutes = const Value.absent(),
                Value<int?> measureReminderMinutes = const Value.absent(),
                Value<String?> updateCheckDay = const Value.absent(),
                Value<String?> equipment = const Value.absent(),
                Value<String?> platesKg = const Value.absent(),
                Value<String?> platesLb = const Value.absent(),
                Value<int?> muscleSetsMin = const Value.absent(),
                Value<int?> muscleSetsMax = const Value.absent(),
                Value<int?> proteinGoal = const Value.absent(),
                Value<String?> leftOut = const Value.absent(),
                Value<bool> productLookups = const Value.absent(),
                Value<bool> measuredNeeds = const Value.absent(),
              }) => SettingsCompanion.insert(
                id: id,
                darkMode: darkMode,
                setupDone: setupDone,
                solidCards: solidCards,
                useLbs: useLbs,
                weightGoalKg: weightGoalKg,
                calorieGoal: calorieGoal,
                reminderMinutes: reminderMinutes,
                aiFeatures: aiFeatures,
                mealReminders: mealReminders,
                burnReminderMinutes: burnReminderMinutes,
                healthApps: healthApps,
                healthWeight: healthWeight,
                shareWorkoutsFrom: shareWorkoutsFrom,
                shareWeightsFrom: shareWeightsFrom,
                stepGoal: stepGoal,
                burnGoal: burnGoal,
                burnGoalWeekly: burnGoalWeekly,
                homeOrder: homeOrder,
                planRotates: planRotates,
                trainingReminderMinutes: trainingReminderMinutes,
                measureReminderMinutes: measureReminderMinutes,
                updateCheckDay: updateCheckDay,
                equipment: equipment,
                platesKg: platesKg,
                platesLb: platesLb,
                muscleSetsMin: muscleSetsMin,
                muscleSetsMax: muscleSetsMax,
                proteinGoal: proteinGoal,
                leftOut: leftOut,
                productLookups: productLookups,
                measuredNeeds: measuredNeeds,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, SettingsRow>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, SettingsRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      SettingsRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (SettingsRow, BaseReferences<_$AppDatabase, $SettingsTable, SettingsRow>),
      SettingsRow,
      PrefetchHooks Function()
    >;
typedef $$WeightsTableCreateCompanionBuilder =
    WeightsCompanion Function({
      required String day,
      required double weightKg,
      Value<String?> app,
      Value<int> rowid,
    });
typedef $$WeightsTableUpdateCompanionBuilder =
    WeightsCompanion Function({
      Value<String> day,
      Value<double> weightKg,
      Value<String?> app,
      Value<int> rowid,
    });

class $$WeightsTableFilterComposer
    extends Composer<_$AppDatabase, $WeightsTable> {
  $$WeightsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get app => $composableBuilder(
    column: $table.app,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WeightsTableOrderingComposer
    extends Composer<_$AppDatabase, $WeightsTable> {
  $$WeightsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get app => $composableBuilder(
    column: $table.app,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WeightsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeightsTable> {
  $$WeightsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<String> get app =>
      $composableBuilder(column: $table.app, builder: (column) => column);
}

class $$WeightsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeightsTable,
          WeightRow,
          $$WeightsTableFilterComposer,
          $$WeightsTableOrderingComposer,
          $$WeightsTableAnnotationComposer,
          $$WeightsTableCreateCompanionBuilder,
          $$WeightsTableUpdateCompanionBuilder,
          (WeightRow, BaseReferences<_$AppDatabase, $WeightsTable, WeightRow>),
          WeightRow,
          PrefetchHooks Function()
        > {
  $$WeightsTableTableManager(_$AppDatabase db, $WeightsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeightsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeightsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeightsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<String?> app = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WeightsCompanion(
                day: day,
                weightKg: weightKg,
                app: app,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required double weightKg,
                Value<String?> app = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WeightsCompanion.insert(
                day: day,
                weightKg: weightKg,
                app: app,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WeightsTable, WeightRow>(table),
                  BaseReferences<_$AppDatabase, $WeightsTable, WeightRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WeightsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeightsTable,
      WeightRow,
      $$WeightsTableFilterComposer,
      $$WeightsTableOrderingComposer,
      $$WeightsTableAnnotationComposer,
      $$WeightsTableCreateCompanionBuilder,
      $$WeightsTableUpdateCompanionBuilder,
      (WeightRow, BaseReferences<_$AppDatabase, $WeightsTable, WeightRow>),
      WeightRow,
      PrefetchHooks Function()
    >;
typedef $$TemplatesTableCreateCompanionBuilder =
    TemplatesCompanion Function({
      required String id,
      required String name,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$TemplatesTableUpdateCompanionBuilder =
    TemplatesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$TemplatesTableReferences
    extends BaseReferences<_$AppDatabase, $TemplatesTable, TemplateRow> {
  $$TemplatesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TemplateExercisesTable, List<TemplateExerciseRow>>
  _templateExercisesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.templateExercises,
        aliasName: 'templates__id__template_exercises__template_id',
      );

  $$TemplateExercisesTableProcessedTableManager get templateExercisesRefs {
    final manager = $$TemplateExercisesTableTableManager(
      $_db,
      $_db.templateExercises,
    ).filter((f) => f.templateId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _templateExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TemplatesTableFilterComposer
    extends Composer<_$AppDatabase, $TemplatesTable> {
  $$TemplatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> templateExercisesRefs(
    Expression<bool> Function($$TemplateExercisesTableFilterComposer f) f,
  ) {
    final $$TemplateExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.templateExercises,
      getReferencedColumn: (t) => t.templateId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplateExercisesTableFilterComposer(
            $db: $db,
            $table: $db.templateExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TemplatesTableOrderingComposer
    extends Composer<_$AppDatabase, $TemplatesTable> {
  $$TemplatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TemplatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TemplatesTable> {
  $$TemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> templateExercisesRefs<T extends Object>(
    Expression<T> Function($$TemplateExercisesTableAnnotationComposer a) f,
  ) {
    final $$TemplateExercisesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.templateExercises,
          getReferencedColumn: (t) => t.templateId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TemplateExercisesTableAnnotationComposer(
                $db: $db,
                $table: $db.templateExercises,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$TemplatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TemplatesTable,
          TemplateRow,
          $$TemplatesTableFilterComposer,
          $$TemplatesTableOrderingComposer,
          $$TemplatesTableAnnotationComposer,
          $$TemplatesTableCreateCompanionBuilder,
          $$TemplatesTableUpdateCompanionBuilder,
          (TemplateRow, $$TemplatesTableReferences),
          TemplateRow,
          PrefetchHooks Function({bool templateExercisesRefs})
        > {
  $$TemplatesTableTableManager(_$AppDatabase db, $TemplatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TemplatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TemplatesCompanion(
                id: id,
                name: name,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => TemplatesCompanion.insert(
                id: id,
                name: name,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TemplatesTable, TemplateRow>(table),
                  $$TemplatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({templateExercisesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (templateExercisesRefs) db.templateExercises,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (templateExercisesRefs)
                    await $_getPrefetchedDataByColumns<
                      TemplateRow,
                      $TemplatesTable,
                      TemplateExerciseRow,
                      $TemplateExercisesTable
                    >(
                      currentTable: table,
                      referencedTable: $$TemplatesTableReferences
                          ._templateExercisesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$TemplatesTableReferences(
                            db,
                            table,
                            p0,
                          ).templateExercisesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'template_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TemplatesTable,
      TemplateRow,
      $$TemplatesTableFilterComposer,
      $$TemplatesTableOrderingComposer,
      $$TemplatesTableAnnotationComposer,
      $$TemplatesTableCreateCompanionBuilder,
      $$TemplatesTableUpdateCompanionBuilder,
      (TemplateRow, $$TemplatesTableReferences),
      TemplateRow,
      PrefetchHooks Function({bool templateExercisesRefs})
    >;
typedef $$TemplateExercisesTableCreateCompanionBuilder =
    TemplateExercisesCompanion Function({
      required String templateId,
      required int position,
      required String exerciseId,
      required String name,
      Value<String?> target,
      Value<bool> superset,
      Value<int> rowid,
    });
typedef $$TemplateExercisesTableUpdateCompanionBuilder =
    TemplateExercisesCompanion Function({
      Value<String> templateId,
      Value<int> position,
      Value<String> exerciseId,
      Value<String> name,
      Value<String?> target,
      Value<bool> superset,
      Value<int> rowid,
    });

final class $$TemplateExercisesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $TemplateExercisesTable,
          TemplateExerciseRow
        > {
  $$TemplateExercisesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TemplatesTable _templateIdTable(_$AppDatabase db) => db.templates
      .createAlias('template_exercises__template_id__templates__id');

  $$TemplatesTableProcessedTableManager get templateId {
    final $_column = $_itemColumn<String>('template_id')!;

    final manager = $$TemplatesTableTableManager(
      $_db,
      $_db.templates,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_templateIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TemplateExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $TemplateExercisesTable> {
  $$TemplateExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get superset => $composableBuilder(
    column: $table.superset,
    builder: (column) => ColumnFilters(column),
  );

  $$TemplatesTableFilterComposer get templateId {
    final $$TemplatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.templates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplatesTableFilterComposer(
            $db: $db,
            $table: $db.templates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TemplateExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $TemplateExercisesTable> {
  $$TemplateExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get superset => $composableBuilder(
    column: $table.superset,
    builder: (column) => ColumnOrderings(column),
  );

  $$TemplatesTableOrderingComposer get templateId {
    final $$TemplatesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.templates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplatesTableOrderingComposer(
            $db: $db,
            $table: $db.templates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TemplateExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TemplateExercisesTable> {
  $$TemplateExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<bool> get superset =>
      $composableBuilder(column: $table.superset, builder: (column) => column);

  $$TemplatesTableAnnotationComposer get templateId {
    final $$TemplatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.templates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplatesTableAnnotationComposer(
            $db: $db,
            $table: $db.templates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TemplateExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TemplateExercisesTable,
          TemplateExerciseRow,
          $$TemplateExercisesTableFilterComposer,
          $$TemplateExercisesTableOrderingComposer,
          $$TemplateExercisesTableAnnotationComposer,
          $$TemplateExercisesTableCreateCompanionBuilder,
          $$TemplateExercisesTableUpdateCompanionBuilder,
          (TemplateExerciseRow, $$TemplateExercisesTableReferences),
          TemplateExerciseRow,
          PrefetchHooks Function({bool templateId})
        > {
  $$TemplateExercisesTableTableManager(
    _$AppDatabase db,
    $TemplateExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TemplateExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TemplateExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TemplateExercisesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> templateId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> target = const Value.absent(),
                Value<bool> superset = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TemplateExercisesCompanion(
                templateId: templateId,
                position: position,
                exerciseId: exerciseId,
                name: name,
                target: target,
                superset: superset,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String templateId,
                required int position,
                required String exerciseId,
                required String name,
                Value<String?> target = const Value.absent(),
                Value<bool> superset = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TemplateExercisesCompanion.insert(
                templateId: templateId,
                position: position,
                exerciseId: exerciseId,
                name: name,
                target: target,
                superset: superset,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TemplateExercisesTable, TemplateExerciseRow>(
                    table,
                  ),
                  $$TemplateExercisesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({templateId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (templateId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.templateId,
                                referencedTable:
                                    $$TemplateExercisesTableReferences
                                        ._templateIdTable(db),
                                referencedColumn:
                                    $$TemplateExercisesTableReferences
                                        ._templateIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TemplateExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TemplateExercisesTable,
      TemplateExerciseRow,
      $$TemplateExercisesTableFilterComposer,
      $$TemplateExercisesTableOrderingComposer,
      $$TemplateExercisesTableAnnotationComposer,
      $$TemplateExercisesTableCreateCompanionBuilder,
      $$TemplateExercisesTableUpdateCompanionBuilder,
      (TemplateExerciseRow, $$TemplateExercisesTableReferences),
      TemplateExerciseRow,
      PrefetchHooks Function({bool templateId})
    >;
typedef $$WorkoutsTableCreateCompanionBuilder =
    WorkoutsCompanion Function({
      required String id,
      Value<String?> templateId,
      Value<String?> name,
      required String day,
      required DateTime createdAt,
      Value<bool> finished,
      Value<int?> trainedSeconds,
      Value<DateTime?> lastSetAt,
      Value<String?> note,
      Value<double?> bodyWeightKg,
      Value<int> rowid,
    });
typedef $$WorkoutsTableUpdateCompanionBuilder =
    WorkoutsCompanion Function({
      Value<String> id,
      Value<String?> templateId,
      Value<String?> name,
      Value<String> day,
      Value<DateTime> createdAt,
      Value<bool> finished,
      Value<int?> trainedSeconds,
      Value<DateTime?> lastSetAt,
      Value<String?> note,
      Value<double?> bodyWeightKg,
      Value<int> rowid,
    });

final class $$WorkoutsTableReferences
    extends BaseReferences<_$AppDatabase, $WorkoutsTable, WorkoutRow> {
  $$WorkoutsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$WorkoutExercisesTable, List<WorkoutExerciseRow>>
  _workoutExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.workoutExercises,
    aliasName: 'workouts__id__workout_exercises__workout_id',
  );

  $$WorkoutExercisesTableProcessedTableManager get workoutExercisesRefs {
    final manager = $$WorkoutExercisesTableTableManager(
      $_db,
      $_db.workoutExercises,
    ).filter((f) => f.workoutId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _workoutExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ActivitiesTable, List<ActivityRow>>
  _activitiesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.activities,
    aliasName: 'workouts__id__activities__workout_id',
  );

  $$ActivitiesTableProcessedTableManager get activitiesRefs {
    final manager = $$ActivitiesTableTableManager(
      $_db,
      $_db.activities,
    ).filter((f) => f.workoutId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_activitiesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutsTable> {
  $$WorkoutsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get finished => $composableBuilder(
    column: $table.finished,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trainedSeconds => $composableBuilder(
    column: $table.trainedSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSetAt => $composableBuilder(
    column: $table.lastSetAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bodyWeightKg => $composableBuilder(
    column: $table.bodyWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> workoutExercisesRefs(
    Expression<bool> Function($$WorkoutExercisesTableFilterComposer f) f,
  ) {
    final $$WorkoutExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableFilterComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> activitiesRefs(
    Expression<bool> Function($$ActivitiesTableFilterComposer f) f,
  ) {
    final $$ActivitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableFilterComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutsTable> {
  $$WorkoutsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get finished => $composableBuilder(
    column: $table.finished,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trainedSeconds => $composableBuilder(
    column: $table.trainedSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSetAt => $composableBuilder(
    column: $table.lastSetAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bodyWeightKg => $composableBuilder(
    column: $table.bodyWeightKg,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkoutsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutsTable> {
  $$WorkoutsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get finished =>
      $composableBuilder(column: $table.finished, builder: (column) => column);

  GeneratedColumn<int> get trainedSeconds => $composableBuilder(
    column: $table.trainedSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSetAt =>
      $composableBuilder(column: $table.lastSetAt, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<double> get bodyWeightKg => $composableBuilder(
    column: $table.bodyWeightKg,
    builder: (column) => column,
  );

  Expression<T> workoutExercisesRefs<T extends Object>(
    Expression<T> Function($$WorkoutExercisesTableAnnotationComposer a) f,
  ) {
    final $$WorkoutExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> activitiesRefs<T extends Object>(
    Expression<T> Function($$ActivitiesTableAnnotationComposer a) f,
  ) {
    final $$ActivitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.activities,
      getReferencedColumn: (t) => t.workoutId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActivitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.activities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutsTable,
          WorkoutRow,
          $$WorkoutsTableFilterComposer,
          $$WorkoutsTableOrderingComposer,
          $$WorkoutsTableAnnotationComposer,
          $$WorkoutsTableCreateCompanionBuilder,
          $$WorkoutsTableUpdateCompanionBuilder,
          (WorkoutRow, $$WorkoutsTableReferences),
          WorkoutRow,
          PrefetchHooks Function({
            bool workoutExercisesRefs,
            bool activitiesRefs,
          })
        > {
  $$WorkoutsTableTableManager(_$AppDatabase db, $WorkoutsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> templateId = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> finished = const Value.absent(),
                Value<int?> trainedSeconds = const Value.absent(),
                Value<DateTime?> lastSetAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<double?> bodyWeightKg = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutsCompanion(
                id: id,
                templateId: templateId,
                name: name,
                day: day,
                createdAt: createdAt,
                finished: finished,
                trainedSeconds: trainedSeconds,
                lastSetAt: lastSetAt,
                note: note,
                bodyWeightKg: bodyWeightKg,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> templateId = const Value.absent(),
                Value<String?> name = const Value.absent(),
                required String day,
                required DateTime createdAt,
                Value<bool> finished = const Value.absent(),
                Value<int?> trainedSeconds = const Value.absent(),
                Value<DateTime?> lastSetAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<double?> bodyWeightKg = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutsCompanion.insert(
                id: id,
                templateId: templateId,
                name: name,
                day: day,
                createdAt: createdAt,
                finished: finished,
                trainedSeconds: trainedSeconds,
                lastSetAt: lastSetAt,
                note: note,
                bodyWeightKg: bodyWeightKg,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutsTable, WorkoutRow>(table),
                  $$WorkoutsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({workoutExercisesRefs = false, activitiesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (workoutExercisesRefs) db.workoutExercises,
                    if (activitiesRefs) db.activities,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (workoutExercisesRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkoutRow,
                          $WorkoutsTable,
                          WorkoutExerciseRow,
                          $WorkoutExercisesTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutsTableReferences
                              ._workoutExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutsTableReferences(
                                db,
                                table,
                                p0,
                              ).workoutExercisesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'workout_id',
                          typedResults: items,
                        ),
                      if (activitiesRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkoutRow,
                          $WorkoutsTable,
                          ActivityRow,
                          $ActivitiesTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutsTableReferences
                              ._activitiesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutsTableReferences(
                                db,
                                table,
                                p0,
                              ).activitiesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'workout_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WorkoutsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutsTable,
      WorkoutRow,
      $$WorkoutsTableFilterComposer,
      $$WorkoutsTableOrderingComposer,
      $$WorkoutsTableAnnotationComposer,
      $$WorkoutsTableCreateCompanionBuilder,
      $$WorkoutsTableUpdateCompanionBuilder,
      (WorkoutRow, $$WorkoutsTableReferences),
      WorkoutRow,
      PrefetchHooks Function({bool workoutExercisesRefs, bool activitiesRefs})
    >;
typedef $$WorkoutExercisesTableCreateCompanionBuilder =
    WorkoutExercisesCompanion Function({
      Value<int> id,
      required String workoutId,
      required int position,
      required String exerciseId,
      required String name,
      required DateTime createdAt,
      Value<String?> target,
      Value<String?> note,
      Value<bool> superset,
    });
typedef $$WorkoutExercisesTableUpdateCompanionBuilder =
    WorkoutExercisesCompanion Function({
      Value<int> id,
      Value<String> workoutId,
      Value<int> position,
      Value<String> exerciseId,
      Value<String> name,
      Value<DateTime> createdAt,
      Value<String?> target,
      Value<String?> note,
      Value<bool> superset,
    });

final class $$WorkoutExercisesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $WorkoutExercisesTable,
          WorkoutExerciseRow
        > {
  $$WorkoutExercisesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutsTable _workoutIdTable(_$AppDatabase db) =>
      db.workouts.createAlias('workout_exercises__workout_id__workouts__id');

  $$WorkoutsTableProcessedTableManager get workoutId {
    final $_column = $_itemColumn<String>('workout_id')!;

    final manager = $$WorkoutsTableTableManager(
      $_db,
      $_db.workouts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workoutIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$WorkoutSetsTable, List<WorkoutSetRow>>
  _workoutSetsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.workoutSets,
    aliasName: 'workout_exercises__id__workout_sets__workout_exercise_id',
  );

  $$WorkoutSetsTableProcessedTableManager get workoutSetsRefs {
    final manager = $$WorkoutSetsTableTableManager(
      $_db,
      $_db.workoutSets,
    ).filter((f) => f.workoutExerciseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_workoutSetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutExercisesTable> {
  $$WorkoutExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get superset => $composableBuilder(
    column: $table.superset,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutsTableFilterComposer get workoutId {
    final $$WorkoutsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableFilterComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> workoutSetsRefs(
    Expression<bool> Function($$WorkoutSetsTableFilterComposer f) f,
  ) {
    final $$WorkoutSetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutSets,
      getReferencedColumn: (t) => t.workoutExerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSetsTableFilterComposer(
            $db: $db,
            $table: $db.workoutSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutExercisesTable> {
  $$WorkoutExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get superset => $composableBuilder(
    column: $table.superset,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutsTableOrderingComposer get workoutId {
    final $$WorkoutsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableOrderingComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutExercisesTable> {
  $$WorkoutExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get superset =>
      $composableBuilder(column: $table.superset, builder: (column) => column);

  $$WorkoutsTableAnnotationComposer get workoutId {
    final $$WorkoutsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableAnnotationComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> workoutSetsRefs<T extends Object>(
    Expression<T> Function($$WorkoutSetsTableAnnotationComposer a) f,
  ) {
    final $$WorkoutSetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutSets,
      getReferencedColumn: (t) => t.workoutExerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSetsTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutExercisesTable,
          WorkoutExerciseRow,
          $$WorkoutExercisesTableFilterComposer,
          $$WorkoutExercisesTableOrderingComposer,
          $$WorkoutExercisesTableAnnotationComposer,
          $$WorkoutExercisesTableCreateCompanionBuilder,
          $$WorkoutExercisesTableUpdateCompanionBuilder,
          (WorkoutExerciseRow, $$WorkoutExercisesTableReferences),
          WorkoutExerciseRow,
          PrefetchHooks Function({bool workoutId, bool workoutSetsRefs})
        > {
  $$WorkoutExercisesTableTableManager(
    _$AppDatabase db,
    $WorkoutExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> workoutId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> target = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<bool> superset = const Value.absent(),
              }) => WorkoutExercisesCompanion(
                id: id,
                workoutId: workoutId,
                position: position,
                exerciseId: exerciseId,
                name: name,
                createdAt: createdAt,
                target: target,
                note: note,
                superset: superset,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String workoutId,
                required int position,
                required String exerciseId,
                required String name,
                required DateTime createdAt,
                Value<String?> target = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<bool> superset = const Value.absent(),
              }) => WorkoutExercisesCompanion.insert(
                id: id,
                workoutId: workoutId,
                position: position,
                exerciseId: exerciseId,
                name: name,
                createdAt: createdAt,
                target: target,
                note: note,
                superset: superset,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutExercisesTable, WorkoutExerciseRow>(
                    table,
                  ),
                  $$WorkoutExercisesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({workoutId = false, workoutSetsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (workoutSetsRefs) db.workoutSets,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (workoutId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.workoutId,
                                    referencedTable:
                                        $$WorkoutExercisesTableReferences
                                            ._workoutIdTable(db),
                                    referencedColumn:
                                        $$WorkoutExercisesTableReferences
                                            ._workoutIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (workoutSetsRefs)
                        await $_getPrefetchedDataByColumns<
                          WorkoutExerciseRow,
                          $WorkoutExercisesTable,
                          WorkoutSetRow,
                          $WorkoutSetsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutExercisesTableReferences
                              ._workoutSetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutExercisesTableReferences(
                                db,
                                table,
                                p0,
                              ).workoutSetsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'workout_exercise_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WorkoutExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutExercisesTable,
      WorkoutExerciseRow,
      $$WorkoutExercisesTableFilterComposer,
      $$WorkoutExercisesTableOrderingComposer,
      $$WorkoutExercisesTableAnnotationComposer,
      $$WorkoutExercisesTableCreateCompanionBuilder,
      $$WorkoutExercisesTableUpdateCompanionBuilder,
      (WorkoutExerciseRow, $$WorkoutExercisesTableReferences),
      WorkoutExerciseRow,
      PrefetchHooks Function({bool workoutId, bool workoutSetsRefs})
    >;
typedef $$WorkoutSetsTableCreateCompanionBuilder =
    WorkoutSetsCompanion Function({
      required int workoutExerciseId,
      required int position,
      required double weightKg,
      required int reps,
      Value<int?> durationSeconds,
      Value<SetKind?> kind,
      Value<int?> repsLeft,
      Value<int> rowid,
    });
typedef $$WorkoutSetsTableUpdateCompanionBuilder =
    WorkoutSetsCompanion Function({
      Value<int> workoutExerciseId,
      Value<int> position,
      Value<double> weightKg,
      Value<int> reps,
      Value<int?> durationSeconds,
      Value<SetKind?> kind,
      Value<int?> repsLeft,
      Value<int> rowid,
    });

final class $$WorkoutSetsTableReferences
    extends BaseReferences<_$AppDatabase, $WorkoutSetsTable, WorkoutSetRow> {
  $$WorkoutSetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WorkoutExercisesTable _workoutExerciseIdTable(_$AppDatabase db) => db
      .workoutExercises
      .createAlias('workout_sets__workout_exercise_id__workout_exercises__id');

  $$WorkoutExercisesTableProcessedTableManager get workoutExerciseId {
    final $_column = $_itemColumn<int>('workout_exercise_id')!;

    final manager = $$WorkoutExercisesTableTableManager(
      $_db,
      $_db.workoutExercises,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workoutExerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WorkoutSetsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutSetsTable> {
  $$WorkoutSetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SetKind?, SetKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get repsLeft => $composableBuilder(
    column: $table.repsLeft,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutExercisesTableFilterComposer get workoutExerciseId {
    final $$WorkoutExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutExerciseId,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableFilterComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutSetsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutSetsTable> {
  $$WorkoutSetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repsLeft => $composableBuilder(
    column: $table.repsLeft,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutExercisesTableOrderingComposer get workoutExerciseId {
    final $$WorkoutExercisesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutExerciseId,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableOrderingComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutSetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutSetsTable> {
  $$WorkoutSetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SetKind?, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get repsLeft =>
      $composableBuilder(column: $table.repsLeft, builder: (column) => column);

  $$WorkoutExercisesTableAnnotationComposer get workoutExerciseId {
    final $$WorkoutExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutExerciseId,
      referencedTable: $db.workoutExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutSetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutSetsTable,
          WorkoutSetRow,
          $$WorkoutSetsTableFilterComposer,
          $$WorkoutSetsTableOrderingComposer,
          $$WorkoutSetsTableAnnotationComposer,
          $$WorkoutSetsTableCreateCompanionBuilder,
          $$WorkoutSetsTableUpdateCompanionBuilder,
          (WorkoutSetRow, $$WorkoutSetsTableReferences),
          WorkoutSetRow,
          PrefetchHooks Function({bool workoutExerciseId})
        > {
  $$WorkoutSetsTableTableManager(_$AppDatabase db, $WorkoutSetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutSetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutSetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutSetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> workoutExerciseId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<SetKind?> kind = const Value.absent(),
                Value<int?> repsLeft = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSetsCompanion(
                workoutExerciseId: workoutExerciseId,
                position: position,
                weightKg: weightKg,
                reps: reps,
                durationSeconds: durationSeconds,
                kind: kind,
                repsLeft: repsLeft,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int workoutExerciseId,
                required int position,
                required double weightKg,
                required int reps,
                Value<int?> durationSeconds = const Value.absent(),
                Value<SetKind?> kind = const Value.absent(),
                Value<int?> repsLeft = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSetsCompanion.insert(
                workoutExerciseId: workoutExerciseId,
                position: position,
                weightKg: weightKg,
                reps: reps,
                durationSeconds: durationSeconds,
                kind: kind,
                repsLeft: repsLeft,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutSetsTable, WorkoutSetRow>(table),
                  $$WorkoutSetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workoutExerciseId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workoutExerciseId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.workoutExerciseId,
                                referencedTable: $$WorkoutSetsTableReferences
                                    ._workoutExerciseIdTable(db),
                                referencedColumn: $$WorkoutSetsTableReferences
                                    ._workoutExerciseIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$WorkoutSetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutSetsTable,
      WorkoutSetRow,
      $$WorkoutSetsTableFilterComposer,
      $$WorkoutSetsTableOrderingComposer,
      $$WorkoutSetsTableAnnotationComposer,
      $$WorkoutSetsTableCreateCompanionBuilder,
      $$WorkoutSetsTableUpdateCompanionBuilder,
      (WorkoutSetRow, $$WorkoutSetsTableReferences),
      WorkoutSetRow,
      PrefetchHooks Function({bool workoutExerciseId})
    >;
typedef $$CustomExercisesTableCreateCompanionBuilder =
    CustomExercisesCompanion Function({
      required String id,
      required String name,
      required String muscle,
      Value<String> description,
      Value<String?> videoUrl,
      Value<Equipment?> equipment,
      Value<ExerciseKind> kind,
      Value<int> rowid,
    });
typedef $$CustomExercisesTableUpdateCompanionBuilder =
    CustomExercisesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> muscle,
      Value<String> description,
      Value<String?> videoUrl,
      Value<Equipment?> equipment,
      Value<ExerciseKind> kind,
      Value<int> rowid,
    });

class $$CustomExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $CustomExercisesTable> {
  $$CustomExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get muscle => $composableBuilder(
    column: $table.muscle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get videoUrl => $composableBuilder(
    column: $table.videoUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Equipment?, Equipment, String> get equipment =>
      $composableBuilder(
        column: $table.equipment,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<ExerciseKind, ExerciseKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$CustomExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomExercisesTable> {
  $$CustomExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get muscle => $composableBuilder(
    column: $table.muscle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get videoUrl => $composableBuilder(
    column: $table.videoUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomExercisesTable> {
  $$CustomExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get muscle =>
      $composableBuilder(column: $table.muscle, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get videoUrl =>
      $composableBuilder(column: $table.videoUrl, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Equipment?, String> get equipment =>
      $composableBuilder(column: $table.equipment, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ExerciseKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);
}

class $$CustomExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomExercisesTable,
          CustomExerciseRow,
          $$CustomExercisesTableFilterComposer,
          $$CustomExercisesTableOrderingComposer,
          $$CustomExercisesTableAnnotationComposer,
          $$CustomExercisesTableCreateCompanionBuilder,
          $$CustomExercisesTableUpdateCompanionBuilder,
          (
            CustomExerciseRow,
            BaseReferences<
              _$AppDatabase,
              $CustomExercisesTable,
              CustomExerciseRow
            >,
          ),
          CustomExerciseRow,
          PrefetchHooks Function()
        > {
  $$CustomExercisesTableTableManager(
    _$AppDatabase db,
    $CustomExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> muscle = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> videoUrl = const Value.absent(),
                Value<Equipment?> equipment = const Value.absent(),
                Value<ExerciseKind> kind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomExercisesCompanion(
                id: id,
                name: name,
                muscle: muscle,
                description: description,
                videoUrl: videoUrl,
                equipment: equipment,
                kind: kind,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String muscle,
                Value<String> description = const Value.absent(),
                Value<String?> videoUrl = const Value.absent(),
                Value<Equipment?> equipment = const Value.absent(),
                Value<ExerciseKind> kind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomExercisesCompanion.insert(
                id: id,
                name: name,
                muscle: muscle,
                description: description,
                videoUrl: videoUrl,
                equipment: equipment,
                kind: kind,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomExercisesTable, CustomExerciseRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CustomExercisesTable,
                    CustomExerciseRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomExercisesTable,
      CustomExerciseRow,
      $$CustomExercisesTableFilterComposer,
      $$CustomExercisesTableOrderingComposer,
      $$CustomExercisesTableAnnotationComposer,
      $$CustomExercisesTableCreateCompanionBuilder,
      $$CustomExercisesTableUpdateCompanionBuilder,
      (
        CustomExerciseRow,
        BaseReferences<_$AppDatabase, $CustomExercisesTable, CustomExerciseRow>,
      ),
      CustomExerciseRow,
      PrefetchHooks Function()
    >;
typedef $$CaloriesTableCreateCompanionBuilder =
    CaloriesCompanion Function({
      required String day,
      required int kcal,
      Value<int> rowid,
    });
typedef $$CaloriesTableUpdateCompanionBuilder =
    CaloriesCompanion Function({
      Value<String> day,
      Value<int> kcal,
      Value<int> rowid,
    });

class $$CaloriesTableFilterComposer
    extends Composer<_$AppDatabase, $CaloriesTable> {
  $$CaloriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CaloriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CaloriesTable> {
  $$CaloriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CaloriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CaloriesTable> {
  $$CaloriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get kcal =>
      $composableBuilder(column: $table.kcal, builder: (column) => column);
}

class $$CaloriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CaloriesTable,
          CaloriesRow,
          $$CaloriesTableFilterComposer,
          $$CaloriesTableOrderingComposer,
          $$CaloriesTableAnnotationComposer,
          $$CaloriesTableCreateCompanionBuilder,
          $$CaloriesTableUpdateCompanionBuilder,
          (
            CaloriesRow,
            BaseReferences<_$AppDatabase, $CaloriesTable, CaloriesRow>,
          ),
          CaloriesRow,
          PrefetchHooks Function()
        > {
  $$CaloriesTableTableManager(_$AppDatabase db, $CaloriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CaloriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CaloriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CaloriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<int> kcal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CaloriesCompanion(day: day, kcal: kcal, rowid: rowid),
          createCompanionCallback:
              ({
                required String day,
                required int kcal,
                Value<int> rowid = const Value.absent(),
              }) =>
                  CaloriesCompanion.insert(day: day, kcal: kcal, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CaloriesTable, CaloriesRow>(table),
                  BaseReferences<_$AppDatabase, $CaloriesTable, CaloriesRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CaloriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CaloriesTable,
      CaloriesRow,
      $$CaloriesTableFilterComposer,
      $$CaloriesTableOrderingComposer,
      $$CaloriesTableAnnotationComposer,
      $$CaloriesTableCreateCompanionBuilder,
      $$CaloriesTableUpdateCompanionBuilder,
      (CaloriesRow, BaseReferences<_$AppDatabase, $CaloriesTable, CaloriesRow>),
      CaloriesRow,
      PrefetchHooks Function()
    >;
typedef $$FoodEntriesTableCreateCompanionBuilder =
    FoodEntriesCompanion Function({
      Value<int> id,
      required String day,
      Value<int?> minutes,
      Value<String?> meal,
      Value<String?> name,
      Value<double?> grams,
      required int kcal,
      Value<double?> protein,
    });
typedef $$FoodEntriesTableUpdateCompanionBuilder =
    FoodEntriesCompanion Function({
      Value<int> id,
      Value<String> day,
      Value<int?> minutes,
      Value<String?> meal,
      Value<String?> name,
      Value<double?> grams,
      Value<int> kcal,
      Value<double?> protein,
    });

class $$FoodEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $FoodEntriesTable> {
  $$FoodEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meal => $composableBuilder(
    column: $table.meal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get protein => $composableBuilder(
    column: $table.protein,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FoodEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodEntriesTable> {
  $$FoodEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meal => $composableBuilder(
    column: $table.meal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get protein => $composableBuilder(
    column: $table.protein,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FoodEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodEntriesTable> {
  $$FoodEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);

  GeneratedColumn<String> get meal =>
      $composableBuilder(column: $table.meal, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get grams =>
      $composableBuilder(column: $table.grams, builder: (column) => column);

  GeneratedColumn<int> get kcal =>
      $composableBuilder(column: $table.kcal, builder: (column) => column);

  GeneratedColumn<double> get protein =>
      $composableBuilder(column: $table.protein, builder: (column) => column);
}

class $$FoodEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoodEntriesTable,
          FoodEntryRow,
          $$FoodEntriesTableFilterComposer,
          $$FoodEntriesTableOrderingComposer,
          $$FoodEntriesTableAnnotationComposer,
          $$FoodEntriesTableCreateCompanionBuilder,
          $$FoodEntriesTableUpdateCompanionBuilder,
          (
            FoodEntryRow,
            BaseReferences<_$AppDatabase, $FoodEntriesTable, FoodEntryRow>,
          ),
          FoodEntryRow,
          PrefetchHooks Function()
        > {
  $$FoodEntriesTableTableManager(_$AppDatabase db, $FoodEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<int?> minutes = const Value.absent(),
                Value<String?> meal = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<double?> grams = const Value.absent(),
                Value<int> kcal = const Value.absent(),
                Value<double?> protein = const Value.absent(),
              }) => FoodEntriesCompanion(
                id: id,
                day: day,
                minutes: minutes,
                meal: meal,
                name: name,
                grams: grams,
                kcal: kcal,
                protein: protein,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String day,
                Value<int?> minutes = const Value.absent(),
                Value<String?> meal = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<double?> grams = const Value.absent(),
                required int kcal,
                Value<double?> protein = const Value.absent(),
              }) => FoodEntriesCompanion.insert(
                id: id,
                day: day,
                minutes: minutes,
                meal: meal,
                name: name,
                grams: grams,
                kcal: kcal,
                protein: protein,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoodEntriesTable, FoodEntryRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FoodEntriesTable,
                    FoodEntryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FoodEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoodEntriesTable,
      FoodEntryRow,
      $$FoodEntriesTableFilterComposer,
      $$FoodEntriesTableOrderingComposer,
      $$FoodEntriesTableAnnotationComposer,
      $$FoodEntriesTableCreateCompanionBuilder,
      $$FoodEntriesTableUpdateCompanionBuilder,
      (
        FoodEntryRow,
        BaseReferences<_$AppDatabase, $FoodEntriesTable, FoodEntryRow>,
      ),
      FoodEntryRow,
      PrefetchHooks Function()
    >;
typedef $$FoodProductsTableCreateCompanionBuilder =
    FoodProductsCompanion Function({
      required String barcode,
      required String name,
      Value<double?> kcal,
      Value<double?> protein,
      Value<double?> servingGrams,
      Value<bool> lookedUp,
      Value<int> rowid,
    });
typedef $$FoodProductsTableUpdateCompanionBuilder =
    FoodProductsCompanion Function({
      Value<String> barcode,
      Value<String> name,
      Value<double?> kcal,
      Value<double?> protein,
      Value<double?> servingGrams,
      Value<bool> lookedUp,
      Value<int> rowid,
    });

class $$FoodProductsTableFilterComposer
    extends Composer<_$AppDatabase, $FoodProductsTable> {
  $$FoodProductsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get protein => $composableBuilder(
    column: $table.protein,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get servingGrams => $composableBuilder(
    column: $table.servingGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get lookedUp => $composableBuilder(
    column: $table.lookedUp,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FoodProductsTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodProductsTable> {
  $$FoodProductsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get protein => $composableBuilder(
    column: $table.protein,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get servingGrams => $composableBuilder(
    column: $table.servingGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get lookedUp => $composableBuilder(
    column: $table.lookedUp,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FoodProductsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodProductsTable> {
  $$FoodProductsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get kcal =>
      $composableBuilder(column: $table.kcal, builder: (column) => column);

  GeneratedColumn<double> get protein =>
      $composableBuilder(column: $table.protein, builder: (column) => column);

  GeneratedColumn<double> get servingGrams => $composableBuilder(
    column: $table.servingGrams,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get lookedUp =>
      $composableBuilder(column: $table.lookedUp, builder: (column) => column);
}

class $$FoodProductsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoodProductsTable,
          ProductRow,
          $$FoodProductsTableFilterComposer,
          $$FoodProductsTableOrderingComposer,
          $$FoodProductsTableAnnotationComposer,
          $$FoodProductsTableCreateCompanionBuilder,
          $$FoodProductsTableUpdateCompanionBuilder,
          (
            ProductRow,
            BaseReferences<_$AppDatabase, $FoodProductsTable, ProductRow>,
          ),
          ProductRow,
          PrefetchHooks Function()
        > {
  $$FoodProductsTableTableManager(_$AppDatabase db, $FoodProductsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> barcode = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double?> kcal = const Value.absent(),
                Value<double?> protein = const Value.absent(),
                Value<double?> servingGrams = const Value.absent(),
                Value<bool> lookedUp = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoodProductsCompanion(
                barcode: barcode,
                name: name,
                kcal: kcal,
                protein: protein,
                servingGrams: servingGrams,
                lookedUp: lookedUp,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String barcode,
                required String name,
                Value<double?> kcal = const Value.absent(),
                Value<double?> protein = const Value.absent(),
                Value<double?> servingGrams = const Value.absent(),
                Value<bool> lookedUp = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoodProductsCompanion.insert(
                barcode: barcode,
                name: name,
                kcal: kcal,
                protein: protein,
                servingGrams: servingGrams,
                lookedUp: lookedUp,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoodProductsTable, ProductRow>(table),
                  BaseReferences<_$AppDatabase, $FoodProductsTable, ProductRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FoodProductsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoodProductsTable,
      ProductRow,
      $$FoodProductsTableFilterComposer,
      $$FoodProductsTableOrderingComposer,
      $$FoodProductsTableAnnotationComposer,
      $$FoodProductsTableCreateCompanionBuilder,
      $$FoodProductsTableUpdateCompanionBuilder,
      (
        ProductRow,
        BaseReferences<_$AppDatabase, $FoodProductsTable, ProductRow>,
      ),
      ProductRow,
      PrefetchHooks Function()
    >;
typedef $$HiddenDishesTableCreateCompanionBuilder =
    HiddenDishesCompanion Function({required String name, Value<int> rowid});
typedef $$HiddenDishesTableUpdateCompanionBuilder =
    HiddenDishesCompanion Function({Value<String> name, Value<int> rowid});

class $$HiddenDishesTableFilterComposer
    extends Composer<_$AppDatabase, $HiddenDishesTable> {
  $$HiddenDishesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HiddenDishesTableOrderingComposer
    extends Composer<_$AppDatabase, $HiddenDishesTable> {
  $$HiddenDishesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HiddenDishesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HiddenDishesTable> {
  $$HiddenDishesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);
}

class $$HiddenDishesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HiddenDishesTable,
          HiddenDishRow,
          $$HiddenDishesTableFilterComposer,
          $$HiddenDishesTableOrderingComposer,
          $$HiddenDishesTableAnnotationComposer,
          $$HiddenDishesTableCreateCompanionBuilder,
          $$HiddenDishesTableUpdateCompanionBuilder,
          (
            HiddenDishRow,
            BaseReferences<_$AppDatabase, $HiddenDishesTable, HiddenDishRow>,
          ),
          HiddenDishRow,
          PrefetchHooks Function()
        > {
  $$HiddenDishesTableTableManager(_$AppDatabase db, $HiddenDishesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HiddenDishesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HiddenDishesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HiddenDishesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HiddenDishesCompanion(name: name, rowid: rowid),
          createCompanionCallback:
              ({
                required String name,
                Value<int> rowid = const Value.absent(),
              }) => HiddenDishesCompanion.insert(name: name, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HiddenDishesTable, HiddenDishRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HiddenDishesTable,
                    HiddenDishRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HiddenDishesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HiddenDishesTable,
      HiddenDishRow,
      $$HiddenDishesTableFilterComposer,
      $$HiddenDishesTableOrderingComposer,
      $$HiddenDishesTableAnnotationComposer,
      $$HiddenDishesTableCreateCompanionBuilder,
      $$HiddenDishesTableUpdateCompanionBuilder,
      (
        HiddenDishRow,
        BaseReferences<_$AppDatabase, $HiddenDishesTable, HiddenDishRow>,
      ),
      HiddenDishRow,
      PrefetchHooks Function()
    >;
typedef $$OwnDishesTableCreateCompanionBuilder =
    OwnDishesCompanion Function({
      Value<int> id,
      required String name,
      required String meals,
    });
typedef $$OwnDishesTableUpdateCompanionBuilder =
    OwnDishesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> meals,
    });

final class $$OwnDishesTableReferences
    extends BaseReferences<_$AppDatabase, $OwnDishesTable, OwnDishRow> {
  $$OwnDishesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$OwnDishFoodsTable, List<OwnDishFoodRow>>
  _ownDishFoodsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.ownDishFoods,
    aliasName: 'own_dishes__id__own_dish_foods__dish_id',
  );

  $$OwnDishFoodsTableProcessedTableManager get ownDishFoodsRefs {
    final manager = $$OwnDishFoodsTableTableManager(
      $_db,
      $_db.ownDishFoods,
    ).filter((f) => f.dishId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ownDishFoodsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OwnDishesTableFilterComposer
    extends Composer<_$AppDatabase, $OwnDishesTable> {
  $$OwnDishesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meals => $composableBuilder(
    column: $table.meals,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> ownDishFoodsRefs(
    Expression<bool> Function($$OwnDishFoodsTableFilterComposer f) f,
  ) {
    final $$OwnDishFoodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ownDishFoods,
      getReferencedColumn: (t) => t.dishId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OwnDishFoodsTableFilterComposer(
            $db: $db,
            $table: $db.ownDishFoods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OwnDishesTableOrderingComposer
    extends Composer<_$AppDatabase, $OwnDishesTable> {
  $$OwnDishesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meals => $composableBuilder(
    column: $table.meals,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OwnDishesTableAnnotationComposer
    extends Composer<_$AppDatabase, $OwnDishesTable> {
  $$OwnDishesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get meals =>
      $composableBuilder(column: $table.meals, builder: (column) => column);

  Expression<T> ownDishFoodsRefs<T extends Object>(
    Expression<T> Function($$OwnDishFoodsTableAnnotationComposer a) f,
  ) {
    final $$OwnDishFoodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ownDishFoods,
      getReferencedColumn: (t) => t.dishId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OwnDishFoodsTableAnnotationComposer(
            $db: $db,
            $table: $db.ownDishFoods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OwnDishesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OwnDishesTable,
          OwnDishRow,
          $$OwnDishesTableFilterComposer,
          $$OwnDishesTableOrderingComposer,
          $$OwnDishesTableAnnotationComposer,
          $$OwnDishesTableCreateCompanionBuilder,
          $$OwnDishesTableUpdateCompanionBuilder,
          (OwnDishRow, $$OwnDishesTableReferences),
          OwnDishRow,
          PrefetchHooks Function({bool ownDishFoodsRefs})
        > {
  $$OwnDishesTableTableManager(_$AppDatabase db, $OwnDishesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OwnDishesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OwnDishesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OwnDishesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> meals = const Value.absent(),
              }) => OwnDishesCompanion(id: id, name: name, meals: meals),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String meals,
              }) => OwnDishesCompanion.insert(id: id, name: name, meals: meals),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OwnDishesTable, OwnDishRow>(table),
                  $$OwnDishesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownDishFoodsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (ownDishFoodsRefs) db.ownDishFoods],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (ownDishFoodsRefs)
                    await $_getPrefetchedDataByColumns<
                      OwnDishRow,
                      $OwnDishesTable,
                      OwnDishFoodRow,
                      $OwnDishFoodsTable
                    >(
                      currentTable: table,
                      referencedTable: $$OwnDishesTableReferences
                          ._ownDishFoodsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$OwnDishesTableReferences(
                            db,
                            table,
                            p0,
                          ).ownDishFoodsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'dish_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$OwnDishesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OwnDishesTable,
      OwnDishRow,
      $$OwnDishesTableFilterComposer,
      $$OwnDishesTableOrderingComposer,
      $$OwnDishesTableAnnotationComposer,
      $$OwnDishesTableCreateCompanionBuilder,
      $$OwnDishesTableUpdateCompanionBuilder,
      (OwnDishRow, $$OwnDishesTableReferences),
      OwnDishRow,
      PrefetchHooks Function({bool ownDishFoodsRefs})
    >;
typedef $$OwnDishFoodsTableCreateCompanionBuilder =
    OwnDishFoodsCompanion Function({
      required int dishId,
      required int position,
      required String food,
      required double grams,
      Value<int> rowid,
    });
typedef $$OwnDishFoodsTableUpdateCompanionBuilder =
    OwnDishFoodsCompanion Function({
      Value<int> dishId,
      Value<int> position,
      Value<String> food,
      Value<double> grams,
      Value<int> rowid,
    });

final class $$OwnDishFoodsTableReferences
    extends BaseReferences<_$AppDatabase, $OwnDishFoodsTable, OwnDishFoodRow> {
  $$OwnDishFoodsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OwnDishesTable _dishIdTable(_$AppDatabase db) =>
      db.ownDishes.createAlias('own_dish_foods__dish_id__own_dishes__id');

  $$OwnDishesTableProcessedTableManager get dishId {
    final $_column = $_itemColumn<int>('dish_id')!;

    final manager = $$OwnDishesTableTableManager(
      $_db,
      $_db.ownDishes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_dishIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OwnDishFoodsTableFilterComposer
    extends Composer<_$AppDatabase, $OwnDishFoodsTable> {
  $$OwnDishFoodsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get food => $composableBuilder(
    column: $table.food,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnFilters(column),
  );

  $$OwnDishesTableFilterComposer get dishId {
    final $$OwnDishesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dishId,
      referencedTable: $db.ownDishes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OwnDishesTableFilterComposer(
            $db: $db,
            $table: $db.ownDishes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OwnDishFoodsTableOrderingComposer
    extends Composer<_$AppDatabase, $OwnDishFoodsTable> {
  $$OwnDishFoodsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get food => $composableBuilder(
    column: $table.food,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnOrderings(column),
  );

  $$OwnDishesTableOrderingComposer get dishId {
    final $$OwnDishesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dishId,
      referencedTable: $db.ownDishes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OwnDishesTableOrderingComposer(
            $db: $db,
            $table: $db.ownDishes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OwnDishFoodsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OwnDishFoodsTable> {
  $$OwnDishFoodsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get food =>
      $composableBuilder(column: $table.food, builder: (column) => column);

  GeneratedColumn<double> get grams =>
      $composableBuilder(column: $table.grams, builder: (column) => column);

  $$OwnDishesTableAnnotationComposer get dishId {
    final $$OwnDishesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dishId,
      referencedTable: $db.ownDishes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OwnDishesTableAnnotationComposer(
            $db: $db,
            $table: $db.ownDishes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OwnDishFoodsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OwnDishFoodsTable,
          OwnDishFoodRow,
          $$OwnDishFoodsTableFilterComposer,
          $$OwnDishFoodsTableOrderingComposer,
          $$OwnDishFoodsTableAnnotationComposer,
          $$OwnDishFoodsTableCreateCompanionBuilder,
          $$OwnDishFoodsTableUpdateCompanionBuilder,
          (OwnDishFoodRow, $$OwnDishFoodsTableReferences),
          OwnDishFoodRow,
          PrefetchHooks Function({bool dishId})
        > {
  $$OwnDishFoodsTableTableManager(_$AppDatabase db, $OwnDishFoodsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OwnDishFoodsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OwnDishFoodsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OwnDishFoodsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> dishId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> food = const Value.absent(),
                Value<double> grams = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OwnDishFoodsCompanion(
                dishId: dishId,
                position: position,
                food: food,
                grams: grams,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int dishId,
                required int position,
                required String food,
                required double grams,
                Value<int> rowid = const Value.absent(),
              }) => OwnDishFoodsCompanion.insert(
                dishId: dishId,
                position: position,
                food: food,
                grams: grams,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OwnDishFoodsTable, OwnDishFoodRow>(table),
                  $$OwnDishFoodsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({dishId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (dishId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.dishId,
                                referencedTable: $$OwnDishFoodsTableReferences
                                    ._dishIdTable(db),
                                referencedColumn: $$OwnDishFoodsTableReferences
                                    ._dishIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$OwnDishFoodsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OwnDishFoodsTable,
      OwnDishFoodRow,
      $$OwnDishFoodsTableFilterComposer,
      $$OwnDishFoodsTableOrderingComposer,
      $$OwnDishFoodsTableAnnotationComposer,
      $$OwnDishFoodsTableCreateCompanionBuilder,
      $$OwnDishFoodsTableUpdateCompanionBuilder,
      (OwnDishFoodRow, $$OwnDishFoodsTableReferences),
      OwnDishFoodRow,
      PrefetchHooks Function({bool dishId})
    >;
typedef $$ProfilesTableCreateCompanionBuilder =
    ProfilesCompanion Function({
      Value<int> id,
      Value<String?> birthDay,
      Value<String?> gender,
      Value<double?> heightCm,
      Value<double?> neckCm,
      Value<double?> chestCm,
      Value<double?> waistCm,
      Value<double?> hipsCm,
      Value<double?> armCm,
      Value<double?> thighCm,
      Value<double?> bodyFatPercent,
      Value<String?> dailyLife,
      Value<String?> training,
    });
typedef $$ProfilesTableUpdateCompanionBuilder =
    ProfilesCompanion Function({
      Value<int> id,
      Value<String?> birthDay,
      Value<String?> gender,
      Value<double?> heightCm,
      Value<double?> neckCm,
      Value<double?> chestCm,
      Value<double?> waistCm,
      Value<double?> hipsCm,
      Value<double?> armCm,
      Value<double?> thighCm,
      Value<double?> bodyFatPercent,
      Value<String?> dailyLife,
      Value<String?> training,
    });

class $$ProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get birthDay => $composableBuilder(
    column: $table.birthDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get neckCm => $composableBuilder(
    column: $table.neckCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get chestCm => $composableBuilder(
    column: $table.chestCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get waistCm => $composableBuilder(
    column: $table.waistCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get hipsCm => $composableBuilder(
    column: $table.hipsCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get armCm => $composableBuilder(
    column: $table.armCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get thighCm => $composableBuilder(
    column: $table.thighCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bodyFatPercent => $composableBuilder(
    column: $table.bodyFatPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dailyLife => $composableBuilder(
    column: $table.dailyLife,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get training => $composableBuilder(
    column: $table.training,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get birthDay => $composableBuilder(
    column: $table.birthDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get neckCm => $composableBuilder(
    column: $table.neckCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get chestCm => $composableBuilder(
    column: $table.chestCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get waistCm => $composableBuilder(
    column: $table.waistCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get hipsCm => $composableBuilder(
    column: $table.hipsCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get armCm => $composableBuilder(
    column: $table.armCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get thighCm => $composableBuilder(
    column: $table.thighCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bodyFatPercent => $composableBuilder(
    column: $table.bodyFatPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dailyLife => $composableBuilder(
    column: $table.dailyLife,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get training => $composableBuilder(
    column: $table.training,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get birthDay =>
      $composableBuilder(column: $table.birthDay, builder: (column) => column);

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<double> get heightCm =>
      $composableBuilder(column: $table.heightCm, builder: (column) => column);

  GeneratedColumn<double> get neckCm =>
      $composableBuilder(column: $table.neckCm, builder: (column) => column);

  GeneratedColumn<double> get chestCm =>
      $composableBuilder(column: $table.chestCm, builder: (column) => column);

  GeneratedColumn<double> get waistCm =>
      $composableBuilder(column: $table.waistCm, builder: (column) => column);

  GeneratedColumn<double> get hipsCm =>
      $composableBuilder(column: $table.hipsCm, builder: (column) => column);

  GeneratedColumn<double> get armCm =>
      $composableBuilder(column: $table.armCm, builder: (column) => column);

  GeneratedColumn<double> get thighCm =>
      $composableBuilder(column: $table.thighCm, builder: (column) => column);

  GeneratedColumn<double> get bodyFatPercent => $composableBuilder(
    column: $table.bodyFatPercent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dailyLife =>
      $composableBuilder(column: $table.dailyLife, builder: (column) => column);

  GeneratedColumn<String> get training =>
      $composableBuilder(column: $table.training, builder: (column) => column);
}

class $$ProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProfilesTable,
          ProfileRow,
          $$ProfilesTableFilterComposer,
          $$ProfilesTableOrderingComposer,
          $$ProfilesTableAnnotationComposer,
          $$ProfilesTableCreateCompanionBuilder,
          $$ProfilesTableUpdateCompanionBuilder,
          (
            ProfileRow,
            BaseReferences<_$AppDatabase, $ProfilesTable, ProfileRow>,
          ),
          ProfileRow,
          PrefetchHooks Function()
        > {
  $$ProfilesTableTableManager(_$AppDatabase db, $ProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> birthDay = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                Value<double?> heightCm = const Value.absent(),
                Value<double?> neckCm = const Value.absent(),
                Value<double?> chestCm = const Value.absent(),
                Value<double?> waistCm = const Value.absent(),
                Value<double?> hipsCm = const Value.absent(),
                Value<double?> armCm = const Value.absent(),
                Value<double?> thighCm = const Value.absent(),
                Value<double?> bodyFatPercent = const Value.absent(),
                Value<String?> dailyLife = const Value.absent(),
                Value<String?> training = const Value.absent(),
              }) => ProfilesCompanion(
                id: id,
                birthDay: birthDay,
                gender: gender,
                heightCm: heightCm,
                neckCm: neckCm,
                chestCm: chestCm,
                waistCm: waistCm,
                hipsCm: hipsCm,
                armCm: armCm,
                thighCm: thighCm,
                bodyFatPercent: bodyFatPercent,
                dailyLife: dailyLife,
                training: training,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> birthDay = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                Value<double?> heightCm = const Value.absent(),
                Value<double?> neckCm = const Value.absent(),
                Value<double?> chestCm = const Value.absent(),
                Value<double?> waistCm = const Value.absent(),
                Value<double?> hipsCm = const Value.absent(),
                Value<double?> armCm = const Value.absent(),
                Value<double?> thighCm = const Value.absent(),
                Value<double?> bodyFatPercent = const Value.absent(),
                Value<String?> dailyLife = const Value.absent(),
                Value<String?> training = const Value.absent(),
              }) => ProfilesCompanion.insert(
                id: id,
                birthDay: birthDay,
                gender: gender,
                heightCm: heightCm,
                neckCm: neckCm,
                chestCm: chestCm,
                waistCm: waistCm,
                hipsCm: hipsCm,
                armCm: armCm,
                thighCm: thighCm,
                bodyFatPercent: bodyFatPercent,
                dailyLife: dailyLife,
                training: training,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilesTable, ProfileRow>(table),
                  BaseReferences<_$AppDatabase, $ProfilesTable, ProfileRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProfilesTable,
      ProfileRow,
      $$ProfilesTableFilterComposer,
      $$ProfilesTableOrderingComposer,
      $$ProfilesTableAnnotationComposer,
      $$ProfilesTableCreateCompanionBuilder,
      $$ProfilesTableUpdateCompanionBuilder,
      (ProfileRow, BaseReferences<_$AppDatabase, $ProfilesTable, ProfileRow>),
      ProfileRow,
      PrefetchHooks Function()
    >;
typedef $$MeasurementsTableCreateCompanionBuilder =
    MeasurementsCompanion Function({
      required String day,
      Value<double?> neckCm,
      Value<double?> chestCm,
      Value<double?> waistCm,
      Value<double?> hipsCm,
      Value<double?> armCm,
      Value<double?> thighCm,
      Value<double?> bodyFatPercent,
      Value<int> rowid,
    });
typedef $$MeasurementsTableUpdateCompanionBuilder =
    MeasurementsCompanion Function({
      Value<String> day,
      Value<double?> neckCm,
      Value<double?> chestCm,
      Value<double?> waistCm,
      Value<double?> hipsCm,
      Value<double?> armCm,
      Value<double?> thighCm,
      Value<double?> bodyFatPercent,
      Value<int> rowid,
    });

class $$MeasurementsTableFilterComposer
    extends Composer<_$AppDatabase, $MeasurementsTable> {
  $$MeasurementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get neckCm => $composableBuilder(
    column: $table.neckCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get chestCm => $composableBuilder(
    column: $table.chestCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get waistCm => $composableBuilder(
    column: $table.waistCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get hipsCm => $composableBuilder(
    column: $table.hipsCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get armCm => $composableBuilder(
    column: $table.armCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get thighCm => $composableBuilder(
    column: $table.thighCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bodyFatPercent => $composableBuilder(
    column: $table.bodyFatPercent,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MeasurementsTableOrderingComposer
    extends Composer<_$AppDatabase, $MeasurementsTable> {
  $$MeasurementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get neckCm => $composableBuilder(
    column: $table.neckCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get chestCm => $composableBuilder(
    column: $table.chestCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get waistCm => $composableBuilder(
    column: $table.waistCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get hipsCm => $composableBuilder(
    column: $table.hipsCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get armCm => $composableBuilder(
    column: $table.armCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get thighCm => $composableBuilder(
    column: $table.thighCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bodyFatPercent => $composableBuilder(
    column: $table.bodyFatPercent,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MeasurementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MeasurementsTable> {
  $$MeasurementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<double> get neckCm =>
      $composableBuilder(column: $table.neckCm, builder: (column) => column);

  GeneratedColumn<double> get chestCm =>
      $composableBuilder(column: $table.chestCm, builder: (column) => column);

  GeneratedColumn<double> get waistCm =>
      $composableBuilder(column: $table.waistCm, builder: (column) => column);

  GeneratedColumn<double> get hipsCm =>
      $composableBuilder(column: $table.hipsCm, builder: (column) => column);

  GeneratedColumn<double> get armCm =>
      $composableBuilder(column: $table.armCm, builder: (column) => column);

  GeneratedColumn<double> get thighCm =>
      $composableBuilder(column: $table.thighCm, builder: (column) => column);

  GeneratedColumn<double> get bodyFatPercent => $composableBuilder(
    column: $table.bodyFatPercent,
    builder: (column) => column,
  );
}

class $$MeasurementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MeasurementsTable,
          MeasurementRow,
          $$MeasurementsTableFilterComposer,
          $$MeasurementsTableOrderingComposer,
          $$MeasurementsTableAnnotationComposer,
          $$MeasurementsTableCreateCompanionBuilder,
          $$MeasurementsTableUpdateCompanionBuilder,
          (
            MeasurementRow,
            BaseReferences<_$AppDatabase, $MeasurementsTable, MeasurementRow>,
          ),
          MeasurementRow,
          PrefetchHooks Function()
        > {
  $$MeasurementsTableTableManager(_$AppDatabase db, $MeasurementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MeasurementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MeasurementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MeasurementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<double?> neckCm = const Value.absent(),
                Value<double?> chestCm = const Value.absent(),
                Value<double?> waistCm = const Value.absent(),
                Value<double?> hipsCm = const Value.absent(),
                Value<double?> armCm = const Value.absent(),
                Value<double?> thighCm = const Value.absent(),
                Value<double?> bodyFatPercent = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MeasurementsCompanion(
                day: day,
                neckCm: neckCm,
                chestCm: chestCm,
                waistCm: waistCm,
                hipsCm: hipsCm,
                armCm: armCm,
                thighCm: thighCm,
                bodyFatPercent: bodyFatPercent,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                Value<double?> neckCm = const Value.absent(),
                Value<double?> chestCm = const Value.absent(),
                Value<double?> waistCm = const Value.absent(),
                Value<double?> hipsCm = const Value.absent(),
                Value<double?> armCm = const Value.absent(),
                Value<double?> thighCm = const Value.absent(),
                Value<double?> bodyFatPercent = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MeasurementsCompanion.insert(
                day: day,
                neckCm: neckCm,
                chestCm: chestCm,
                waistCm: waistCm,
                hipsCm: hipsCm,
                armCm: armCm,
                thighCm: thighCm,
                bodyFatPercent: bodyFatPercent,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MeasurementsTable, MeasurementRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MeasurementsTable,
                    MeasurementRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MeasurementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MeasurementsTable,
      MeasurementRow,
      $$MeasurementsTableFilterComposer,
      $$MeasurementsTableOrderingComposer,
      $$MeasurementsTableAnnotationComposer,
      $$MeasurementsTableCreateCompanionBuilder,
      $$MeasurementsTableUpdateCompanionBuilder,
      (
        MeasurementRow,
        BaseReferences<_$AppDatabase, $MeasurementsTable, MeasurementRow>,
      ),
      MeasurementRow,
      PrefetchHooks Function()
    >;
typedef $$MealTimesTableCreateCompanionBuilder =
    MealTimesCompanion Function({
      Value<int> id,
      required String kind,
      required int minutes,
    });
typedef $$MealTimesTableUpdateCompanionBuilder =
    MealTimesCompanion Function({
      Value<int> id,
      Value<String> kind,
      Value<int> minutes,
    });

class $$MealTimesTableFilterComposer
    extends Composer<_$AppDatabase, $MealTimesTable> {
  $$MealTimesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MealTimesTableOrderingComposer
    extends Composer<_$AppDatabase, $MealTimesTable> {
  $$MealTimesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MealTimesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MealTimesTable> {
  $$MealTimesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);
}

class $$MealTimesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MealTimesTable,
          MealTimeRow,
          $$MealTimesTableFilterComposer,
          $$MealTimesTableOrderingComposer,
          $$MealTimesTableAnnotationComposer,
          $$MealTimesTableCreateCompanionBuilder,
          $$MealTimesTableUpdateCompanionBuilder,
          (
            MealTimeRow,
            BaseReferences<_$AppDatabase, $MealTimesTable, MealTimeRow>,
          ),
          MealTimeRow,
          PrefetchHooks Function()
        > {
  $$MealTimesTableTableManager(_$AppDatabase db, $MealTimesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MealTimesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MealTimesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MealTimesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> minutes = const Value.absent(),
              }) => MealTimesCompanion(id: id, kind: kind, minutes: minutes),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String kind,
                required int minutes,
              }) => MealTimesCompanion.insert(
                id: id,
                kind: kind,
                minutes: minutes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MealTimesTable, MealTimeRow>(table),
                  BaseReferences<_$AppDatabase, $MealTimesTable, MealTimeRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MealTimesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MealTimesTable,
      MealTimeRow,
      $$MealTimesTableFilterComposer,
      $$MealTimesTableOrderingComposer,
      $$MealTimesTableAnnotationComposer,
      $$MealTimesTableCreateCompanionBuilder,
      $$MealTimesTableUpdateCompanionBuilder,
      (
        MealTimeRow,
        BaseReferences<_$AppDatabase, $MealTimesTable, MealTimeRow>,
      ),
      MealTimeRow,
      PrefetchHooks Function()
    >;
typedef $$ActivitiesTableCreateCompanionBuilder =
    ActivitiesCompanion Function({
      Value<int> id,
      Value<String?> workoutId,
      required String day,
      required String activity,
      Value<String?> name,
      Value<double?> met,
      required int minutes,
      Value<int?> kcal,
    });
typedef $$ActivitiesTableUpdateCompanionBuilder =
    ActivitiesCompanion Function({
      Value<int> id,
      Value<String?> workoutId,
      Value<String> day,
      Value<String> activity,
      Value<String?> name,
      Value<double?> met,
      Value<int> minutes,
      Value<int?> kcal,
    });

final class $$ActivitiesTableReferences
    extends BaseReferences<_$AppDatabase, $ActivitiesTable, ActivityRow> {
  $$ActivitiesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WorkoutsTable _workoutIdTable(_$AppDatabase db) =>
      db.workouts.createAlias('activities__workout_id__workouts__id');

  $$WorkoutsTableProcessedTableManager? get workoutId {
    final $_column = $_itemColumn<String>('workout_id');
    if ($_column == null) return null;
    final manager = $$WorkoutsTableTableManager(
      $_db,
      $_db.workouts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workoutIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ActivitiesTableFilterComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activity => $composableBuilder(
    column: $table.activity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get met => $composableBuilder(
    column: $table.met,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutsTableFilterComposer get workoutId {
    final $$WorkoutsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableFilterComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activity => $composableBuilder(
    column: $table.activity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get met => $composableBuilder(
    column: $table.met,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutsTableOrderingComposer get workoutId {
    final $$WorkoutsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableOrderingComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get activity =>
      $composableBuilder(column: $table.activity, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get met =>
      $composableBuilder(column: $table.met, builder: (column) => column);

  GeneratedColumn<int> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);

  GeneratedColumn<int> get kcal =>
      $composableBuilder(column: $table.kcal, builder: (column) => column);

  $$WorkoutsTableAnnotationComposer get workoutId {
    final $$WorkoutsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workoutId,
      referencedTable: $db.workouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutsTableAnnotationComposer(
            $db: $db,
            $table: $db.workouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActivitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActivitiesTable,
          ActivityRow,
          $$ActivitiesTableFilterComposer,
          $$ActivitiesTableOrderingComposer,
          $$ActivitiesTableAnnotationComposer,
          $$ActivitiesTableCreateCompanionBuilder,
          $$ActivitiesTableUpdateCompanionBuilder,
          (ActivityRow, $$ActivitiesTableReferences),
          ActivityRow,
          PrefetchHooks Function({bool workoutId})
        > {
  $$ActivitiesTableTableManager(_$AppDatabase db, $ActivitiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> workoutId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> activity = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<double?> met = const Value.absent(),
                Value<int> minutes = const Value.absent(),
                Value<int?> kcal = const Value.absent(),
              }) => ActivitiesCompanion(
                id: id,
                workoutId: workoutId,
                day: day,
                activity: activity,
                name: name,
                met: met,
                minutes: minutes,
                kcal: kcal,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> workoutId = const Value.absent(),
                required String day,
                required String activity,
                Value<String?> name = const Value.absent(),
                Value<double?> met = const Value.absent(),
                required int minutes,
                Value<int?> kcal = const Value.absent(),
              }) => ActivitiesCompanion.insert(
                id: id,
                workoutId: workoutId,
                day: day,
                activity: activity,
                name: name,
                met: met,
                minutes: minutes,
                kcal: kcal,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActivitiesTable, ActivityRow>(table),
                  $$ActivitiesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workoutId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workoutId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.workoutId,
                                referencedTable: $$ActivitiesTableReferences
                                    ._workoutIdTable(db),
                                referencedColumn: $$ActivitiesTableReferences
                                    ._workoutIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ActivitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActivitiesTable,
      ActivityRow,
      $$ActivitiesTableFilterComposer,
      $$ActivitiesTableOrderingComposer,
      $$ActivitiesTableAnnotationComposer,
      $$ActivitiesTableCreateCompanionBuilder,
      $$ActivitiesTableUpdateCompanionBuilder,
      (ActivityRow, $$ActivitiesTableReferences),
      ActivityRow,
      PrefetchHooks Function({bool workoutId})
    >;
typedef $$TrainingWeekTableCreateCompanionBuilder =
    TrainingWeekCompanion Function({
      Value<int> id,
      required String activity,
      required double met,
      required int timesPerWeek,
      required int minutes,
    });
typedef $$TrainingWeekTableUpdateCompanionBuilder =
    TrainingWeekCompanion Function({
      Value<int> id,
      Value<String> activity,
      Value<double> met,
      Value<int> timesPerWeek,
      Value<int> minutes,
    });

class $$TrainingWeekTableFilterComposer
    extends Composer<_$AppDatabase, $TrainingWeekTable> {
  $$TrainingWeekTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activity => $composableBuilder(
    column: $table.activity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get met => $composableBuilder(
    column: $table.met,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timesPerWeek => $composableBuilder(
    column: $table.timesPerWeek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TrainingWeekTableOrderingComposer
    extends Composer<_$AppDatabase, $TrainingWeekTable> {
  $$TrainingWeekTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activity => $composableBuilder(
    column: $table.activity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get met => $composableBuilder(
    column: $table.met,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timesPerWeek => $composableBuilder(
    column: $table.timesPerWeek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrainingWeekTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrainingWeekTable> {
  $$TrainingWeekTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get activity =>
      $composableBuilder(column: $table.activity, builder: (column) => column);

  GeneratedColumn<double> get met =>
      $composableBuilder(column: $table.met, builder: (column) => column);

  GeneratedColumn<int> get timesPerWeek => $composableBuilder(
    column: $table.timesPerWeek,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);
}

class $$TrainingWeekTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrainingWeekTable,
          TrainingRow,
          $$TrainingWeekTableFilterComposer,
          $$TrainingWeekTableOrderingComposer,
          $$TrainingWeekTableAnnotationComposer,
          $$TrainingWeekTableCreateCompanionBuilder,
          $$TrainingWeekTableUpdateCompanionBuilder,
          (
            TrainingRow,
            BaseReferences<_$AppDatabase, $TrainingWeekTable, TrainingRow>,
          ),
          TrainingRow,
          PrefetchHooks Function()
        > {
  $$TrainingWeekTableTableManager(_$AppDatabase db, $TrainingWeekTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrainingWeekTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrainingWeekTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrainingWeekTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> activity = const Value.absent(),
                Value<double> met = const Value.absent(),
                Value<int> timesPerWeek = const Value.absent(),
                Value<int> minutes = const Value.absent(),
              }) => TrainingWeekCompanion(
                id: id,
                activity: activity,
                met: met,
                timesPerWeek: timesPerWeek,
                minutes: minutes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String activity,
                required double met,
                required int timesPerWeek,
                required int minutes,
              }) => TrainingWeekCompanion.insert(
                id: id,
                activity: activity,
                met: met,
                timesPerWeek: timesPerWeek,
                minutes: minutes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrainingWeekTable, TrainingRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TrainingWeekTable,
                    TrainingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrainingWeekTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrainingWeekTable,
      TrainingRow,
      $$TrainingWeekTableFilterComposer,
      $$TrainingWeekTableOrderingComposer,
      $$TrainingWeekTableAnnotationComposer,
      $$TrainingWeekTableCreateCompanionBuilder,
      $$TrainingWeekTableUpdateCompanionBuilder,
      (
        TrainingRow,
        BaseReferences<_$AppDatabase, $TrainingWeekTable, TrainingRow>,
      ),
      TrainingRow,
      PrefetchHooks Function()
    >;
typedef $$TrainingGoalsTableCreateCompanionBuilder =
    TrainingGoalsCompanion Function({
      Value<int> id,
      required String week,
      Value<String?> activity,
      Value<int> timesPerWeek,
      Value<int> minutes,
    });
typedef $$TrainingGoalsTableUpdateCompanionBuilder =
    TrainingGoalsCompanion Function({
      Value<int> id,
      Value<String> week,
      Value<String?> activity,
      Value<int> timesPerWeek,
      Value<int> minutes,
    });

class $$TrainingGoalsTableFilterComposer
    extends Composer<_$AppDatabase, $TrainingGoalsTable> {
  $$TrainingGoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get week => $composableBuilder(
    column: $table.week,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activity => $composableBuilder(
    column: $table.activity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timesPerWeek => $composableBuilder(
    column: $table.timesPerWeek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TrainingGoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $TrainingGoalsTable> {
  $$TrainingGoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get week => $composableBuilder(
    column: $table.week,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activity => $composableBuilder(
    column: $table.activity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timesPerWeek => $composableBuilder(
    column: $table.timesPerWeek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrainingGoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrainingGoalsTable> {
  $$TrainingGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get week =>
      $composableBuilder(column: $table.week, builder: (column) => column);

  GeneratedColumn<String> get activity =>
      $composableBuilder(column: $table.activity, builder: (column) => column);

  GeneratedColumn<int> get timesPerWeek => $composableBuilder(
    column: $table.timesPerWeek,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);
}

class $$TrainingGoalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrainingGoalsTable,
          TrainingGoalRow,
          $$TrainingGoalsTableFilterComposer,
          $$TrainingGoalsTableOrderingComposer,
          $$TrainingGoalsTableAnnotationComposer,
          $$TrainingGoalsTableCreateCompanionBuilder,
          $$TrainingGoalsTableUpdateCompanionBuilder,
          (
            TrainingGoalRow,
            BaseReferences<_$AppDatabase, $TrainingGoalsTable, TrainingGoalRow>,
          ),
          TrainingGoalRow,
          PrefetchHooks Function()
        > {
  $$TrainingGoalsTableTableManager(_$AppDatabase db, $TrainingGoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrainingGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrainingGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrainingGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> week = const Value.absent(),
                Value<String?> activity = const Value.absent(),
                Value<int> timesPerWeek = const Value.absent(),
                Value<int> minutes = const Value.absent(),
              }) => TrainingGoalsCompanion(
                id: id,
                week: week,
                activity: activity,
                timesPerWeek: timesPerWeek,
                minutes: minutes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String week,
                Value<String?> activity = const Value.absent(),
                Value<int> timesPerWeek = const Value.absent(),
                Value<int> minutes = const Value.absent(),
              }) => TrainingGoalsCompanion.insert(
                id: id,
                week: week,
                activity: activity,
                timesPerWeek: timesPerWeek,
                minutes: minutes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrainingGoalsTable, TrainingGoalRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TrainingGoalsTable,
                    TrainingGoalRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrainingGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrainingGoalsTable,
      TrainingGoalRow,
      $$TrainingGoalsTableFilterComposer,
      $$TrainingGoalsTableOrderingComposer,
      $$TrainingGoalsTableAnnotationComposer,
      $$TrainingGoalsTableCreateCompanionBuilder,
      $$TrainingGoalsTableUpdateCompanionBuilder,
      (
        TrainingGoalRow,
        BaseReferences<_$AppDatabase, $TrainingGoalsTable, TrainingGoalRow>,
      ),
      TrainingGoalRow,
      PrefetchHooks Function()
    >;
typedef $$WeeksOffTableCreateCompanionBuilder =
    WeeksOffCompanion Function({required String week, Value<int> rowid});
typedef $$WeeksOffTableUpdateCompanionBuilder =
    WeeksOffCompanion Function({Value<String> week, Value<int> rowid});

class $$WeeksOffTableFilterComposer
    extends Composer<_$AppDatabase, $WeeksOffTable> {
  $$WeeksOffTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get week => $composableBuilder(
    column: $table.week,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WeeksOffTableOrderingComposer
    extends Composer<_$AppDatabase, $WeeksOffTable> {
  $$WeeksOffTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get week => $composableBuilder(
    column: $table.week,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WeeksOffTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeeksOffTable> {
  $$WeeksOffTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get week =>
      $composableBuilder(column: $table.week, builder: (column) => column);
}

class $$WeeksOffTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeeksOffTable,
          WeekOffRow,
          $$WeeksOffTableFilterComposer,
          $$WeeksOffTableOrderingComposer,
          $$WeeksOffTableAnnotationComposer,
          $$WeeksOffTableCreateCompanionBuilder,
          $$WeeksOffTableUpdateCompanionBuilder,
          (
            WeekOffRow,
            BaseReferences<_$AppDatabase, $WeeksOffTable, WeekOffRow>,
          ),
          WeekOffRow,
          PrefetchHooks Function()
        > {
  $$WeeksOffTableTableManager(_$AppDatabase db, $WeeksOffTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeeksOffTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeeksOffTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeeksOffTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> week = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WeeksOffCompanion(week: week, rowid: rowid),
          createCompanionCallback:
              ({
                required String week,
                Value<int> rowid = const Value.absent(),
              }) => WeeksOffCompanion.insert(week: week, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WeeksOffTable, WeekOffRow>(table),
                  BaseReferences<_$AppDatabase, $WeeksOffTable, WeekOffRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WeeksOffTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeeksOffTable,
      WeekOffRow,
      $$WeeksOffTableFilterComposer,
      $$WeeksOffTableOrderingComposer,
      $$WeeksOffTableAnnotationComposer,
      $$WeeksOffTableCreateCompanionBuilder,
      $$WeeksOffTableUpdateCompanionBuilder,
      (WeekOffRow, BaseReferences<_$AppDatabase, $WeeksOffTable, WeekOffRow>),
      WeekOffRow,
      PrefetchHooks Function()
    >;
typedef $$StepsTableCreateCompanionBuilder =
    StepsCompanion Function({
      required String day,
      required int steps,
      Value<int> rowid,
    });
typedef $$StepsTableUpdateCompanionBuilder =
    StepsCompanion Function({
      Value<String> day,
      Value<int> steps,
      Value<int> rowid,
    });

class $$StepsTableFilterComposer extends Composer<_$AppDatabase, $StepsTable> {
  $$StepsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StepsTableOrderingComposer
    extends Composer<_$AppDatabase, $StepsTable> {
  $$StepsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StepsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StepsTable> {
  $$StepsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get steps =>
      $composableBuilder(column: $table.steps, builder: (column) => column);
}

class $$StepsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StepsTable,
          StepsRow,
          $$StepsTableFilterComposer,
          $$StepsTableOrderingComposer,
          $$StepsTableAnnotationComposer,
          $$StepsTableCreateCompanionBuilder,
          $$StepsTableUpdateCompanionBuilder,
          (StepsRow, BaseReferences<_$AppDatabase, $StepsTable, StepsRow>),
          StepsRow,
          PrefetchHooks Function()
        > {
  $$StepsTableTableManager(_$AppDatabase db, $StepsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StepsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StepsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StepsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<int> steps = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StepsCompanion(day: day, steps: steps, rowid: rowid),
          createCompanionCallback:
              ({
                required String day,
                required int steps,
                Value<int> rowid = const Value.absent(),
              }) => StepsCompanion.insert(day: day, steps: steps, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StepsTable, StepsRow>(table),
                  BaseReferences<_$AppDatabase, $StepsTable, StepsRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StepsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StepsTable,
      StepsRow,
      $$StepsTableFilterComposer,
      $$StepsTableOrderingComposer,
      $$StepsTableAnnotationComposer,
      $$StepsTableCreateCompanionBuilder,
      $$StepsTableUpdateCompanionBuilder,
      (StepsRow, BaseReferences<_$AppDatabase, $StepsTable, StepsRow>),
      StepsRow,
      PrefetchHooks Function()
    >;
typedef $$HealthActivitiesTableCreateCompanionBuilder =
    HealthActivitiesCompanion Function({
      required String id,
      required String day,
      required String activity,
      Value<String?> name,
      required int minutes,
      Value<int?> kcal,
      required bool includesRest,
      Value<int?> steps,
      required String app,
      Value<bool> hidden,
      Value<int> rowid,
    });
typedef $$HealthActivitiesTableUpdateCompanionBuilder =
    HealthActivitiesCompanion Function({
      Value<String> id,
      Value<String> day,
      Value<String> activity,
      Value<String?> name,
      Value<int> minutes,
      Value<int?> kcal,
      Value<bool> includesRest,
      Value<int?> steps,
      Value<String> app,
      Value<bool> hidden,
      Value<int> rowid,
    });

class $$HealthActivitiesTableFilterComposer
    extends Composer<_$AppDatabase, $HealthActivitiesTable> {
  $$HealthActivitiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activity => $composableBuilder(
    column: $table.activity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get includesRest => $composableBuilder(
    column: $table.includesRest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get app => $composableBuilder(
    column: $table.app,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HealthActivitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $HealthActivitiesTable> {
  $$HealthActivitiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activity => $composableBuilder(
    column: $table.activity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get includesRest => $composableBuilder(
    column: $table.includesRest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get app => $composableBuilder(
    column: $table.app,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HealthActivitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HealthActivitiesTable> {
  $$HealthActivitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get activity =>
      $composableBuilder(column: $table.activity, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);

  GeneratedColumn<int> get kcal =>
      $composableBuilder(column: $table.kcal, builder: (column) => column);

  GeneratedColumn<bool> get includesRest => $composableBuilder(
    column: $table.includesRest,
    builder: (column) => column,
  );

  GeneratedColumn<int> get steps =>
      $composableBuilder(column: $table.steps, builder: (column) => column);

  GeneratedColumn<String> get app =>
      $composableBuilder(column: $table.app, builder: (column) => column);

  GeneratedColumn<bool> get hidden =>
      $composableBuilder(column: $table.hidden, builder: (column) => column);
}

class $$HealthActivitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HealthActivitiesTable,
          HealthActivityRow,
          $$HealthActivitiesTableFilterComposer,
          $$HealthActivitiesTableOrderingComposer,
          $$HealthActivitiesTableAnnotationComposer,
          $$HealthActivitiesTableCreateCompanionBuilder,
          $$HealthActivitiesTableUpdateCompanionBuilder,
          (
            HealthActivityRow,
            BaseReferences<
              _$AppDatabase,
              $HealthActivitiesTable,
              HealthActivityRow
            >,
          ),
          HealthActivityRow,
          PrefetchHooks Function()
        > {
  $$HealthActivitiesTableTableManager(
    _$AppDatabase db,
    $HealthActivitiesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HealthActivitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HealthActivitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HealthActivitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> activity = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<int> minutes = const Value.absent(),
                Value<int?> kcal = const Value.absent(),
                Value<bool> includesRest = const Value.absent(),
                Value<int?> steps = const Value.absent(),
                Value<String> app = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthActivitiesCompanion(
                id: id,
                day: day,
                activity: activity,
                name: name,
                minutes: minutes,
                kcal: kcal,
                includesRest: includesRest,
                steps: steps,
                app: app,
                hidden: hidden,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String day,
                required String activity,
                Value<String?> name = const Value.absent(),
                required int minutes,
                Value<int?> kcal = const Value.absent(),
                required bool includesRest,
                Value<int?> steps = const Value.absent(),
                required String app,
                Value<bool> hidden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthActivitiesCompanion.insert(
                id: id,
                day: day,
                activity: activity,
                name: name,
                minutes: minutes,
                kcal: kcal,
                includesRest: includesRest,
                steps: steps,
                app: app,
                hidden: hidden,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HealthActivitiesTable, HealthActivityRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HealthActivitiesTable,
                    HealthActivityRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HealthActivitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HealthActivitiesTable,
      HealthActivityRow,
      $$HealthActivitiesTableFilterComposer,
      $$HealthActivitiesTableOrderingComposer,
      $$HealthActivitiesTableAnnotationComposer,
      $$HealthActivitiesTableCreateCompanionBuilder,
      $$HealthActivitiesTableUpdateCompanionBuilder,
      (
        HealthActivityRow,
        BaseReferences<
          _$AppDatabase,
          $HealthActivitiesTable,
          HealthActivityRow
        >,
      ),
      HealthActivityRow,
      PrefetchHooks Function()
    >;
typedef $$DeletedScaleDaysTableCreateCompanionBuilder =
    DeletedScaleDaysCompanion Function({
      required String day,
      required String kind,
      Value<int> rowid,
    });
typedef $$DeletedScaleDaysTableUpdateCompanionBuilder =
    DeletedScaleDaysCompanion Function({
      Value<String> day,
      Value<String> kind,
      Value<int> rowid,
    });

class $$DeletedScaleDaysTableFilterComposer
    extends Composer<_$AppDatabase, $DeletedScaleDaysTable> {
  $$DeletedScaleDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DeletedScaleDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $DeletedScaleDaysTable> {
  $$DeletedScaleDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DeletedScaleDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeletedScaleDaysTable> {
  $$DeletedScaleDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);
}

class $$DeletedScaleDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeletedScaleDaysTable,
          DeletedScaleDayRow,
          $$DeletedScaleDaysTableFilterComposer,
          $$DeletedScaleDaysTableOrderingComposer,
          $$DeletedScaleDaysTableAnnotationComposer,
          $$DeletedScaleDaysTableCreateCompanionBuilder,
          $$DeletedScaleDaysTableUpdateCompanionBuilder,
          (
            DeletedScaleDayRow,
            BaseReferences<
              _$AppDatabase,
              $DeletedScaleDaysTable,
              DeletedScaleDayRow
            >,
          ),
          DeletedScaleDayRow,
          PrefetchHooks Function()
        > {
  $$DeletedScaleDaysTableTableManager(
    _$AppDatabase db,
    $DeletedScaleDaysTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeletedScaleDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeletedScaleDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeletedScaleDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) =>
                  DeletedScaleDaysCompanion(day: day, kind: kind, rowid: rowid),
          createCompanionCallback:
              ({
                required String day,
                required String kind,
                Value<int> rowid = const Value.absent(),
              }) => DeletedScaleDaysCompanion.insert(
                day: day,
                kind: kind,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeletedScaleDaysTable, DeletedScaleDayRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $DeletedScaleDaysTable,
                    DeletedScaleDayRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DeletedScaleDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeletedScaleDaysTable,
      DeletedScaleDayRow,
      $$DeletedScaleDaysTableFilterComposer,
      $$DeletedScaleDaysTableOrderingComposer,
      $$DeletedScaleDaysTableAnnotationComposer,
      $$DeletedScaleDaysTableCreateCompanionBuilder,
      $$DeletedScaleDaysTableUpdateCompanionBuilder,
      (
        DeletedScaleDayRow,
        BaseReferences<
          _$AppDatabase,
          $DeletedScaleDaysTable,
          DeletedScaleDayRow
        >,
      ),
      DeletedScaleDayRow,
      PrefetchHooks Function()
    >;
typedef $$SharedRecordsTableCreateCompanionBuilder =
    SharedRecordsCompanion Function({
      required String kind,
      required String item,
      required String recordId,
      required String content,
      Value<int> rowid,
    });
typedef $$SharedRecordsTableUpdateCompanionBuilder =
    SharedRecordsCompanion Function({
      Value<String> kind,
      Value<String> item,
      Value<String> recordId,
      Value<String> content,
      Value<int> rowid,
    });

class $$SharedRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $SharedRecordsTable> {
  $$SharedRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SharedRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $SharedRecordsTable> {
  $$SharedRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SharedRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SharedRecordsTable> {
  $$SharedRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get item =>
      $composableBuilder(column: $table.item, builder: (column) => column);

  GeneratedColumn<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);
}

class $$SharedRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SharedRecordsTable,
          SharedRecordRow,
          $$SharedRecordsTableFilterComposer,
          $$SharedRecordsTableOrderingComposer,
          $$SharedRecordsTableAnnotationComposer,
          $$SharedRecordsTableCreateCompanionBuilder,
          $$SharedRecordsTableUpdateCompanionBuilder,
          (
            SharedRecordRow,
            BaseReferences<_$AppDatabase, $SharedRecordsTable, SharedRecordRow>,
          ),
          SharedRecordRow,
          PrefetchHooks Function()
        > {
  $$SharedRecordsTableTableManager(_$AppDatabase db, $SharedRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SharedRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SharedRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SharedRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kind = const Value.absent(),
                Value<String> item = const Value.absent(),
                Value<String> recordId = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SharedRecordsCompanion(
                kind: kind,
                item: item,
                recordId: recordId,
                content: content,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kind,
                required String item,
                required String recordId,
                required String content,
                Value<int> rowid = const Value.absent(),
              }) => SharedRecordsCompanion.insert(
                kind: kind,
                item: item,
                recordId: recordId,
                content: content,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SharedRecordsTable, SharedRecordRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SharedRecordsTable,
                    SharedRecordRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SharedRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SharedRecordsTable,
      SharedRecordRow,
      $$SharedRecordsTableFilterComposer,
      $$SharedRecordsTableOrderingComposer,
      $$SharedRecordsTableAnnotationComposer,
      $$SharedRecordsTableCreateCompanionBuilder,
      $$SharedRecordsTableUpdateCompanionBuilder,
      (
        SharedRecordRow,
        BaseReferences<_$AppDatabase, $SharedRecordsTable, SharedRecordRow>,
      ),
      SharedRecordRow,
      PrefetchHooks Function()
    >;
typedef $$ExerciseOptionsTableCreateCompanionBuilder =
    ExerciseOptionsCompanion Function({
      required String name,
      Value<int?> restSeconds,
      Value<double?> weightStepKg,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$ExerciseOptionsTableUpdateCompanionBuilder =
    ExerciseOptionsCompanion Function({
      Value<String> name,
      Value<int?> restSeconds,
      Value<double?> weightStepKg,
      Value<String?> note,
      Value<int> rowid,
    });

class $$ExerciseOptionsTableFilterComposer
    extends Composer<_$AppDatabase, $ExerciseOptionsTable> {
  $$ExerciseOptionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightStepKg => $composableBuilder(
    column: $table.weightStepKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExerciseOptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExerciseOptionsTable> {
  $$ExerciseOptionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightStepKg => $composableBuilder(
    column: $table.weightStepKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExerciseOptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExerciseOptionsTable> {
  $$ExerciseOptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<double> get weightStepKg => $composableBuilder(
    column: $table.weightStepKg,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$ExerciseOptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExerciseOptionsTable,
          ExerciseOptionsRow,
          $$ExerciseOptionsTableFilterComposer,
          $$ExerciseOptionsTableOrderingComposer,
          $$ExerciseOptionsTableAnnotationComposer,
          $$ExerciseOptionsTableCreateCompanionBuilder,
          $$ExerciseOptionsTableUpdateCompanionBuilder,
          (
            ExerciseOptionsRow,
            BaseReferences<
              _$AppDatabase,
              $ExerciseOptionsTable,
              ExerciseOptionsRow
            >,
          ),
          ExerciseOptionsRow,
          PrefetchHooks Function()
        > {
  $$ExerciseOptionsTableTableManager(
    _$AppDatabase db,
    $ExerciseOptionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExerciseOptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExerciseOptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExerciseOptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> name = const Value.absent(),
                Value<int?> restSeconds = const Value.absent(),
                Value<double?> weightStepKg = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExerciseOptionsCompanion(
                name: name,
                restSeconds: restSeconds,
                weightStepKg: weightStepKg,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String name,
                Value<int?> restSeconds = const Value.absent(),
                Value<double?> weightStepKg = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExerciseOptionsCompanion.insert(
                name: name,
                restSeconds: restSeconds,
                weightStepKg: weightStepKg,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExerciseOptionsTable, ExerciseOptionsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ExerciseOptionsTable,
                    ExerciseOptionsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExerciseOptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExerciseOptionsTable,
      ExerciseOptionsRow,
      $$ExerciseOptionsTableFilterComposer,
      $$ExerciseOptionsTableOrderingComposer,
      $$ExerciseOptionsTableAnnotationComposer,
      $$ExerciseOptionsTableCreateCompanionBuilder,
      $$ExerciseOptionsTableUpdateCompanionBuilder,
      (
        ExerciseOptionsRow,
        BaseReferences<
          _$AppDatabase,
          $ExerciseOptionsTable,
          ExerciseOptionsRow
        >,
      ),
      ExerciseOptionsRow,
      PrefetchHooks Function()
    >;
typedef $$PlannedWorkoutsTableCreateCompanionBuilder =
    PlannedWorkoutsCompanion Function({
      required bool rotation,
      required int position,
      required String templateId,
      Value<int> rowid,
    });
typedef $$PlannedWorkoutsTableUpdateCompanionBuilder =
    PlannedWorkoutsCompanion Function({
      Value<bool> rotation,
      Value<int> position,
      Value<String> templateId,
      Value<int> rowid,
    });

class $$PlannedWorkoutsTableFilterComposer
    extends Composer<_$AppDatabase, $PlannedWorkoutsTable> {
  $$PlannedWorkoutsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get rotation => $composableBuilder(
    column: $table.rotation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlannedWorkoutsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlannedWorkoutsTable> {
  $$PlannedWorkoutsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get rotation => $composableBuilder(
    column: $table.rotation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlannedWorkoutsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlannedWorkoutsTable> {
  $$PlannedWorkoutsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get rotation =>
      $composableBuilder(column: $table.rotation, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => column,
  );
}

class $$PlannedWorkoutsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlannedWorkoutsTable,
          PlannedWorkoutRow,
          $$PlannedWorkoutsTableFilterComposer,
          $$PlannedWorkoutsTableOrderingComposer,
          $$PlannedWorkoutsTableAnnotationComposer,
          $$PlannedWorkoutsTableCreateCompanionBuilder,
          $$PlannedWorkoutsTableUpdateCompanionBuilder,
          (
            PlannedWorkoutRow,
            BaseReferences<
              _$AppDatabase,
              $PlannedWorkoutsTable,
              PlannedWorkoutRow
            >,
          ),
          PlannedWorkoutRow,
          PrefetchHooks Function()
        > {
  $$PlannedWorkoutsTableTableManager(
    _$AppDatabase db,
    $PlannedWorkoutsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlannedWorkoutsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlannedWorkoutsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlannedWorkoutsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<bool> rotation = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> templateId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlannedWorkoutsCompanion(
                rotation: rotation,
                position: position,
                templateId: templateId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required bool rotation,
                required int position,
                required String templateId,
                Value<int> rowid = const Value.absent(),
              }) => PlannedWorkoutsCompanion.insert(
                rotation: rotation,
                position: position,
                templateId: templateId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlannedWorkoutsTable, PlannedWorkoutRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PlannedWorkoutsTable,
                    PlannedWorkoutRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlannedWorkoutsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlannedWorkoutsTable,
      PlannedWorkoutRow,
      $$PlannedWorkoutsTableFilterComposer,
      $$PlannedWorkoutsTableOrderingComposer,
      $$PlannedWorkoutsTableAnnotationComposer,
      $$PlannedWorkoutsTableCreateCompanionBuilder,
      $$PlannedWorkoutsTableUpdateCompanionBuilder,
      (
        PlannedWorkoutRow,
        BaseReferences<_$AppDatabase, $PlannedWorkoutsTable, PlannedWorkoutRow>,
      ),
      PlannedWorkoutRow,
      PrefetchHooks Function()
    >;
typedef $$PreviousDataTableCreateCompanionBuilder =
    PreviousDataCompanion Function({
      Value<int> id,
      required DateTime savedAt,
      required String content,
    });
typedef $$PreviousDataTableUpdateCompanionBuilder =
    PreviousDataCompanion Function({
      Value<int> id,
      Value<DateTime> savedAt,
      Value<String> content,
    });

class $$PreviousDataTableFilterComposer
    extends Composer<_$AppDatabase, $PreviousDataTable> {
  $$PreviousDataTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PreviousDataTableOrderingComposer
    extends Composer<_$AppDatabase, $PreviousDataTable> {
  $$PreviousDataTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PreviousDataTableAnnotationComposer
    extends Composer<_$AppDatabase, $PreviousDataTable> {
  $$PreviousDataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);
}

class $$PreviousDataTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PreviousDataTable,
          PreviousDataRow,
          $$PreviousDataTableFilterComposer,
          $$PreviousDataTableOrderingComposer,
          $$PreviousDataTableAnnotationComposer,
          $$PreviousDataTableCreateCompanionBuilder,
          $$PreviousDataTableUpdateCompanionBuilder,
          (
            PreviousDataRow,
            BaseReferences<_$AppDatabase, $PreviousDataTable, PreviousDataRow>,
          ),
          PreviousDataRow,
          PrefetchHooks Function()
        > {
  $$PreviousDataTableTableManager(_$AppDatabase db, $PreviousDataTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PreviousDataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PreviousDataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PreviousDataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> savedAt = const Value.absent(),
                Value<String> content = const Value.absent(),
              }) => PreviousDataCompanion(
                id: id,
                savedAt: savedAt,
                content: content,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime savedAt,
                required String content,
              }) => PreviousDataCompanion.insert(
                id: id,
                savedAt: savedAt,
                content: content,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PreviousDataTable, PreviousDataRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PreviousDataTable,
                    PreviousDataRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PreviousDataTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PreviousDataTable,
      PreviousDataRow,
      $$PreviousDataTableFilterComposer,
      $$PreviousDataTableOrderingComposer,
      $$PreviousDataTableAnnotationComposer,
      $$PreviousDataTableCreateCompanionBuilder,
      $$PreviousDataTableUpdateCompanionBuilder,
      (
        PreviousDataRow,
        BaseReferences<_$AppDatabase, $PreviousDataTable, PreviousDataRow>,
      ),
      PreviousDataRow,
      PrefetchHooks Function()
    >;
typedef $$BackupStateTableCreateCompanionBuilder =
    BackupStateCompanion Function({
      Value<int> id,
      Value<DateTime?> savedAt,
      Value<String?> content,
      Value<String?> folder,
      Value<String?> folderName,
      Value<String?> tag,
      Value<DateTime?> folderSavedAt,
      Value<String?> folderContent,
      Value<bool> failed,
      Value<bool> reminds,
      Value<DateTime?> remindedAt,
    });
typedef $$BackupStateTableUpdateCompanionBuilder =
    BackupStateCompanion Function({
      Value<int> id,
      Value<DateTime?> savedAt,
      Value<String?> content,
      Value<String?> folder,
      Value<String?> folderName,
      Value<String?> tag,
      Value<DateTime?> folderSavedAt,
      Value<String?> folderContent,
      Value<bool> failed,
      Value<bool> reminds,
      Value<DateTime?> remindedAt,
    });

class $$BackupStateTableFilterComposer
    extends Composer<_$AppDatabase, $BackupStateTable> {
  $$BackupStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folder => $composableBuilder(
    column: $table.folder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folderName => $composableBuilder(
    column: $table.folderName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get folderSavedAt => $composableBuilder(
    column: $table.folderSavedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folderContent => $composableBuilder(
    column: $table.folderContent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get failed => $composableBuilder(
    column: $table.failed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reminds => $composableBuilder(
    column: $table.reminds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get remindedAt => $composableBuilder(
    column: $table.remindedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BackupStateTableOrderingComposer
    extends Composer<_$AppDatabase, $BackupStateTable> {
  $$BackupStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folder => $composableBuilder(
    column: $table.folder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folderName => $composableBuilder(
    column: $table.folderName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get folderSavedAt => $composableBuilder(
    column: $table.folderSavedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folderContent => $composableBuilder(
    column: $table.folderContent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get failed => $composableBuilder(
    column: $table.failed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reminds => $composableBuilder(
    column: $table.reminds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get remindedAt => $composableBuilder(
    column: $table.remindedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BackupStateTableAnnotationComposer
    extends Composer<_$AppDatabase, $BackupStateTable> {
  $$BackupStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get folder =>
      $composableBuilder(column: $table.folder, builder: (column) => column);

  GeneratedColumn<String> get folderName => $composableBuilder(
    column: $table.folderName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tag =>
      $composableBuilder(column: $table.tag, builder: (column) => column);

  GeneratedColumn<DateTime> get folderSavedAt => $composableBuilder(
    column: $table.folderSavedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get folderContent => $composableBuilder(
    column: $table.folderContent,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get failed =>
      $composableBuilder(column: $table.failed, builder: (column) => column);

  GeneratedColumn<bool> get reminds =>
      $composableBuilder(column: $table.reminds, builder: (column) => column);

  GeneratedColumn<DateTime> get remindedAt => $composableBuilder(
    column: $table.remindedAt,
    builder: (column) => column,
  );
}

class $$BackupStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BackupStateTable,
          BackupStateRow,
          $$BackupStateTableFilterComposer,
          $$BackupStateTableOrderingComposer,
          $$BackupStateTableAnnotationComposer,
          $$BackupStateTableCreateCompanionBuilder,
          $$BackupStateTableUpdateCompanionBuilder,
          (
            BackupStateRow,
            BaseReferences<_$AppDatabase, $BackupStateTable, BackupStateRow>,
          ),
          BackupStateRow,
          PrefetchHooks Function()
        > {
  $$BackupStateTableTableManager(_$AppDatabase db, $BackupStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BackupStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BackupStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BackupStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime?> savedAt = const Value.absent(),
                Value<String?> content = const Value.absent(),
                Value<String?> folder = const Value.absent(),
                Value<String?> folderName = const Value.absent(),
                Value<String?> tag = const Value.absent(),
                Value<DateTime?> folderSavedAt = const Value.absent(),
                Value<String?> folderContent = const Value.absent(),
                Value<bool> failed = const Value.absent(),
                Value<bool> reminds = const Value.absent(),
                Value<DateTime?> remindedAt = const Value.absent(),
              }) => BackupStateCompanion(
                id: id,
                savedAt: savedAt,
                content: content,
                folder: folder,
                folderName: folderName,
                tag: tag,
                folderSavedAt: folderSavedAt,
                folderContent: folderContent,
                failed: failed,
                reminds: reminds,
                remindedAt: remindedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime?> savedAt = const Value.absent(),
                Value<String?> content = const Value.absent(),
                Value<String?> folder = const Value.absent(),
                Value<String?> folderName = const Value.absent(),
                Value<String?> tag = const Value.absent(),
                Value<DateTime?> folderSavedAt = const Value.absent(),
                Value<String?> folderContent = const Value.absent(),
                Value<bool> failed = const Value.absent(),
                Value<bool> reminds = const Value.absent(),
                Value<DateTime?> remindedAt = const Value.absent(),
              }) => BackupStateCompanion.insert(
                id: id,
                savedAt: savedAt,
                content: content,
                folder: folder,
                folderName: folderName,
                tag: tag,
                folderSavedAt: folderSavedAt,
                folderContent: folderContent,
                failed: failed,
                reminds: reminds,
                remindedAt: remindedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BackupStateTable, BackupStateRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $BackupStateTable,
                    BackupStateRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BackupStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BackupStateTable,
      BackupStateRow,
      $$BackupStateTableFilterComposer,
      $$BackupStateTableOrderingComposer,
      $$BackupStateTableAnnotationComposer,
      $$BackupStateTableCreateCompanionBuilder,
      $$BackupStateTableUpdateCompanionBuilder,
      (
        BackupStateRow,
        BaseReferences<_$AppDatabase, $BackupStateTable, BackupStateRow>,
      ),
      BackupStateRow,
      PrefetchHooks Function()
    >;
typedef $$FavoriteExercisesTableCreateCompanionBuilder =
    FavoriteExercisesCompanion Function({
      required String exerciseId,
      Value<int> rowid,
    });
typedef $$FavoriteExercisesTableUpdateCompanionBuilder =
    FavoriteExercisesCompanion Function({
      Value<String> exerciseId,
      Value<int> rowid,
    });

class $$FavoriteExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $FavoriteExercisesTable> {
  $$FavoriteExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FavoriteExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $FavoriteExercisesTable> {
  $$FavoriteExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FavoriteExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FavoriteExercisesTable> {
  $$FavoriteExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );
}

class $$FavoriteExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FavoriteExercisesTable,
          FavoriteRow,
          $$FavoriteExercisesTableFilterComposer,
          $$FavoriteExercisesTableOrderingComposer,
          $$FavoriteExercisesTableAnnotationComposer,
          $$FavoriteExercisesTableCreateCompanionBuilder,
          $$FavoriteExercisesTableUpdateCompanionBuilder,
          (
            FavoriteRow,
            BaseReferences<_$AppDatabase, $FavoriteExercisesTable, FavoriteRow>,
          ),
          FavoriteRow,
          PrefetchHooks Function()
        > {
  $$FavoriteExercisesTableTableManager(
    _$AppDatabase db,
    $FavoriteExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavoriteExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavoriteExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavoriteExercisesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> exerciseId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavoriteExercisesCompanion(
                exerciseId: exerciseId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String exerciseId,
                Value<int> rowid = const Value.absent(),
              }) => FavoriteExercisesCompanion.insert(
                exerciseId: exerciseId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FavoriteExercisesTable, FavoriteRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FavoriteExercisesTable,
                    FavoriteRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FavoriteExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FavoriteExercisesTable,
      FavoriteRow,
      $$FavoriteExercisesTableFilterComposer,
      $$FavoriteExercisesTableOrderingComposer,
      $$FavoriteExercisesTableAnnotationComposer,
      $$FavoriteExercisesTableCreateCompanionBuilder,
      $$FavoriteExercisesTableUpdateCompanionBuilder,
      (
        FavoriteRow,
        BaseReferences<_$AppDatabase, $FavoriteExercisesTable, FavoriteRow>,
      ),
      FavoriteRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$WeightsTableTableManager get weights =>
      $$WeightsTableTableManager(_db, _db.weights);
  $$TemplatesTableTableManager get templates =>
      $$TemplatesTableTableManager(_db, _db.templates);
  $$TemplateExercisesTableTableManager get templateExercises =>
      $$TemplateExercisesTableTableManager(_db, _db.templateExercises);
  $$WorkoutsTableTableManager get workouts =>
      $$WorkoutsTableTableManager(_db, _db.workouts);
  $$WorkoutExercisesTableTableManager get workoutExercises =>
      $$WorkoutExercisesTableTableManager(_db, _db.workoutExercises);
  $$WorkoutSetsTableTableManager get workoutSets =>
      $$WorkoutSetsTableTableManager(_db, _db.workoutSets);
  $$CustomExercisesTableTableManager get customExercises =>
      $$CustomExercisesTableTableManager(_db, _db.customExercises);
  $$CaloriesTableTableManager get calories =>
      $$CaloriesTableTableManager(_db, _db.calories);
  $$FoodEntriesTableTableManager get foodEntries =>
      $$FoodEntriesTableTableManager(_db, _db.foodEntries);
  $$FoodProductsTableTableManager get foodProducts =>
      $$FoodProductsTableTableManager(_db, _db.foodProducts);
  $$HiddenDishesTableTableManager get hiddenDishes =>
      $$HiddenDishesTableTableManager(_db, _db.hiddenDishes);
  $$OwnDishesTableTableManager get ownDishes =>
      $$OwnDishesTableTableManager(_db, _db.ownDishes);
  $$OwnDishFoodsTableTableManager get ownDishFoods =>
      $$OwnDishFoodsTableTableManager(_db, _db.ownDishFoods);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
  $$MeasurementsTableTableManager get measurements =>
      $$MeasurementsTableTableManager(_db, _db.measurements);
  $$MealTimesTableTableManager get mealTimes =>
      $$MealTimesTableTableManager(_db, _db.mealTimes);
  $$ActivitiesTableTableManager get activities =>
      $$ActivitiesTableTableManager(_db, _db.activities);
  $$TrainingWeekTableTableManager get trainingWeek =>
      $$TrainingWeekTableTableManager(_db, _db.trainingWeek);
  $$TrainingGoalsTableTableManager get trainingGoals =>
      $$TrainingGoalsTableTableManager(_db, _db.trainingGoals);
  $$WeeksOffTableTableManager get weeksOff =>
      $$WeeksOffTableTableManager(_db, _db.weeksOff);
  $$StepsTableTableManager get steps =>
      $$StepsTableTableManager(_db, _db.steps);
  $$HealthActivitiesTableTableManager get healthActivities =>
      $$HealthActivitiesTableTableManager(_db, _db.healthActivities);
  $$DeletedScaleDaysTableTableManager get deletedScaleDays =>
      $$DeletedScaleDaysTableTableManager(_db, _db.deletedScaleDays);
  $$SharedRecordsTableTableManager get sharedRecords =>
      $$SharedRecordsTableTableManager(_db, _db.sharedRecords);
  $$ExerciseOptionsTableTableManager get exerciseOptions =>
      $$ExerciseOptionsTableTableManager(_db, _db.exerciseOptions);
  $$PlannedWorkoutsTableTableManager get plannedWorkouts =>
      $$PlannedWorkoutsTableTableManager(_db, _db.plannedWorkouts);
  $$PreviousDataTableTableManager get previousData =>
      $$PreviousDataTableTableManager(_db, _db.previousData);
  $$BackupStateTableTableManager get backupState =>
      $$BackupStateTableTableManager(_db, _db.backupState);
  $$FavoriteExercisesTableTableManager get favoriteExercises =>
      $$FavoriteExercisesTableTableManager(_db, _db.favoriteExercises);
}
