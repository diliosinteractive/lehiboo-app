import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lehiboo/features/auth/presentation/providers/auth_provider.dart';
import 'package:lehiboo/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:lehiboo/features/petit_boo/data/models/tool_schema_dto.dart';
import 'package:lehiboo/features/petit_boo/presentation/widgets/tool_cards/event_list_card.dart';
import 'package:lehiboo/features/search/domain/models/event_filter.dart';
import 'package:lehiboo/l10n/generated/app_localizations.dart';

class _FakeFavoritesRepository implements FavoritesRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _schema = ToolSchemaDto(
  name: 'searchEvents',
  description: 'Search events',
  displayType: 'event_list',
  responseSchema: ToolResponseSchemaDto(
    itemsKey: 'events',
    totalKey: 'total',
  ),
);

Future<void> _pumpEvent(WidgetTester tester, Map<String, dynamic> event) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        isAuthenticatedProvider.overrideWithValue(false),
        authSessionUserIdProvider.overrideWithValue(null),
        favoritesRepositoryProvider.overrideWithValue(
          _FakeFavoritesRepository(),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: EventListCard(
            schema: _schema,
            data: {
              'events': [event],
              'total': 1,
            },
          ),
        ),
      ),
    ),
  );
}

const _favoritesSchema = ToolSchemaDto(
  name: 'getMyFavorites',
  description: 'Favorites',
  displayType: 'event_list',
  responseSchema: ToolResponseSchemaDto(
    itemsKey: 'events',
    totalKey: 'total',
  ),
);

/// Where the app went from Petit Boo, and its router.
typedef _Navigation = ({List<Uri> opened, GoRouter router});

/// Petit Boo pushed over the home screen, as the app does, showing a card with
/// more events than it shows. The screens it can lead to record the location
/// they were opened with.
Future<_Navigation> _pumpPetitBooCard(
  WidgetTester tester, {
  ToolSchemaDto schema = _schema,
  Map<String, dynamic>? filtersApplied,
}) async {
  final opened = <Uri>[];
  Widget destination(GoRouterState state, String label) {
    opened.add(state.uri);
    return Scaffold(body: Text(label));
  }

  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const Scaffold(body: Text('Accueil')),
      ),
      GoRoute(
        path: '/petit-boo',
        builder: (context, state) => Scaffold(
          body: EventListCard(
            schema: schema,
            data: {
              'events': [
                for (var i = 0; i < 10; i++) {'title': 'Event $i'},
              ],
              'total': 10,
              if (filtersApplied != null) 'filters_applied': filtersApplied,
            },
          ),
        ),
      ),
      GoRoute(
        path: '/search',
        builder: (context, state) => destination(state, 'Recherche'),
      ),
      GoRoute(
        path: '/explore',
        builder: (context, state) => destination(state, 'Explorer'),
      ),
      GoRoute(
        path: '/favorites',
        builder: (context, state) => destination(state, 'Favoris'),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        isAuthenticatedProvider.overrideWithValue(false),
        authSessionUserIdProvider.overrideWithValue(null),
        favoritesRepositoryProvider.overrideWithValue(
          _FakeFavoritesRepository(),
        ),
      ],
      child: MaterialApp.router(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  router.push('/petit-boo');
  await tester.pumpAndSettle();
  return (opened: opened, router: router);
}

/// The filter the search screen builds from the location it was opened with.
EventFilter _searchFilter(Uri location) =>
    eventFilterFromQueryParams(location.queryParameters);

void main() {
  group('Petit Boo search, see all results', () {
    testWidgets('opens the search with its criteria', (tester) async {
      final (:opened, router: _) = await _pumpPetitBooCard(
        tester,
        filtersApplied: {
          'q': 'concert',
          'location': 'Valenciennes',
          'category': 'musique',
          'date_from': '2026-12-05',
          'date_to': '2026-12-06',
          'free_only': true,
        },
      );

      await tester.tap(find.text('Voir tous les résultats'));
      await tester.pumpAndSettle();

      expect(opened, hasLength(1));
      final filter = _searchFilter(opened.single);
      expect(filter.searchQuery, 'concert');
      expect(filter.citySlug, 'Valenciennes');
      expect(filter.categoriesSlugs, ['musique']);
      expect(filter.dateFilterType, DateFilterType.custom);
      expect(filter.startDate, DateTime(2026, 12, 5));
      expect(filter.endDate, DateTime(2026, 12, 6));
      expect(filter.onlyFree, isTrue);
    });

    testWidgets('keeps a paid-only search paid-only', (tester) async {
      final (:opened, router: _) = await _pumpPetitBooCard(
        tester,
        filtersApplied: {'location': 'Lille', 'price_type': 'paid'},
      );

      await tester.tap(find.text('Voir tous les résultats'));
      await tester.pumpAndSettle();

      final filter = _searchFilter(opened.single);
      expect(filter.citySlug, 'Lille');
      expect(filter.priceFilterType, PriceFilterType.paid);
      expect(filter.onlyFree, isFalse);
    });

    testWidgets('leaves out criteria the search screen has no filter for', (
      tester,
    ) async {
      final (:opened, router: _) = await _pumpPetitBooCard(
        tester,
        filtersApplied: {
          'location': 'Lille',
          'free_only': false,
          'q': '  ',
          'unknown': 'x',
        },
      );

      await tester.tap(find.text('Voir tous les résultats'));
      await tester.pumpAndSettle();

      expect(opened.single.queryParameters, {'location': 'Lille'});
    });

    testWidgets('goes back to Petit Boo from the results', (tester) async {
      final (:opened, :router) = await _pumpPetitBooCard(
        tester,
        filtersApplied: {'location': 'Lille'},
      );

      await tester.tap(find.text('Voir tous les résultats'));
      await tester.pumpAndSettle();
      expect(find.text('Recherche'), findsOneWidget);
      expect(opened.single.path, '/search');

      // The system back button.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Voir tous les résultats'), findsOneWidget);
      expect(find.text('Accueil'), findsNothing);
    });
  });

  group('Petit Boo favorites, view all', () {
    testWidgets('opens the favorites and goes back to Petit Boo', (
      tester,
    ) async {
      final (:opened, router: _) = await _pumpPetitBooCard(
        tester,
        schema: _favoritesSchema,
      );

      await tester.tap(find.text('Voir les 10 événements'));
      await tester.pumpAndSettle();
      expect(opened.single.path, '/favorites');

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Voir les 10 événements'), findsOneWidget);
    });
  });

  group('Petit Boo event discovery pricing', () {
    testWidgets('shows Gratuit from discovery_pricing_type', (tester) async {
      await _pumpEvent(tester, {
        'title': 'Free discovery',
        'booking_mode': 'discovery',
        'discovery_pricing_type': 'free',
        'is_free': false,
      });

      expect(find.text('Gratuit'), findsOneWidget);
    });

    testWidgets('does not use a contradictory generic free flag', (
      tester,
    ) async {
      await _pumpEvent(tester, {
        'title': 'Paid discovery',
        'bookingMode': 'discovery',
        'discoveryPricingType': 'paid',
        'is_free': true,
        'price_from': 0,
      });

      expect(find.text('Gratuit'), findsNothing);
    });
  });
}
