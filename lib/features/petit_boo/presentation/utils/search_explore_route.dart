/// The Explore route listing every event that matches a Petit Boo search.
///
/// Petit Boo sends the criteria it searched with as `filters_applied`, named
/// as `/events/search` names them. Explore reads its filter from the route's
/// query (`eventFilterFromQueryParams`) under the same names, except the text
/// search. Criteria Explore has no filter for are left out.
String exploreRouteForSearch(Object? filtersApplied) {
  final query = <String, String>{};
  if (filtersApplied is Map) {
    for (final MapEntry(:key, :value) in filtersApplied.entries) {
      final name = _exploreQueryNames[key];
      final text = _queryValue(value);
      if (name != null && text != null) query[name] = text;
    }
  }
  return Uri(
    path: '/explore',
    queryParameters: query.isEmpty ? null : query,
  ).toString();
}

/// `/events/search` criteria → Explore query names.
const _exploreQueryNames = {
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
