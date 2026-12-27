/// The cards of the home page, in their default order.
enum HomeCard {
  burned('Calories burned'),
  eaten('Calories eaten'),
  weight('Weight'),
  plan('Plan of the day'),
  recommendation('What to lift next');

  final String label;

  const HomeCard(this.label);

  /// Reads an order saved with [encode]. Cards it doesn't know about come last.
  static List<HomeCard> decode(String? order) {
    final byName = values.asNameMap();
    return {...?order?.split(',').map((name) => byName[name]).nonNulls, ...values}.toList();
  }

  static String encode(List<HomeCard> order) => [for (final card in order) card.name].join(',');
}
