/// How many sets and reps to aim for. The warm-up sets are included in the sets.
class RepTarget {
  final int minSets, maxSets;
  final int minReps, maxReps;
  final int minWarmUps, maxWarmUps;

  const RepTarget({
    required this.minSets,
    required this.maxSets,
    required this.minReps,
    required this.maxReps,
    this.minWarmUps = 0,
    this.maxWarmUps = 0,
  });

  /// About how many sets there are without the warm-ups.
  int get workingSets => ((minSets + maxSets - minWarmUps - maxWarmUps) / 2).round().clamp(0, maxSets);

  static final _pattern = RegExp(r'^(\d+)(?:–(\d+))? sets? of (\d+)(?:–(\d+))? reps?'
      r'(?:, including (\d+)(?:–(\d+))? warm-up sets?)?$');

  /// Reads what [toString] writes, such as '3–4 sets of 8–10 reps, including 1 warm-up set'. That
  /// text is what templates and workouts save.
  static RepTarget? tryParse(String? text) {
    final match = text == null ? null : _pattern.firstMatch(text);
    if (match == null) return null;
    int number(int group) => int.parse(match[group] ?? match[group - 1] ?? '0');
    return RepTarget(
      minSets: number(1),
      maxSets: number(2),
      minReps: number(3),
      maxReps: number(4),
      minWarmUps: match[5] == null ? 0 : number(5),
      maxWarmUps: match[5] == null ? 0 : number(6),
    );
  }

  static String _range(int min, int max) => min == max ? '$min' : '$min–$max';

  static String _count(int min, int max, String one) => '${_range(min, max)} ${max == 1 ? one : '${one}s'}';

  @override
  String toString() => '${_count(minSets, maxSets, 'set')} of ${_count(minReps, maxReps, 'rep')}'
      '${maxWarmUps == 0 ? '' : ', including ${_count(minWarmUps, maxWarmUps, 'warm-up set')}'}';
}
