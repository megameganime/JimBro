import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/models/length_unit.dart';
import 'package:jim_bro/models/measurement.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/measurement_form.dart';
import 'package:jim_bro/widgets/photo_card.dart';
import 'package:jim_bro/widgets/reminder_tiles.dart';
import 'package:jim_bro/widgets/trend_chart.dart';
import 'package:jim_bro/widgets/weight_trend_chart.dart';

/// How the body changed: every measurement with its chart, and photos.
class MeasurementsPage extends StatefulWidget {
  const MeasurementsPage({super.key});

  @override
  State<MeasurementsPage> createState() => _MeasurementsPageState();
}

class _MeasurementsPageState extends State<MeasurementsPage> {
  List<Measurement>? _entries;
  LengthUnit _unit = LengthUnit.cm;
  ReminderSettings _reminders = const ReminderSettings();
  bool _showsPhotos = false;
  BodyMeasure? _selected;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final entries = await StorageService.getMeasurements();
    final unit = LengthUnit.matching(await StorageService.getUnit());
    final reminders = await StorageService.getReminders();
    final analysis = await StorageService.getBodyAnalysis();
    if (!mounted) return;
    setState(() {
      _entries = entries;
      _unit = unit;
      _reminders = reminders;
      _showsPhotos = !analysis.isMinor;
    });
  }

  Future<void> _edit([Measurement? entry]) async {
    final last = entry == null ? {for (final entry in _entries!) ...entry.values} : const <BodyMeasure, double>{};
    if (await showMeasurementForm(context, unit: _unit, last: last, entry: entry)) await _load();
  }

  Future<void> _reload() async {
    await Reminders.instance.update();
    if (mounted) await _load();
  }

  Future<void> _delete(Measurement entry) async {
    await StorageService.deleteMeasurement(entry.day);
    await _reload();
    if (!mounted) return;
    offerUndo(context, 'the measurements from ${Formats.date(entry.day)}', () async {
      await StorageService.saveMeasurement(entry);
      await _reload();
    });
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entries;
    return GlassScaffold(
      appBar: glassAppBar(
        context,
        title: const Text('Measurements'),
        actions: [
          if (entries != null) IconButton(tooltip: 'Add measurements', icon: const Icon(Icons.add), onPressed: _edit),
        ],
      ),
      body: Builder(
        builder: (context) => ListView(
          padding: glassPagePadding(context, maxWidth: 820),
          children: [
            if (entries != null) ...[
              _buildChart(entries),
              if (_showsPhotos) ...[const SizedBox(height: 16), const PhotoCard()],
              if (entries.isNotEmpty) ...[const SizedBox(height: 16), _buildEntries(entries)],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildChart(List<Measurement> entries) {
    final measured = [
      for (final measure in BodyMeasure.values)
        if (entries.any((entry) => entry.values.containsKey(measure))) measure,
    ];
    if (measured.isEmpty) return const GlassCard(child: SizedBox(height: 160, child: EmptyChart()));
    final selected = measured.contains(_selected) ? _selected! : measured.contains(BodyMeasure.waist) ? BodyMeasure.waist : measured.first;
    final points = [
      for (final entry in entries)
        if (entry.values[selected] case final value?) (day: entry.day, weight: value, trend: value),
    ];
    final change = points.last.weight - points.first.weight;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final measure in measured)
                ChoiceChip(
                  label: Text(measure.label),
                  selected: measure == selected,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _selected = measure),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TrendValue(
            value: Formats.decimal(selected.fromStored(points.last.weight, _unit)),
            unit: selected.unitLabel(_unit),
            actions: [reminderAction(context, ReminderKind.measure, reminders: _reminders, onChanged: _load)],
          ),
          if (points.length > 1)
            Text(
              '${change < 0 ? '−' : '+'}${selected.format(change.abs(), _unit)} since ${Formats.date(points.first.day)}',
              style: TextStyle(color: context.palette.ink2),
            ),
          const SizedBox(height: 16),
          HistoryChart(
            key: ValueKey(selected),
            name: selected.label,
            points: points,
            isSmoothed: false,
            convert: (value) => selected.fromStored(value, _unit),
            format: (value) => selected.format(selected.toStored(value, _unit), _unit),
          ),
        ],
      ),
    );
  }

  Widget _buildEntries(List<Measurement> entries) {
    final p = context.palette;
    return GlassCard(
      child: Column(
        children: [
          for (final entry in entries.reversed)
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _edit(entry),
                    child: SizedBox(
                      width: double.infinity,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(Formats.date(entry.day), style: TextStyle(fontWeight: FontWeight.bold, color: p.ink)),
                            const SizedBox(height: 2),
                            Text(entry.describe(_unit), style: TextStyle(fontSize: 13, color: p.ink2, height: 1.35)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Delete ${Formats.date(entry.day)}',
                  onPressed: () => _delete(entry),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
