/// The route listing every event that matches a Petit Boo search.
///
/// It is the search screen outside the bottom navigation (`/search`): pushed
/// over Petit Boo, back returns to the chat. Explore is a tab of the bottom
/// navigation, where back returns to the home tab.
///
/// Petit Boo sends the criteria it searched with as `filters_applied`, named
/// as `/events/search` names them. The search screen reads its filter from the
/// route's query (`eventFilterFromQueryParams`) under the same names, except
/// the text search. Criteria it has no filter for are left out.
String searchResultsRoute(Object? filtersApplied) {
  final query = <String, String>{};
  if (filtersApplied is Map) {
    for (final MapEntry(:key, :value) in filtersApplied.entries) {
      final name = _searchQueryNames[key];
      final text = _queryValue(value);
      if (name != null && text != null) query[name] = text;
    }
  }
  return Uri(
    path: '/search',
    queryParameters: query.isEmpty ? null : query,
  ).toString();
}

/// `/events/search` criteria → the search screen's query names.
const _searchQueryNames = {
  'q': 'search',
  'location': 'location',
  'category': 'category',
  'date_from': 'date_from',
  'date_to': 'date_to',
  'free_only': 'free_only',
  'price_type': 'price_type',
};

/// A criterion as a query value, or null when it filters nothing.
String? _queryValue(Object? value) => switch (value) {
      true => '1',
      String() when value.trim().isNotEmpty => value.trim(),
      num() => '$value',
      _ => null,
    };
