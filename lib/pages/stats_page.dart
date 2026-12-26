import 'dart:math';

import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/body_analysis.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/length_unit.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/profile_form.dart';

/// The user's body details and what can be estimated from them.
class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  BodyAnalysis? _analysis;
  WeightUnit _unit = WeightUnit.kg;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final unit = await StorageService.getUnit();
    final profile = await StorageService.getProfile();
    final goal = await StorageService.getWeightGoal();
    final weights = await StorageService.getWeights();
    if (!mounted) return;
    setState(() {
      _unit = unit;
      _analysis = BodyAnalysis(
        profile: profile,
        weightKg: weights.lastOrNull?.weight,
        goalKg: goal,
        history: [for (final entry in weights) (day: entry.date, weightKg: entry.weight)],
        now: DateTime.now(),
      );
    });
  }

  Future<void> _edit(BodyAnalysis analysis) async {
    final saved = await showProfileForm(context, analysis.profile, weightKg: analysis.weightKg, unit: _unit);
    if (saved) await _load();
  }

  String _weights(Range range) =>
      '${_unit.fromKg(range.min).toStringAsFixed(1)}–${_unit.format(_unit.fromKg(range.max))}';

  static String _calories(Range range) => '${range.min.round()}–${range.max.round()} kcal';

  static String _weeks(double min, double max) {
    final from = min.ceil(), to = max.ceil();
    return from == to ? '$from ${from == 1 ? 'week' : 'weeks'}' : '$from–$to weeks';
  }

  @override
  Widget build(BuildContext context) {
    final analysis = _analysis;
    return GlassScaffold(
      appBar: glassAppBar(context, title: const Text('Stats')),
      body: Builder(
        builder: (context) => ListView(
          padding: glassPagePadding(context, maxWidth: 820),
          children: [
            if (analysis != null) ...[
              for (final card in [
                _buildDetails(analysis),
                if (!analysis.isTooYoung) ...[
                  _buildBmi(analysis),
                  _buildComposition(analysis),
                  _buildCalories(analysis),
                ],
                _buildProgress(analysis),
              ])
                Padding(padding: const EdgeInsets.only(bottom: 16), child: card),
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
            ElevatedButton.icon(
              icon: const Icon(Icons.edit, size: 20),
              label: Text(profile.isEmpty ? 'Add details' : 'Edit details'),
              onPressed: () => _edit(analysis),
            ),
          ],
        ),
      ),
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
                GradientText(bmi.toStringAsFixed(1), fontSize: 52),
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
          _StatRow(analysis.isBodyFatMeasured ? 'Body fat' : 'Body fat from your measurements', '${bodyFat.toStringAsFixed(1)}%'),
        if (lean != null) _StatRow('Weight without fat', _unit.formatKg(lean)),
        if (ratio != null) _StatRow('Waist to height', '${ratio.toStringAsFixed(2)} (healthy: below 0.50)'),
      ],
    );
  }

  Widget _buildCalories(BodyAnalysis analysis) {
    final profile = analysis.profile;
    final keep = analysis.maintenanceCalories, lose = analysis.lossCalories, gain = analysis.gainCalories;
    return _StatsCard(
      title: 'Calories per day',
      missing: [
        if (analysis.weightKg == null) 'weight',
        // body fat makes the other details unnecessary
        if (analysis.bodyFat == null || analysis.isMinor) ...[
          if (analysis.age == null) 'date of birth',
          if (profile.gender == null) 'gender',
          if (profile.heightCm == null) 'height',
        ],
        if (profile.activity == null) 'activity',
      ],
      children: [
        if (keep != null) _StatRow(analysis.isMinor ? 'Enough to keep growing' : 'Keep your weight', '${keep.round()} kcal'),
        if (lose != null) _StatRow('Lose weight', _calories(lose)),
        if (gain != null) _StatRow('Gain weight', _calories(gain)),
      ],
    );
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

  const _StatsCard({required this.title, required this.missing, required this.children});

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

  const _StatRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: SizedBox(
        width: double.infinity,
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
