import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lehiboo/core/l10n/l10n.dart';
import 'package:lehiboo/core/utils/api_response_handler.dart';
import 'package:lehiboo/core/utils/guest_guard.dart';
import 'package:lehiboo/core/analytics/analytics_provider.dart';
import 'package:lehiboo/core/analytics/analytics_event.dart';
import 'package:lehiboo/features/home/presentation/widgets/event_card.dart';
import 'package:lehiboo/features/alerts/presentation/providers/alerts_provider.dart';
import 'package:lehiboo/features/petit_boo/presentation/providers/engagement_provider.dart';
import 'package:lehiboo/features/petit_boo/presentation/widgets/animated_toast.dart';
import 'package:lehiboo/features/gamification/data/datasources/gamification_api_datasource.dart';
import 'package:lehiboo/core/themes/colors.dart';
import 'package:lehiboo/features/auth/presentation/providers/auth_provider.dart';
import 'package:lehiboo/features/auth/presentation/providers/auth_session_key_provider.dart';
import '../providers/filter_provider.dart';
import '../../domain/models/event_filter.dart';
import '../widgets/airbnb_search_bar.dart';
import '../widgets/airbnb_search_sheet.dart';
import '../widgets/active_filter_chips.dart';
import '../widgets/filter_bottom_sheet.dart';
import '../widgets/save_search_sheet.dart';
import '../utils/search_l10n.dart';

class SearchScreen extends ConsumerStatefulWidget {
  final String? categorySlug;
  final String? city;
  final String? dateFilter;
  final EventFilter? initialFilter;
  final bool autoOpenFilter;
  final bool searchBarOpensFilters;

  const SearchScreen({
    super.key,
    this.categorySlug,
    this.city,
    this.dateFilter,
    this.initialFilter,
    this.autoOpenFilter = false,
    this.searchBarOpensFilters = false,
  });

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final ScrollController _scrollController = ScrollController();
  late String? _lastAuthAccountId;
  int _authIdentityGeneration = 0;
  late final ProviderSubscription<AuthState> _authSubscription;

  /// Signature du dernier filtre pour lequel `search_no_results` a été loggué,
  /// pour ne pas refire l'event à chaque rebuild tant que le filtre est inchangé.
  String? _loggedNoResultsKey;

