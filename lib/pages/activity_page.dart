import 'package:flutter/material.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/activity_stats.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/length_unit.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/services/health_sync.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/activity_form.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/trend_chart.dart';

/// Shows and logs what burned calories, and how to burn what was eaten above the goal.
class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  CaloriePlan? _plan;
  WeightUnit _unit = WeightUnit.kg;
  BurnPeriod? _period;

  LengthUnit get _lengthUnit => LengthUnit.matching(_unit);

  @override
  void initState() {
    super.initState();
    _load();
    HealthSync.instance
      ..addListener(_load)
      ..update();
  }

  @override
  void dispose() {
    HealthSync.instance.removeListener(_load);
    super.dispose();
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

  /// Opens the form for a new activity, or for [entry].
  Future<void> _edit(CaloriePlan plan, [ActivityEntry? entry]) async {
    final change = await showActivityForm(
      context,
      burnRate: plan.analysis.burnRate,
      unit: _lengthUnit,
      earlier: plan.activities,
      entry: entry,
    );
    if (change == null) return;
    await _load();
    if (change == ActivityChange.deleted && mounted) _offerUndo(entry!);
  }

  void _offerUndo(ActivityEntry entry) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('Deleted ${entry.name}'),
        persist: false,
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            await StorageService.restoreActivity(entry);
            await Reminders.instance.update();
            await _load();
          },
        ),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final plan = _plan;
    return GlassScaffold(
      appBar: glassAppBar(context, title: const Text('Activity')),
      body: Builder(
        builder: (context) => ListView(
          padding: glassPagePadding(context, maxWidth: 720),
          children: [
            if (plan != null)
              for (final card in [
                _buildToday(plan),
                if (plan.toBurn.isNotEmpty) _buildToBurn(plan),
                ?_buildEarlier(plan),
              ])
                Padding(padding: const EdgeInsets.only(bottom: 16), child: card),
          ],
        ),
      ),
    );
  }

  Widget _buildToday(CaloriePlan plan) {
    return GlassCard(
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle('Today'),
            TrendValue(value: '${plan.burnedToday}', unit: 'kcal burned'),
            ..._buildEntries(plan, plan.activities.where((entry) => DateUtils.isSameDay(entry.day, plan.now))),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.add, size: 20),
              label: const Text('Log activity'),
              onPressed: () => _edit(plan),
            ),
          ],
        ),
      ),
    );
  }

  /// What was done in the 30 days before today, newest first.
  Widget? _buildEarlier(CaloriePlan plan) {
    final days = groupActivities(plan.activities, plan.now, weekly: false, count: 31).reversed.skip(1);
    final active = days.where((day) => day.entries.isNotEmpty);
    if (active.isEmpty) return null;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Last 30 days'),
          for (final (:start, :entries) in active) ...[
            const SizedBox(height: 14),
            Eyebrow(Formats.shortDate(start)),
            ..._buildEntries(plan, entries),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildEntries(CaloriePlan plan, Iterable<ActivityEntry> entries) => [
        for (final (i, entry) in entries.indexed) ...[
          if (i > 0) const Divider(height: 1),
          if (entry is StepsEntry)
            _ActivityRow(
              entry.activity,
              name: '${entry.total} steps',
              details: DateUtils.isSameDay(entry.day, plan.now) ? '${entry.usual} are part of a usual day' : null,
              value: entry.kcal == 0 ? null : _describeKcal(entry),
              isKnown: entry.kcal != null,
            )
          else
            InkWell(
              onTap: () => _edit(plan, entry),
              child: _ActivityRow(
                entry.activity,
                name: entry.name,
                details: [
                  if (entry.workoutId != null) 'your workout',
                  ?entry.app,
                  if (entry.workoutId == null && entry.app == null) ?_describe(entry),
                  formatDuration(entry.minutes),
                ].join(', '),
                value: entry.isInSteps ? 'In your steps' : _describeKcal(entry),
                isKnown: entry.kcal != null && !entry.isInSteps,
                trailing: Icon(Icons.edit, size: 18, color: context.palette.muted),
              ),
            ),
        ],
      ];

  static String _describeKcal(ActivityEntry entry) => entry.kcal != null
      ? '${entry.kcal} kcal'
      : entry.activity.efforts.isEmpty
          ? 'Calories unknown'
          : 'Needs your weight';

  String? _describe(ActivityEntry entry) =>
      entry.activity.efforts.length > 1 ? entry.effort?.describe(_lengthUnit) : null;

  Widget _buildToBurn(CaloriePlan plan) {
    final p = context.palette;
    final selected = plan.toBurn.where((entry) => entry.period == _period).firstOrNull ?? plan.toBurn.first;
    final weightKg = plan.analysis.weightKg;
    final suggestions = [
      for (final activity in burnSuggestions)
        (activity: activity, minutes: plan.analysis.burnRate.minutesFor(activity.usual!, selected.kcal, plan.now)),
    ];
    final needsDays = suggestions.any((suggestion) => (suggestion.minutes ?? 0) > 60);
    return GlassCard(
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionTitle('Burn it off', eyebrow: plan.toBurn.length == 1 ? selected.period.label : null),
            TrendValue(value: '${selected.kcal}', unit: 'kcal over'),
            if (plan.toBurn.length > 1) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (:period, kcal: _) in plan.toBurn)
                    ChoiceChip(
                      label: Text(period.label),
                      selected: period == selected.period,
                      showCheckmark: false,
                      shape: const StadiumBorder(),
                      onSelected: (_) => setState(() => _period = period),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            if (weightKg == null)
              Text(
                'Log your weight to see how long it takes to burn that.',
                style: TextStyle(fontSize: 16, color: p.ink2, height: 1.4),
              )
            else ...[
              for (final (i, (:activity, :minutes)) in suggestions.indexed) ...[
                if (i > 0) const Divider(height: 1),
                _ActivityRow(
                  activity,
                  details: activity.usual!.describe(_lengthUnit),
                  value: formatSessions(minutes!),
                  trailing: IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    tooltip: 'Log ${activity.name}',
                    onPressed: () => _edit(
                      plan,
                      ActivityEntry(
                        day: plan.now,
                        activity: activity,
                        effort: activity.usual,
                        minutes: splitSessions(minutes).minutes,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                'Estimated for ${_unit.formatKg(weightKg)}.${needsDays ? ' Spread the sessions over several days.' : ''}',
                style: TextStyle(fontSize: 12, color: p.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final Activity activity;
  final String? name;
  final String? details;
  final String? value;

  /// Whether [value] is a number, and not the reason why there is none.
  final bool isKnown;
  final Widget? trailing;

  const _ActivityRow(this.activity, {this.name, this.details, this.value, this.isKnown = true, this.trailing});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          // the same colors as in the chart
          Icon(activity.icon, color: activity.kind == ActivityKind.lifting ? p.lifting : p.cardio),
          const SizedBox(width: 14),
          Expanded(
            // the value moves to its own line when there is no room next to the name
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 2,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name ?? activity.name, style: TextStyle(fontWeight: FontWeight.bold, color: p.ink)),
                    if (details case final details?)
                      Text(details[0].toUpperCase() + details.substring(1), style: TextStyle(fontSize: 13, color: p.muted)),
                  ],
                ),
                if (value case final value?)
                  Text(
                    value,
                    style: isKnown
                        ? TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: p.green)
                        : TextStyle(fontSize: 13, color: p.muted),
                  ),
              ],
            ),
          ),
          if (trailing case final trailing?) ...[const SizedBox(width: 8), trailing],
        ],
      ),
    );
  }
}
