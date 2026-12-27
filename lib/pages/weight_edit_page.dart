import 'package:flutter/material.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/suggest_field.dart';
import 'package:jim_bro/widgets/weight_trend_chart.dart';

class WeightEditPage extends StatefulWidget {
  const WeightEditPage({super.key});

  @override
  State<WeightEditPage> createState() => _WeightEditPageState();
}

class _WeightEditPageState extends State<WeightEditPage> {
  List<WeightEntry> _entries = [];
  bool _loading = true;
  WeightUnit _unit = WeightUnit.kg;

  // selected entry for dropdown editing (-1 = none)
  int _selectedIndex = -1;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    _unit = await StorageService.getUnit();
    final list = await StorageService.getWeights();
    if (!mounted) return;

    setState(() {
      _entries = list;
      _selectedIndex = (_entries.isEmpty ? -1 : (_entries.length - 1));
      _loading = false;
    });
  }

  Future<void> _upsertEntry(WeightEntry entry) async {
    await StorageService.upsertDatedWeight(entry);
    await Reminders.instance.update();
    await _loadAll();
  }

  Future<void> _deleteEntry(DateTime date) async {
    await StorageService.deleteDatedWeight(date);
    await _loadAll();
  }

  Future<void> _showEditDialog({required int index}) async {
    if (index < 0 || index >= _entries.length) return;
    final entry = _entries[index];
    final controller = TextEditingController(text: Formats.decimal(_unit.fromKg(entry.weight)));

    await showGlassDialog<void>(
      context: context,
      builder: (ctx) => GlassDialog(
        title: Text('Edit weight — ${Formats.date(entry.date)}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: 'Weight (${_unit.label})'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              final parsed = _unit.tryParse(controller.text);
              if (parsed != null) {
                await _upsertEntry(WeightEntry(entry.date, _unit.toKg(parsed)));
              }
              if (ctx.mounted) {
                Navigator.of(ctx).pop();
              }
            },
            child: const Text('Save'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final confirm = await showGlassDialog<bool>(
                context: context,
                builder: (c2) => GlassDialog(
                  title: const Text('Delete entry?'),
                  content: const Text('Remove this date entry permanently?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.of(c2).pop(false), child: const Text('No')),
                    ElevatedButton(onPressed: () => Navigator.of(c2).pop(true), child: const Text('Delete')),
                  ],
                ),
              );
              if (confirm == true) {
                await _deleteEntry(entry.date);
              }
            },
            child: Text('Delete', style: TextStyle(color: context.palette.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddDialog() async {
    DateTime chosen = DateTime.now();
    final weightController = TextEditingController();
    await showGlassDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx2, setSt) {
        return GlassDialog(
          title: const Text('Add weight entry'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DayTile(day: chosen, onChanged: (day) => setSt(() => chosen = day)),
              SuggestField(
                controller: weightController,
                options: {for (final entry in _entries.reversed) Formats.decimal(_unit.fromKg(entry.weight))},
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'Weight (${_unit.label})'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx2).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final parsed = _unit.tryParse(weightController.text);
                if (parsed != null) {
                  await _upsertEntry(WeightEntry(chosen, _unit.toKg(parsed)));
                }
                if (ctx2.mounted) {
                  Navigator.of(ctx2).pop();
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: glassAppBar(
        context,
        title: const Text('Edit Weights'),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: _showAddDialog),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadAll),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _entries.isEmpty
              ? Center(
                  child: Text('No weight entries yet. Tap + to add one.',
                      style: TextStyle(color: context.palette.ink2)),
                )
              : Builder(
                  builder: (context) => SingleChildScrollView(
                    padding: glassPagePadding(context),
                    child: GlassCard(
                      padding: const EdgeInsets.fromLTRB(16, 28, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          WeightTrendChart(
                            entries: _entries,
                            unit: _unit,
                            height: 300,
                            onTap: (entry) => _showEditDialog(index: _entries.indexWhere((other) => other.date == entry.date)),
                          ),
                          const SizedBox(height: 16),

                          // Dropdown to pick a single date to edit (simpler than listing all)
                          if (_entries.isNotEmpty) ...[
                            Row(
                              children: [
                                Expanded(
                                  child: DropdownButton<int>(
                                    isExpanded: true,
                                    value: (_selectedIndex >= 0 && _selectedIndex < _entries.length) ? _selectedIndex : null,
                                    hint: const Text('Select date to edit'),
                                    items: List.generate(_entries.length, (i) {
                                      final e = _entries[i];
                                      final label = Formats.date(e.date);
                                      return DropdownMenuItem<int>(
                                        value: i,
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text('$label — ${_unit.formatKg(e.weight)}'),
                                        ),
                                      );
                                    }),
                                    onChanged: (v) {
                                      if (v == null) return;
                                      setState(() => _selectedIndex = v);
                                    },
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Edit selected',
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(Icons.edit),
                                  onPressed: (_selectedIndex >= 0 && _selectedIndex < _entries.length)
                                      ? () => _showEditDialog(index: _selectedIndex)
                                      : null,
                                ),
                                IconButton(
                                  tooltip: 'Delete selected',
                                  visualDensity: VisualDensity.compact,
                                  icon: Icon(Icons.delete, color: context.palette.red),
                                  onPressed: (_selectedIndex >= 0 && _selectedIndex < _entries.length)
                                      ? () async {
                                          final confirm = await showGlassDialog<bool>(
                                            context: context,
                                            builder: (c) => GlassDialog(
                                              title: const Text('Delete entry?'),
                                              content: const Text('Remove this date entry permanently?'),
                                              actions: [
                                                TextButton(onPressed: () => Navigator.of(c).pop(false), child: const Text('No')),
                                                ElevatedButton(onPressed: () => Navigator.of(c).pop(true), child: const Text('Delete')),
                                              ],
                                            ),
                                          );
                                          if (confirm == true) {
                                            // store current index, delete, then update selection after reload
                                            final sel = _selectedIndex;
                                            await _deleteEntry(_entries[sel].date);
                                            // after _deleteEntry -> _loadAll() ran, so _entries updated
                                            setState(() {
                                              _selectedIndex = (_entries.isEmpty ? -1 : sel.clamp(0, _entries.length - 1).toInt());
                                            });
                                          }
                                        }
                                      : null,
                                ),
                              ],
                            ),
                          ] else
                            const SizedBox.shrink(),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }
}