  /// Loggue `search_no_results` une fois par recherche réelle sans résultat.
  /// Ignore l'état initial (aucun filtre actif) qui réutilise le même widget vide.
  void _maybeLogNoResults(EventFilter filter) {
    if (!filter.hasActiveFilters) return;
    final key = '${filter.searchQuery}|${filter.citySlug ?? ''}|'
        '${filter.categoriesSlugs.join(',')}|${filter.dateFilterType != null}';
    if (key == _loggedNoResultsKey) return;
    _loggedNoResultsKey = key;
    ref.read(analyticsServiceProvider).logEvent(
      AnalyticsEvent.searchNoResults,
      params: {
        AnalyticsParam.query: filter.searchQuery,
        AnalyticsParam.citySlug: filter.citySlug ?? 'none',
        AnalyticsParam.categories: filter.categoriesSlugs.join(','),
        AnalyticsParam.hasDateFilter: filter.dateFilterType != null,
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _lastAuthAccountId = _authenticatedAccountId(ref.read(authProvider));
    _authSubscription = ref.listenManual<AuthState>(
      authProvider,
      (_, next) {
        final nextAccountId = _authenticatedAccountId(next);
        if (nextAccountId == _lastAuthAccountId) return;
        _lastAuthAccountId = nextAccountId;
        _authIdentityGeneration++;
        _loggedNoResultsKey = null;
      },
    );
    final initialSessionGeneration = _authIdentityGeneration;

    // Initialize filters if provided
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || initialSessionGeneration != _authIdentityGeneration) {
        return;
      }
      final filterNotifier = ref.read(eventFilterProvider.notifier);
      if (widget.initialFilter != null) {
        _applyInitialFilter(widget.initialFilter!);
      } else if (widget.categorySlug != null ||
          widget.city != null ||
          widget.dateFilter != null) {
        filterNotifier.resetAll();

        if (widget.categorySlug != null) {
          filterNotifier.addCategory(widget.categorySlug!);
          _trackCategoryView(widget.categorySlug!);
        }
        if (widget.city != null) {
          final cityName =
              widget.city![0].toUpperCase() + widget.city!.substring(1);
          filterNotifier.setCity(widget.city!, cityName);
        }
        switch (widget.dateFilter) {
          case 'today':
            filterNotifier.setDateFilter(DateFilterType.today);
            break;
          case 'tomorrow':
            filterNotifier.setDateFilter(DateFilterType.tomorrow);
            break;
          case 'weekend':
            filterNotifier.setDateFilter(DateFilterType.thisWeekend);
            break;
        }
      } else if (widget.searchBarOpensFilters) {
        filterNotifier.resetSortToDefault(persist: false);
      }

      // Auto open filter bottom sheet if requested. Mirror the in-page
      // search bar's branch so /explore?openFilter=true opens the refinement
      // FilterBottomSheet, while /search?openFilter=true keeps opening the
      // AirbnbSearchSheet composer.
      if (widget.autoOpenFilter) {
        if (widget.searchBarOpensFilters) {
          showFilterBottomSheet(context);
        } else {
          _showSearchBottomSheet();
        }
      }
    });
  }

  /// go_router keys Explore's page by its path, query left out: opening
  /// `/explore?…` while Explore is in the stack (under Petit Boo, say) keeps
  /// this state, so [initState] never sees the new filter. Apply it once it
  /// changes. An unchanged filter is a plain rebuild and keeps what the user
  /// changed since.
  @override
  void didUpdateWidget(covariant SearchScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final filter = widget.initialFilter;
    if (filter == null || filter == oldWidget.initialFilter) return;
    // Providers can't change while the tree builds.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _applyInitialFilter(filter);
    });
  }

  void _applyInitialFilter(EventFilter filter) {
    ref.read(eventFilterProvider.notifier).applyFilters(filter);
    if (filter.categoriesSlugs.isNotEmpty) {
      _trackCategoryView(filter.categoriesSlugs.first);
    }
  }

  @override
  void dispose() {
    _authSubscription.close();
    _scrollController.dispose();
    super.dispose();
  }

  String? _authenticatedAccountId(AuthState auth) {
    if (!auth.isAuthenticated) return null;
    final accountId = auth.user?.id.trim();
    return accountId == null || accountId.isEmpty ? null : accountId;
  }

  bool _ownsAuthGeneration(String ownerAccountId, int generation) {
    return _authIdentityGeneration == generation &&
        ref.read(authSessionUserIdProvider) == ownerAccountId;
  }

  /// Crédite l'user (20 H, 1×/catégorie/lifetime, cap 5/jour) à la 1ère
  /// ouverture de la page. Best-effort — silencieux en cas d'échec.
  ///
  /// Plan 05 : toast et update wallet sont gérés globalement par
  /// HibonsUpdateInterceptor (enveloppe `hibons_update` à la racine).
  Future<void> _trackCategoryView(String slug) async {
    final api = ref.read(gamificationApiDataSourceProvider);
    await api.trackCategoryView(slug);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final filteredEventsState = ref.read(filteredEventsProvider);
      filteredEventsState.whenData((data) {
        if (data.hasMore && data.loadMoreError == null) {
          // Debounce/Throttle could be added here if needed, but repository can handle concurrent calls
          // or we can check a local loading flag. For now, rely on repo/provider stability.
          // Better: Check if we are already fetching? The provider is AsyncNotifier,
          // but we don't have an explicit "isLoadingMore" exposed easily in the 'data' part
          // unless we add it to state.
          // We'll trust the logic: if we are at bottom, request next page.
          // The provider build logic handles page increments.

          // Wait, we need to only trigger if NOT already loading.
          // The AsyncValue.isLoading is true when fetching.
          if (!filteredEventsState.isLoading) {
            ref.read(eventFilterProvider.notifier).nextPage();
          }
        }
      });
    }
  }

  void _showSearchBottomSheet() {
    // Ouvre le composant Airbnb-style plein écran unifié
    AirbnbSearchSheet.show(context);
  }

  Future<void> _saveCurrentSearch(BuildContext context,
      {bool isAlert = false}) async {
    final initiatingAccountId = ref.read(authSessionUserIdProvider);
    final initiatingGeneration = _authIdentityGeneration;
    final allowed = await GuestGuard.check(
      context: context,
      ref: ref,
      featureName: context.l10n.guestFeatureSaveSearch,
    );
    if (!allowed) return;
    if (!context.mounted) return;

    final ownerAccountId = ref.read(authSessionUserIdProvider);
    if (ownerAccountId == null ||
        (initiatingAccountId != null &&
            initiatingAccountId != ownerAccountId) ||
        (initiatingAccountId == null
            ? _authIdentityGeneration != initiatingGeneration + 1
            : _authIdentityGeneration != initiatingGeneration)) {
      return;
    }
    final ownerGeneration = _authIdentityGeneration;

    final filter = ref.read(eventFilterProvider);
    final alertsNotifier = ref.read(alertsProvider.notifier);

    // Show the new SaveSearchSheet modal
    final result = await SaveSearchSheet.show(
      context,
      filter: filter,
      ownerAccountId: ownerAccountId,
      isNameAlreadyUsed: alertsNotifier.isNameAlreadyUsed,
    );

    if (result == null ||
        !context.mounted ||
        !_ownsAuthGeneration(ownerAccountId, ownerGeneration) ||
        !identical(ref.read(alertsProvider.notifier), alertsNotifier)) {
      return;
    }

    // Call API via provider with explicit push/email params. The notifier
    // rethrows failures so success feedback is only shown after persistence.
    try {
      await alertsNotifier.createAlert(
        name: result.name,
        filter: filter,
        enablePush: result.enablePush,
        enableEmail: result.enableEmail,
      );
    } catch (error) {
      if (!context.mounted ||
          !_ownsAuthGeneration(ownerAccountId, ownerGeneration) ||
          !identical(ref.read(alertsProvider.notifier), alertsNotifier)) {
        return;
      }
      PetitBooToast.error(
        context,
        ApiResponseHandler.extractError(
          error,
          fallback: context.l10n.searchSaveFailed,
        ),
      );
      return;
    }

    if (!context.mounted ||
        !_ownsAuthGeneration(ownerAccountId, ownerGeneration) ||
        !identical(ref.read(alertsProvider.notifier), alertsNotifier)) {
      return;
    }

    final hasNotifications = result.enablePush || result.enableEmail;
    PetitBooToast.success(
      context,
      hasNotifications
          ? context.l10n.searchSavedAlertCreated(result.name)
          : context.l10n.searchSavedSearchCreated(result.name),
    );
  }

  void _showCreateAlertDialog(BuildContext context) {
    // We can reuse the same logic, passing isAlert: true
    _saveCurrentSearch(context, isAlert: true);
  }

  @override
  Widget build(BuildContext context) {
    final filteredEvents = ref.watch(filteredEventsProvider);
    final filter = ref.watch(eventFilterProvider);
    final renderedEventsSession = ref.watch(authSessionKeyProvider);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // Floating App Bar with Search
            SliverAppBar(
              floating: true,
              snap: true,
              pinned: false,
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.white,
              automaticallyImplyLeading: false,
              expandedHeight: 220, // Increased to fit chips and padding
              collapsedHeight: 220,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () {
                                if (context.canPop()) {
                                  context.pop();
                                } else {
                                  context.go('/');
                                }
                              },
                              icon: const Icon(Icons.arrow_back),
                            ),
                            Text(
                              context.l10n.searchAction,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            // Save Search Button
                            if (filter.hasActiveFilters)
                              Consumer(builder: (context, ref, child) {
                                final alertsAsync = ref.watch(alertsProvider);

                                // Determine if saved
                                // We handle loading/error gracefully by just assuming false if not loaded
                                final isAlreadySaved = alertsAsync.maybeWhen(
                                  data: (alerts) {
                                    final notifier =
                                        ref.read(alertsProvider.notifier);
                                    return notifier.isFilterSaved(filter);
                                  },
                                  orElse: () => false,
                                );

                                if (isAlreadySaved) {
                                  return OutlinedButton(
                                    onPressed:
                                        null, // Disable button if already saved
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      side: BorderSide(
                                          color: Colors.grey[400]!, width: 1),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                      backgroundColor: Colors.grey[100],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.bookmark,
                                            size: 18, color: Colors.grey[500]),
                                        const SizedBox(width: 4),
                                        Text(
                                          context
                                              .l10n.searchAlreadySavedMultiline,
                                          textAlign: TextAlign.start,
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontWeight: FontWeight.w600,
                                            fontSize: 10,
                                            height: 1.1,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }

                                return OutlinedButton(
                                  onPressed: () => _saveCurrentSearch(context),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    side: const BorderSide(
                                        color: HbColors.brandPrimary, width: 1),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8)),
                                    backgroundColor: HbColors.brandPrimary
                                        .withValues(alpha: 0.05),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.bookmark_border,
                                          size: 18,
                                          color: HbColors.brandPrimary),
                                      const SizedBox(width: 4),
                                      Text(
                                        context.l10n.searchSaveSearchMultiline,
                                        textAlign: TextAlign.start,
                                        style: const TextStyle(
                                          color: HbColors.brandPrimary,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 10,
                                          height: 1.1,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Compact Search Bar
                      AirbnbSearchBar(
                        onTap: widget.searchBarOpensFilters
                            ? () => showFilterBottomSheet(context)
                            : _showSearchBottomSheet,
                        onFilterTap: () => showFilterBottomSheet(context),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: ActiveFilterChips(
                padding: EdgeInsets.fromLTRB(20, 4, 20, 12),
              ),
            ),

            // Results section
            filteredEvents.when(
              data: (paginatedData) {
                final activities = paginatedData.activities;

                if (activities.isEmpty) {
                  // Trigger Smart AI Bubble
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    ref
                        .read(petitBooEngagementProvider.notifier)
                        .onSearchEmpty();
                    _maybeLogNoResults(filter);
                  });

                  return SliverFillRemaining(
                    child: _EmptyResults(
                      hasFilters: filter.hasActiveFilters,
                      onClearFilters: () {
                        ref.read(eventFilterProvider.notifier).resetAll();
                      },
                      onCreateAlert: () => _showCreateAlertDialog(context),
                    ),
                  );
                }
                return SliverMainAxisGroup(
                  slivers: _buildResultsSlivers(
                    activities: activities,
                    hasMore: paginatedData.hasMore,
                    totalItems: paginatedData.totalItems,
                    loadMoreError: paginatedData.loadMoreError,
                    filter: filter,
                    context: context,
                    ref: ref,
                    ownerSession: renderedEventsSession,
                  ),
                );
              },
              loading: () {
                // If we have data (previous state), show it with loading at bottom
                // But AsyncNotifier.when default handling often shows loading immediately entirely.
                // We need to handle 'skipLoadingOnReload: true' or check if value exists.

                // Actually, if we are scrolling (pagination), we want to show the list AND the loader.
                // AsyncValue.when(skipLoadingOnReload: true) is not available directly on the method but
                // we can check .hasValue.

                final previousData = filteredEvents.valueOrNull;
                if (previousData != null &&
                    previousData.activities.isNotEmpty) {
                  return SliverMainAxisGroup(
                    slivers: _buildResultsSlivers(
                      activities: previousData.activities,
                      hasMore:
                          true, // If loading, assumption is likely true or just show spinner
                      isLoadingMore: true,
                      totalItems: previousData.totalItems,
                      filter: filter,
                      context: context,
                      ref: ref,
                      ownerSession: renderedEventsSession,
                    ),
                  );
                }

                return const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(
                      color: HbColors.brandPrimary,
                    ),
                  ),
                );
              },
              error: (error, _) => SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 48, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        context.l10n.homeErrorWithMessage(
                          ApiResponseHandler.extractError(error),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => ref.refresh(filteredEventsProvider),
                        child: Text(context.l10n.searchRetry),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildResultsSlivers({
    required List<dynamic> activities,
    required bool hasMore,
    bool isLoadingMore = false,
    Object? loadMoreError,
    required int totalItems,
    required EventFilter filter,
    required BuildContext context,
    required WidgetRef ref,
    required AuthSessionKey ownerSession,
  }) {
    final displayCount = totalItems > 0 ? totalItems : activities.length;
    return [
      // Results header
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                displayCount == 1
                    ? context.l10n.searchResult(displayCount)
                    : context.l10n.searchResultsCount(displayCount),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: HbColors.textDark,
                ),
              ),
              // Sort button
              GestureDetector(
                onTap: () => _showSortOptions(context, ref, filter),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.sort, size: 18, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(
                        context.searchSortOptionLabel(filter.sortBy),
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      // Results grid
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.48,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) => EventCard(
              activity: activities[index],
              ownerSession: ownerSession,
              isCompact: true,
              fillContainer: true,
            ),
            childCount: activities.length,
          ),
        ),
      ),

      // Loading indicator or "Alert Me" button
      if (loadMoreError != null)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
            child: Column(
              children: [
                Text(
                  ApiResponseHandler.extractError(
                    loadMoreError,
                    fallback: context.l10n.searchLoadMoreError,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => ref.invalidate(filteredEventsProvider),
                  icon: const Icon(Icons.refresh),
                  label: Text(context.l10n.commonRetry),
                ),
              ],
            ),
          ),
        )
      else if (hasMore || isLoadingMore)
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: CircularProgressIndicator(
                color: HbColors.brandPrimary,
              ),
            ),
          ),
        )
      else
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
            child: Column(
              children: [
                Text(
                  context.l10n.searchNoMoreResults,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => _showCreateAlertDialog(context),
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: Text(context.l10n.searchAlertNewActivities),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HbColors.accentBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
                const SizedBox(height: 50), // Bottom padding
              ],
            ),
          ),
        ),
    ];
  }

  void _showSortOptions(
      BuildContext context, WidgetRef ref, EventFilter filter) {
    final filterNotifier = ref.read(eventFilterProvider.notifier);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                context.l10n.searchSortBy,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            _SortOption(
              label: context.l10n.searchSortRelevance,
              icon: Icons.auto_awesome,
              isSelected: filter.sortBy == SortOption.relevance,
              onTap: () {
                filterNotifier.setSortOption(SortOption.relevance);
                Navigator.pop(context);
              },
            ),
            _SortOption(
              label: context.l10n.searchSortNewest,
              icon: Icons.fiber_new,
              isSelected: filter.sortBy == SortOption.newest,
              onTap: () {
                filterNotifier.setSortOption(SortOption.newest);
                Navigator.pop(context);
              },
            ),
            _SortOption(
              label: context.l10n.searchSortDateAsc,
              icon: Icons.calendar_today,
              isSelected: filter.sortBy == SortOption.dateAsc,
              onTap: () {
                filterNotifier.setSortOption(SortOption.dateAsc);
                Navigator.pop(context);
              },
            ),
            _SortOption(
              label: context.l10n.searchSortPriceAsc,
              icon: Icons.arrow_upward,
              isSelected: filter.sortBy == SortOption.priceAsc,
              onTap: () {
                filterNotifier.setSortOption(SortOption.priceAsc);
                Navigator.pop(context);
              },
            ),
            _SortOption(
              label: context.l10n.searchSortPriceDesc,
              icon: Icons.arrow_downward,
              isSelected: filter.sortBy == SortOption.priceDesc,
              onTap: () {
                filterNotifier.setSortOption(SortOption.priceDesc);
                Navigator.pop(context);
              },
            ),
            _SortOption(
              label: context.l10n.searchSortPopularity,
              icon: Icons.trending_up,
              isSelected: filter.sortBy == SortOption.popularity,
              onTap: () {
                filterNotifier.setSortOption(SortOption.popularity);
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  final bool hasFilters;
  final VoidCallback onClearFilters;
  final VoidCallback? onCreateAlert;

  const _EmptyResults({
    required this.hasFilters,
    required this.onClearFilters,
    this.onCreateAlert,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 40),
            Icon(
              hasFilters ? Icons.filter_list_off : Icons.search_off,
              size: 80,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 24),
            Text(
              hasFilters
                  ? context.l10n.searchNoResultsForFilters
                  : context.l10n.searchStartTitle,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: HbColors.textDark,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              hasFilters
                  ? context.l10n.searchNoResultsBody
                  : context.l10n.searchStartBody,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            if (hasFilters) ...[
              const SizedBox(height: 24),
              // Créer une alerte
              if (onCreateAlert != null) ...[
                ElevatedButton.icon(
                  onPressed: onCreateAlert,
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: Text(context.l10n.searchAlertNewEvents),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HbColors.accentBlue, // Bleu foncé
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              OutlinedButton.icon(
                onPressed: onClearFilters,
                style: OutlinedButton.styleFrom(
                  foregroundColor: HbColors.brandPrimary,
                  side: const BorderSide(color: HbColors.brandPrimary),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                icon: const Icon(Icons.clear),
                label: Text(context.l10n.searchClearFilters),
              ),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _SortOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _SortOption({
    required this.label,
    required this.icon,
    required this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? HbColors.brandPrimary : Colors.grey,
      ),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? HbColors.brandPrimary : null,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check, color: HbColors.brandPrimary)
          : null,
      onTap: onTap,
    );
  }
}
