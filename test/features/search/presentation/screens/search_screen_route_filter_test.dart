import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lehiboo/core/analytics/analytics_provider.dart';
import 'package:lehiboo/core/analytics/noop_analytics_service.dart';
import 'package:lehiboo/core/providers/shared_preferences_provider.dart';
import 'package:lehiboo/features/alerts/domain/entities/alert.dart';
import 'package:lehiboo/features/alerts/domain/repositories/alerts_repository.dart';
import 'package:lehiboo/features/auth/domain/repositories/auth_repository.dart';
import 'package:lehiboo/features/auth/presentation/providers/auth_provider.dart';
import 'package:lehiboo/features/events/domain/repositories/event_repository.dart';
import 'package:lehiboo/features/search/domain/models/event_filter.dart';
import 'package:lehiboo/features/search/presentation/providers/filter_provider.dart';
import 'package:lehiboo/features/search/presentation/screens/search_screen.dart';
import 'package:lehiboo/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NeverCompletingAuthRepository implements AuthRepository {
  final _result = Completer<bool>();

  @override
  Future<bool> isAuthenticated() => _result.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _GuestAuthNotifier extends AuthNotifier {
  _GuestAuthNotifier(Ref ref) : super(_NeverCompletingAuthRepository(), ref) {
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

class _NoAlertsRepository implements AlertsRepository {
  @override
  Future<List<Alert>> getAlerts() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Every listing is empty: the test is about which filter Explore applies.
class _EmptyEventRepository implements EventRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #getEvents) {
      return Future.value(
        EventsResult(
          events: const [],
          currentPage: 1,
          totalPages: 1,
          totalItems: 0,
          hasNext: false,
          hasPrev: false,
        ),
      );
    }
    return super.noSuchMethod(invocation);
  }
}

/// Explore and the search screen outside the bottom navigation, as
/// `app_router.dart` builds them, plus Petit Boo, which the voice button
/// pushes over the current screen.
GoRouter _router(String initialLocation) => GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/explore',
          builder: (context, state) {
            final params = Map<String, String>.from(state.uri.queryParameters)
              ..remove('openFilter');
            return SearchScreen(
              initialFilter:
                  params.isEmpty ? null : eventFilterFromQueryParams(params),
              searchBarOpensFilters: true,
            );
          },
        ),
        GoRoute(
          path: '/search',
          builder: (context, state) {
            final params = Map<String, String>.from(state.uri.queryParameters)
              ..remove('openFilter');
            return SearchScreen(
              initialFilter:
                  params.isEmpty ? null : eventFilterFromQueryParams(params),
            );
          },
        ),
        GoRoute(
          path: '/petit-boo',
          builder: (context, state) => const Scaffold(body: Text('Petit Boo')),
        ),
      ],
    );

Future<(GoRouter, ProviderContainer)> _pumpExplore(
  WidgetTester tester, {
  String location = '/explore',
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final router = _router(location);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authProvider.overrideWith(_GuestAuthNotifier.new),
        sharedPreferencesProvider.overrideWithValue(prefs),
        analyticsServiceProvider.overrideWithValue(
          const NoopAnalyticsService(),
        ),
        alertsRepositoryProvider.overrideWithValue(_NoAlertsRepository()),
        eventRepositoryProvider.overrideWithValue(_EmptyEventRepository()),
      ],
      child: MaterialApp.router(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  return (router, container);
}

void main() {
  testWidgets(
      'applies the filter of a new Explore location opened over Explore',
      (tester) async {
    final (router, container) = await _pumpExplore(tester);

    router.push('/petit-boo');
    await tester.pumpAndSettle();
    router.go('/explore?search=concert&location=Valenciennes');
    await tester.pumpAndSettle();

    final filter = container.read(eventFilterProvider);
    expect(filter.searchQuery, 'concert');
    expect(filter.citySlug, 'Valenciennes');
  });

  testWidgets('keeps changes made in Explore when its location is unchanged',
      (tester) async {
    final (router, container) = await _pumpExplore(
      tester,
      location: '/explore?search=concert',
    );
    container.read(eventFilterProvider.notifier).setCity('lille', 'Lille');

    router.push('/petit-boo');
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();

    final filter = container.read(eventFilterProvider);
    expect(filter.searchQuery, 'concert');
    expect(filter.citySlug, 'lille');
  });

  testWidgets('shows a Petit Boo search over the chat, and goes back to it',
      (tester) async {
    final (router, container) = await _pumpExplore(
      tester,
      location: '/petit-boo',
    );

    router.push('/search?search=concert&location=Valenciennes');
    await tester.pumpAndSettle();

    final filter = container.read(eventFilterProvider);
    expect(filter.searchQuery, 'concert');
    expect(filter.citySlug, 'Valenciennes');

    // The search screen's own back arrow.
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.text('Petit Boo'), findsOneWidget);
    expect(find.byType(SearchScreen), findsNothing);
  });
}
