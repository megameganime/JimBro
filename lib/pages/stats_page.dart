import 'dart:math';

import 'package:flutter/material.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/body_analysis.dart';
import 'package:jim_bro/logic/calorie_needs.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/logic/training_plan.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/length_unit.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/services/health_sync.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/activity_chart.dart';
import 'package:jim_bro/widgets/activity_form.dart';
import 'package:jim_bro/widgets/day_change.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/muscle_sets.dart';
import 'package:jim_bro/widgets/profile_form.dart';
import 'package:jim_bro/widgets/training_week_card.dart';

/// The user's body details and activity, and what can be estimated from them.
class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> with DayChange {
  CaloriePlan? _plan;
  WeightUnit _unit = WeightUnit.kg;
  TrainingPlan _trainingPlan = const TrainingPlan();
  bool _measuredNeeds = false;

  @override
  void initState() {
    super.initState();
    _load();
    HealthSync.instance.addListener(_load);
  }

  @override
  void dispose() {
    HealthSync.instance.removeListener(_load);
    super.dispose();
  }

  @override
  void onNewDay(DateTime lastDay) => _load();

  Future<void> _load() async {
    final unit = await StorageService.getUnit();
    final plan = await StorageService.getCaloriePlan();
    final trainingPlan = await StorageService.getTrainingPlan();
    final measuredNeeds = await StorageService.getMeasuredNeeds();
    if (!mounted) return;
    setState(() {
      _trainingPlan = trainingPlan;
      _measuredNeeds = measuredNeeds;
      _unit = unit;
      _plan = plan;
    });
  }

  Future<void> _edit(BodyAnalysis analysis) async {
    final saved = await showProfileForm(context, analysis, unit: _unit);
    if (saved) await _load();
  }

  Future<void> _editTraining(BodyAnalysis analysis, [TrainingEntry? entry]) async {
    final change = await showTrainingForm(context, analysis: analysis, unit: LengthUnit.matching(_unit), entry: entry);
    if (change == null) return;
    await _load();
    if (change != ActivityChange.deleted || !mounted) return;
    offerUndo(context, entry!.activity.name, () async {
      await StorageService.saveTraining(entry);
      await _load();
    });
  }

  /// How often the training plan says to lift weights each week, when that isn't filled in yet.
  TrainingEntry? _findPlanned(CaloriePlan plan) {
    if (_trainingPlan.rotates || _trainingPlan.isEmpty) return null;
    final times = _trainingPlan.week.nonNulls.length;
    final entered = plan.analysis.trainingWeek.where((entry) => entry.activity == weightLifting);
    // someone who entered more than one knows better
    if (entered.length > 1 || entered.firstOrNull?.timesPerWeek == times) return null;
    final workouts = [
      for (final entry in plan.activities)
        if (entry.activity == weightLifting) entry.minutes,
    ];
    final latest = workouts.skip(max(0, workouts.length - 10));
    return TrainingEntry(
      id: entered.firstOrNull?.id,
      activity: weightLifting,
      effort: entered.firstOrNull?.effort ?? weightLifting.usual!,
      timesPerWeek: times,
      minutes: entered.firstOrNull?.minutes ?? (latest.isEmpty ? 60 : (latest.reduce((a, b) => a + b) / latest.length).round().clamp(10, 180)),
    );
  }

  Future<void> _open(String page) async {
    await Navigator.of(context).pushNamed(page);
    if (mounted) await _load();
  }

  String _weights(Range range) =>
      '${Formats.decimal(_unit.fromKg(range.min))}–${_unit.format(_unit.fromKg(range.max))}';

  static String _calories(Range range) => '${range.min.round()}–${range.max.round()} kcal';

  static String _weeks(double min, double max) {
    final from = min.ceil(), to = max.ceil();
    return from == to ? '$from ${from == 1 ? 'week' : 'weeks'}' : '$from–$to weeks';
  }

