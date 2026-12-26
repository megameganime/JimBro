import 'package:flutter/material.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/models/length_unit.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/trend_chart.dart';

/// Shows how many calories were eaten above the goal, and how long it takes to burn them.
class BurnPage extends StatefulWidget {
  const BurnPage({super.key});

  @override
  State<BurnPage> createState() => _BurnPageState();
}

class _BurnPageState extends State<BurnPage> {
  CaloriePlan? _plan;
  WeightUnit _unit = WeightUnit.kg;
  bool _week = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final plan = await StorageService.getCaloriePlan();
    final unit = await StorageService.getUnit();
    if (!mounted) return;
    setState(() {
      _plan = plan;
      _unit = unit;
    });
  }

  @override
  Widget build(BuildContext context) {
    final plan = _plan;
    return GlassScaffold(
      appBar: glassAppBar(context, title: const Text('Burn calories')),
      body: Builder(
        builder: (context) => ListView(
          padding: glassPagePadding(context, maxWidth: 720),
          children: plan == null ? const [] : _buildPlan(plan),
        ),
      ),
    );
  }

  List<Widget> _buildPlan(CaloriePlan plan) {
    final today = plan.overOn(plan.now), week = plan.overInWeekOf(plan.now);
    final showWeek = today == 0 || (week > 0 && _week);
    final over = showWeek ? week : today;
    final weightKg = plan.analysis.weightKg;
    return [
      GlassCard(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionTitle(showWeek ? 'This week' : 'Today'),
              TrendValue(value: '$over', unit: 'kcal over'),
              if (today > 0 && week > 0 && today != week) ...[
                const SizedBox(height: 10),
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  style: const ButtonStyle(visualDensity: VisualDensity.compact),
                  segments: const [
                    ButtonSegment(value: false, label: Text('Today')),
                    ButtonSegment(value: true, label: Text('This week')),
                  ],
                  selected: {_week},
                  onSelectionChanged: (selected) => setState(() => _week = selected.single),
                ),
              ],
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      GlassCard(
        child: weightKg == null
            ? Text(
                'Log your weight to see how long it takes to burn that.',
                style: TextStyle(fontSize: 16, color: context.palette.ink2, height: 1.4),
              )
            : _buildActivities(over, weightKg),
      ),
    ];
  }

  Widget _buildActivities(int kcal, double weightKg) {
    final p = context.palette;
    final needsDays = activities.any((activity) => activity.minutesFor(kcal, weightKg: weightKg) > 60);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Pick one'),
        const SizedBox(height: 4),
        for (final (i, activity) in activities.indexed) ...[
          if (i > 0) const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Icon(activity.icon, color: p.ink2),
                const SizedBox(width: 14),
                Expanded(
                  // the time moves to its own line when there is no room next to the name
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 2,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(activity.name, style: TextStyle(fontWeight: FontWeight.bold, color: p.ink)),
                          Text(
                            activity.pace(LengthUnit.matching(_unit)),
                            style: TextStyle(fontSize: 13, color: p.muted),
                          ),
                        ],
                      ),
                      Text(
                        formatSessions(activity.minutesFor(kcal, weightKg: weightKg)),
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: p.green),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 8),
        Text(
          'Estimated for ${_unit.formatKg(weightKg)}.${needsDays ? ' Spread the sessions over several days.' : ''}',
          style: TextStyle(fontSize: 12, color: p.muted),
        ),
      ],
    );
  }
}