  @override
  Widget build(BuildContext context) {
    final plan = _plan, analysis = plan?.analysis;
    return GlassScaffold(
      appBar: glassAppBar(context, title: const Text('Stats')),
      body: Builder(
        builder: (context) => ListView(
          padding: glassPagePadding(context, maxWidth: 820),
          children: [
            if (plan != null && analysis != null) ...[
              for (final card in [
                _buildDetails(analysis),
                _buildActivity(plan),
                TrainingWeekCard(plan: plan, onEdit: (entry) => _editTraining(analysis, entry), onChanged: _load),
                const MuscleSetsCard(),
                if (!analysis.isTooYoung) ...[
                  _buildBmi(analysis),
                  _buildComposition(analysis),
                  _buildCalories(plan),
                ],
                _buildProgress(analysis),
              ])
                // it brings its own space, because it may be empty
                card is TrainingWeekCard ? card : Padding(padding: const EdgeInsets.only(bottom: 16), child: card),
              Text(
                analysis.isTooYoung
                    ? 'There are no estimates for this age.'
                    : analysis.isMinor
                        ? 'These are rough estimates for your age, not medical advice. Ask a doctor before trying to lose weight.'
                        : 'These are rough estimates from common formulas, not medical advice.',
                style: TextStyle(color: context.palette.muted, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetails(BodyAnalysis analysis) {
    final profile = analysis.profile;
    final length = LengthUnit.matching(_unit);
    final details = [
      if (analysis.age case final age?) ('Age', '$age'),
      if (profile.gender case final gender?) ('Gender', gender.label),
      if (analysis.weightKg case final weight?) ('Weight', _unit.formatKg(weight)),
      for (final (label, cm) in [
        ('Height', profile.heightCm),
        ('Neck', profile.neckCm),
        ('Chest', profile.chestCm),
        ('Waist', profile.waistCm),
        ('Hips', profile.hipsCm),
        ('Upper arm', profile.armCm),
        ('Thigh', profile.thighCm),
      ])
        if (cm != null) (label, length.formatCm(cm)),
    ];
    return GlassCard(
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle('Your body', eyebrow: 'Everything is optional'),
            if (details.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(
                spacing: 24,
                runSpacing: 14,
                children: [
                  for (final (label, value) in details)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Eyebrow(label),
                        const SizedBox(height: 2),
                        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.palette.ink)),
                      ],
                    ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.edit, size: 18),
                  label: Text(profile.isEmpty ? 'Add details' : 'Edit details'),
                  onPressed: () => _edit(analysis),
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.straighten, size: 18),
                  label: const Text('Measurements'),
                  onPressed: () => _open('/measurements'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivity(CaloriePlan plan) {
    return _StatsCard(
      title: 'Calories burned',
      action: OutlinedButton.icon(
        icon: const Icon(Icons.directions_run, size: 18),
        label: const Text('Activity'),
        onPressed: () => _open('/activity'),
      ),
      children: [
        const SizedBox(height: 8),
        ActivityChart(activities: plan.activities, now: plan.now),
      ],
    );
  }

  Widget _buildBmi(BodyAnalysis analysis) {
    final bmi = analysis.bmi, percentile = analysis.bmiPercentile, healthy = analysis.healthyWeight;
    return _StatsCard(
      title: 'BMI',
      missing: [
        if (analysis.weightKg == null) 'weight',
        if (analysis.profile.heightCm == null) 'height',
        // boys and girls have different growth charts
        if (analysis.isMinor && analysis.profile.gender == null) 'gender',
      ],
      children: [
        if (bmi != null) ...[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                GradientText(Formats.decimal(bmi), fontSize: 52),
                const SizedBox(width: 10),
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    analysis.bmiCategory ?? '',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.palette.ink),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // the chart is less precise above the 95th percentile
          if (percentile != null) _StatRow('Compared with your age', 'higher than ${min(percentile, 95).round()}%'),
          if (healthy != null)
            _StatRow('Healthy weight for your height${analysis.isMinor ? ' and age' : ''}', _weights(healthy)),
          const _Note('BMI can\'t tell muscle from fat, so it reads too high for muscular people.'),
        ],
      ],
    );
  }

  Widget _buildComposition(BodyAnalysis analysis) {
    final profile = analysis.profile;
    final bodyFat = analysis.bodyFat, lean = analysis.leanMassKg, ratio = analysis.waistToHeight;
    // the estimate needs clearly male or female values
    final canEstimate = profile.gender != Gender.other;
    return _StatsCard(
      title: 'Body composition',
      missing: [
        if (analysis.isMinor) ...[
          if (profile.heightCm == null) 'height',
          if (profile.waistCm == null) 'waist',
        ] else if (bodyFat == null)
          if (!canEstimate)
            'body fat'
          else ...[
            if (profile.gender == null) 'gender',
            if (profile.heightCm == null) 'height',
            if (profile.neckCm == null) 'neck',
            if (profile.waistCm == null) 'waist',
            if (profile.gender == Gender.female && profile.hipsCm == null) 'hips',
          ],
        if (bodyFat != null && analysis.weightKg == null) 'weight',
      ],
      children: [
        if (bodyFat != null)
          _StatRow(analysis.isBodyFatMeasured ? 'Body fat' : 'Body fat from your measurements', '${Formats.decimal(bodyFat)}%'),
        if (lean != null) _StatRow('Weight without fat', _unit.formatKg(lean)),
        if (ratio != null) _StatRow('Waist to height', '${Formats.decimal(ratio, 2)} (healthy: below ${Formats.decimal(0.5, 2)})'),
      ],
    );
  }

  Widget _buildCalories(CaloriePlan plan) {
    final analysis = plan.analysis, profile = analysis.profile, planned = _findPlanned(plan);
    final keep = analysis.maintenanceCalories, lose = analysis.lossCalories, gain = analysis.gainCalories;
    return _StatsCard(
      title: 'Calories per day',
      action: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add training'),
            onPressed: () => _editTraining(analysis),
          ),
          if (planned != null)
            OutlinedButton.icon(
              icon: const Icon(Icons.edit_calendar, size: 18),
              label: const Text('Use training plan'),
              onPressed: () async {
                await StorageService.saveTraining(planned);
                await Reminders.instance.update();
                await _load();
              },
            ),
        ],
      ),
      missing: [
        if (analysis.weightKg == null) 'weight',
        // body fat makes the other details unnecessary
        if (analysis.bodyFat == null || analysis.isMinor) ...[
          if (analysis.age == null) 'date of birth',
          if (profile.gender == null) 'gender',
          if (profile.heightCm == null) 'height',
        ],
        if (profile.dailyLife == null && analysis.measuredSteps == null) 'daily life',
      ],
      children: [
        if (analysis.measuredSteps case final steps?) _StatRow('Your usual day', '$steps steps'),
        if (analysis.trainingWeek.isNotEmpty) ...[
          if (analysis.restDayCalories case final restDay?) _StatRow('Without training', '${restDay.round()} kcal'),
          for (final entry in analysis.trainingWeek)
            _StatRow(
              '${entry.activity.name}, ${entry.timesPerWeek} × ${entry.minutes} min a week',
              analysis.perDay(entry) == null ? '' : '+${analysis.perDay(entry)!.round()} kcal',
              onEdit: () => _editTraining(analysis, entry),
            ),
        ],
        if (keep != null) _StatRow(analysis.isMinor ? 'Enough to keep growing' : 'Keep your weight', '${keep.round()} kcal'),
        ..._buildNeeds(plan),
        if (lose != null) _StatRow('Lose weight', _calories(lose)),
        if (gain != null) _StatRow('Gain weight', _calories(gain)),
      ],
    );
  }

  /// What the user really needs, next to what the formula says.
  List<Widget> _buildNeeds(CaloriePlan plan) {
    final needs = plan.needs, range = needs.range;
    // of no use to people who don't log calories, and nobody who is growing should follow it
    if (needs.loggedDays == 0 || !plan.analysis.canEatLess) return const [];
    if (range == null) {
      return [
        _StatRow(
          'From your logs',
          needs.loggedDays < CalorieNeeds.neededDays
              ? 'needs calories on ${CalorieNeeds.neededDays} of 28 days, now ${needs.loggedDays}'
              : 'needs 3 weights over 2 weeks',
        ),
      ];
    }
    return [
      _StatRow('From your logs of ${needs.loggedDays} days', '${range.min}–${range.max} kcal'),
      if (plan.analysis.restDayCalories != null)
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Go by my logs'),
          value: _measuredNeeds,
          onChanged: (enabled) async {
            await StorageService.setMeasuredNeeds(enabled);
            await Reminders.instance.update();
            await _load();
          },
        ),
    ];
  }

  Widget _buildProgress(BodyAnalysis analysis) {
    final trend = analysis.weeklyTrendKg, goal = analysis.goalKg, weight = analysis.weightKg;
    final weeks = analysis.weeksToGoal, atTrend = analysis.weeksToGoalAtTrend;
    final loss = analysis.weeklyLossKg, gain = analysis.weeklyGainKg, muscle = analysis.monthlyMuscleKg;
    return _StatsCard(
      title: 'Progress',
      missing: [
        if (weight == null) 'weight',
        if (!analysis.isMinor && analysis.profile.training == null) 'lifting experience',
      ],
      children: [
        if (trend != null)
          _StatRow('Last 4 weeks', '${trend < 0 ? '-' : '+'}${_unit.formatKg(trend.abs())} per week')
        else if (weight != null)
          const _StatRow('Last 4 weeks', 'needs 3 weights over a week'),
        if (goal != null && weeks != null) ...[
          _StatRow('To ${_unit.formatKg(goal)} at a healthy pace', _weeks(weeks.min, weeks.max)),
          if (atTrend != null) _StatRow('To ${_unit.formatKg(goal)} at your current pace', _weeks(atTrend, atTrend)),
        ],
        if (loss != null) _StatRow('Healthy weight loss per week', _weights(loss)),
        if (gain != null) _StatRow('Healthy weight gain per week', _weights(gain)),
        if (muscle != null) ...[
          _StatRow('Possible muscle gain per month', _weights(muscle)),
          _StatRow('Possible muscle gain in 6 months', _weights((min: muscle.min * 6, max: muscle.max * 6))),
        ],
      ],
    );
  }
}

/// Card with estimates. Names what is [missing] to show all of them.
class _StatsCard extends StatelessWidget {
  final String title;
  final List<String> missing;
  final List<Widget> children;
  final Widget? action;

  const _StatsCard({required this.title, this.missing = const [], required this.children, this.action});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionTitle(title, eyebrow: 'Estimate'),
            const SizedBox(height: 6),
            ...children,
            if (missing.isNotEmpty) _Note('Add your ${_list(missing)} to see ${children.isEmpty ? 'this' : 'more'}.'),
            if (action case final action?) Padding(padding: const EdgeInsets.only(top: 12), child: action),
          ],
        ),
      ),
    );
  }

  static String _list(List<String> items) =>
      items.length == 1 ? items.single : '${items.sublist(0, items.length - 1).join(', ')} and ${items.last}';
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;

  /// Makes the row editable.
  final VoidCallback? onEdit;

  const _StatRow(this.label, this.value, {this.onEdit});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onEdit,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              // the value moves to its own line when there is no room next to the label
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 16,
                children: [
                  Text(label, style: TextStyle(color: p.ink2)),
                  Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: p.ink)),
                ],
              ),
            ),
            if (onEdit != null) ...[const SizedBox(width: 8), Icon(Icons.edit, size: 16, color: p.muted)],
          ],
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  final String text;

  const _Note(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(text, style: TextStyle(color: context.palette.muted, fontSize: 13)),
      );
}
