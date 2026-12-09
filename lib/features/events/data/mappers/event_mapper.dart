import '../../../../core/l10n/l10n.dart';
import '../../domain/entities/event.dart';
import '../../domain/entities/event_submodels.dart';
import '../../domain/utils/slot_timing.dart';
import '../models/event_dto.dart';

typedef EventSchedule = ({DateTime start, DateTime end});

class EventMapper {
  /// Maps a list for display, dropping the events with no date at all:
  /// a card must never show the time the list was loaded as its date.
  static List<Event> toEvents(Iterable<EventDto> dtos, {DateTime? now}) {
    final clock = now ?? DateTime.now();
    return [
      for (final dto in dtos)
        if (scheduleOf(dto, now: clock) != null) toEvent(dto, now: clock),
    ];
  }

  /// The event's dates: its `dates` block, else the slot to show from its
  /// `slots` (the earliest not ended, else the latest). Null when neither
  /// gives a date.
  static EventSchedule? scheduleOf(EventDto dto, {DateTime? now}) {
    return _scheduleFromDates(dto.dates) ??
        _scheduleFromSlots(dto.slots, now ?? DateTime.now());
  }

  static Event toEvent(EventDto dto, {DateTime? now}) {
    final clock = now ?? DateTime.now();
    // Single-event screens still need an Event; lists drop these (toEvents).
    final schedule = scheduleOf(dto, now: clock);
    final startDate = schedule?.start ?? clock;
    final endDate = schedule?.end ?? clock;

    // Determine price type from pricing object
    PriceType priceType = PriceType.paid;
    if (dto.pricing?.isFree == true) {
      priceType = PriceType.free;
    } else if (dto.pricing?.min == dto.pricing?.max) {
      priceType = PriceType.paid;
    } else {
      priceType = PriceType.variable;
    }

    // Resolve primary category: prefer primaryCategory (mobile v2),
    // then categories[] with is_primary flag, then legacy category field.
    EventCategoryDto? resolvedCategory = dto.primaryCategory;
    if (resolvedCategory == null &&
        dto.categories != null &&
        dto.categories!.isNotEmpty) {
      resolvedCategory = dto.categories!.cast<EventCategoryDto?>().firstWhere(
            (c) => c?.isPrimary == true,
            orElse: () => dto.categories!.first,
          );
    }
    resolvedCategory ??= dto.category;

    EventCategory category = EventCategory.other;
    if (resolvedCategory != null) {
      category = _parseCategorySlug(resolvedCategory.slug);
    }

    final venueName = _firstNonEmpty(
      dto.location?.venueName,
      dto.venueName,
    );
    final venueAddress = _firstNonEmpty(
      dto.location?.address,
      dto.venueAddress,
    );
    final city = _firstNonEmpty(
      dto.location?.city,
      dto.city,
    );
    final postalCode = _firstNonEmpty(
      dto.location?.postalCode,
      dto.postalCode,
    );
    final country = _firstNonEmpty(
      dto.country,
      dto.location?.country,
    );

    // Get featured image URL (prefer large or full from featuredImage, fallback to thumbnail)
    String? imageUrl;
    if (dto.featuredImage != null) {
      imageUrl = dto.featuredImage!.large ??
          dto.featuredImage!.full ??
          dto.featuredImage!.medium ??
          dto.featuredImage!.thumbnail;
    }
    // Fallback to thumbnail field (used by organizer events API)
    imageUrl ??= dto.thumbnail;

    // Collect all images (featured + gallery)
    final allImages = <String>{};
    if (imageUrl != null) allImages.add(imageUrl);
    if (dto.gallery != null) {
      allImages.addAll(dto.gallery!);
    }

    // Ticket Mapping Logic: Prefer "tickets" (V2), fallback to "ticketTypes" (Legacy)
    // Filter only Map elements to avoid cast errors if API returns unexpected types
    List<Ticket> mappedTickets = [];
    if (dto.tickets != null && dto.tickets!.isNotEmpty) {
      mappedTickets = dto.tickets!
          .whereType<Map<String, dynamic>>()
          .map((e) => Ticket.fromJson(e))
          .toList();
    } else if (dto.ticketTypes != null && dto.ticketTypes!.isNotEmpty) {
      mappedTickets = dto.ticketTypes!
          .whereType<Map<String, dynamic>>()
          .map((e) => Ticket.fromJson(e))
          .toList();
    }

    // TimeSlot Parsing safely
    TimeSlotConfig? timeSlots;
    if (dto.timeSlots != null) {
      try {
        timeSlots = TimeSlotConfig.fromJson(dto.timeSlots!);
      } catch (e) {
        timeSlots = null;
      }
    }

    // Parse mobile v2 top-level slots[] into CalendarDateSlot list
    List<CalendarDateSlot> mobileSlots = [];
    if (dto.slots != null && dto.slots!.isNotEmpty) {
      mobileSlots = dto.slots!
          .whereType<Map>()
          .map((e) => _parseSlotFromMobileFormat(Map<String, dynamic>.from(e)))
          .toList();
    }

    final hasDirectBooking = dto.bookingMode != null
        ? dto.bookingMode != 'discovery'
        : !dto.isDiscovery && dto.discoveryPricingType == null;
    final pricingMin = dto.pricing?.min;
    final shouldUsePriceFrom =
        !hasDirectBooking && (pricingMin == null || pricingMin <= 0);
    final mappedMinPrice =
        shouldUsePriceFrom ? dto.priceFrom ?? pricingMin : pricingMin;
    final allInclusivePriceFrom = hasDirectBooking
        ? dto.allInclusivePriceFrom ?? dto.pricing?.allInclusiveMin
        : null;
    double? mappedPrice;
    if (dto.pricing != null && dto.pricing!.min == dto.pricing!.max) {
      mappedPrice =
          hasDirectBooking || dto.pricing!.min > 0 || dto.priceFrom == null
              ? dto.pricing!.min
              : dto.priceFrom;
    } else if (!hasDirectBooking && dto.pricing == null) {
      mappedPrice = dto.priceFrom;
    }

    return Event(
      id: dto.uuid ?? dto.id.toString(),
      slug: dto.slug,
      title: dto.title,
      description: dto.excerpt ?? '',
      fullDescription: dto.fullDescription ?? dto.content,
      shortDescription: _truncateDescription(dto.excerpt ?? ''),
      category: category,
      targetAudiences: _resolveTargetAudiences(dto),
      startDate: startDate,
      endDate: endDate,
      venue: venueName ?? '',
      address: venueAddress ?? '',
      city: city ?? '',
      postalCode: postalCode ?? '',
      latitude: dto.location?.lat ?? 0.0,
      longitude: dto.location?.lng ?? 0.0,
      distance: null,
      images: allImages.toList(),
      coverImage: imageUrl ?? (allImages.isNotEmpty ? allImages.first : null),
      priceType: priceType,
      price: mappedPrice,
      minPrice: mappedMinPrice,
      maxPrice: dto.pricing?.max,
      allInclusivePriceFrom: allInclusivePriceFrom,
      allInclusiveMaxPrice:
          hasDirectBooking ? dto.pricing?.allInclusiveMax : null,
      priceDetails: hasDirectBooking ? null : dto.pricing?.display,
      isIndoor: dto.venueType?.toLowerCase() != 'outdoor',
      isOutdoor: dto.venueType?.toLowerCase() != 'indoor',
      tags: dto.tags ?? [],
      organizerId: _resolveOrganizerIdentifier(dto.organizer),
      organizerName: dto.organizer?.name ?? '',
      organizerLogo: dto.organizer?.logo ?? dto.organizer?.avatar,
      organizerDescription: dto.organizer?.description,
      organizerIsPlatform: dto.organizer?.isPlatform ?? false,
      organizerVerified: dto.organizer?.verified ?? false,
      organizerEventsCount: dto.organizer?.eventsCount,
      organizerFollowersCount: dto.organizer?.followersCount,
      organizerVenueTypes: dto.organizer?.venueTypes ?? const [],
      organizerAllowPublicContact: dto.organizer?.allowPublicContact ?? false,
      isFavorite: dto.isFavorite,
      isMembersOnly: dto.isMembersOnly,
      isFeatured: dto.isFeatured,
      isRecommended: false,
      status: _determineStatus(startDate, endDate),
      hasDirectBooking: hasDirectBooking,
      discoveryPricingType: dto.discoveryPricingType,
      createdAt: _tryParseDateTime(dto.createdAt) ?? DateTime.now(),
      updatedAt: _tryParseDateTime(dto.updatedAt) ?? DateTime.now(),
      views: 0,
      rating: null,
      reviewsCount: null,
      availableSeats: dto.availability?.spotsRemaining,
      totalSeats: dto.availability?.totalCapacity,
      tickets: mappedTickets,
      timeSlots: timeSlots,
      calendar: _resolveCalendar(dto.calendar, mobileSlots),
      recurrence: dto.recurrence != null
          ? RecurrenceConfig.fromJson(dto.recurrence!)
          : null,
      duration: dto.dates?.durationMinutes != null
          ? Duration(minutes: dto.dates!.durationMinutes!)
          : null,
      extraServices: dto.extraServices
              ?.whereType<Map<String, dynamic>>()
              .map((e) => ExtraService.fromJson(e))
              .toList() ??
          [],
      indicativePrices: dto.indicativePrices
              ?.whereType<Map<String, dynamic>>()
              .map((e) => IndicativePrice.fromJson(e))
              .toList() ??
          [],
      coupons: dto.coupons
              ?.whereType<Map<String, dynamic>>()
              .map((e) => Coupon.fromJson(e))
              .toList() ??
          [],
      seatConfig:
          dto.seatConfig != null ? SeatConfig.fromJson(dto.seatConfig!) : null,
      externalBooking: dto.externalBooking != null
          ? ExternalBooking.fromJson(dto.externalBooking!)
          : null,
      eventTypeTerm: dto.eventTag != null
          ? TaxonomyTerm.fromJson(dto.eventTag!)
          : dto.eventType != null
              ? TaxonomyTerm.fromJson(dto.eventType!)
              : null,
      targetAudienceTerms: _resolveTargetAudienceTerms(dto),
      allCategoryNames: _resolveAllCategoryNames(dto),
      thematiqueName:
          dto.thematique?.name.isNotEmpty == true ? dto.thematique!.name : null,
      themeNames: dto.themes,
      emotionNames: dto.emotions,

      // RICH CONTENT MAPPING
      locationDetails: _resolveLocationDetails(dto),
      coOrganizers: dto.coOrganizers
              ?.map((e) => CoOrganizer(
                    id: e.id.toString(),
                    name: e.name,
                    role: e.role,
                    imageUrl: e.logo,
                    url: e.profileUrl,
                  ))
              .toList() ??
          [],
      socialMedia: dto.socialMedia != null
          ? SocialMediaConfig.fromJson(dto.socialMedia!)
          : null,
      rawCategorySlug: resolvedCategory?.slug,
      venueDetails:
          dto.venueData != null ? EventVenue.fromJson(dto.venueData!) : null,
      creationSource: dto.creationSource,
      originalOrganizerName: dto.originalOrganizerName,
      relatedEvents: _mapRelatedEvents(
        dto,
        fallbackVenue: venueName,
        fallbackCity: city,
      ),

      // HOME_FEED §4 — surface raw spec fields for downstream UI.
      version: dto.version,
      timezone: dto.timezone,
      calendarMode: dto.calendarMode,
      eventTypeMode: dto.eventTypeMode,
      country: country,
      addressSource: dto.addressSource,
      venueId: dto.venueId,
      capacityGlobal: dto.capacityGlobal,
      availabilityStatus: dto.availability?.status,
      saleStartAt: _tryParseDateTime(dto.saleStartAt),
      saleEndAt: _tryParseDateTime(dto.saleEndAt),
      allowCancellation: dto.allowCancellation,
      cancelBeforeHours: dto.cancelBeforeHours,
      vendorCancellationPolicy: dto.vendorCancellationPolicy,
      generateQrCodes: dto.generateQrCodes,
      publicationStatus: dto.status,
      visibility: dto.visibility,
      isPasswordProtected: dto.isPasswordProtected,
      hasPassword: dto.hasPassword,
      publishedAt: _tryParseDateTime(dto.publishedAt),
      scheduledPublishAt: _tryParseDateTime(dto.scheduledPublishAt),
      isActive: dto.isActive,
      isOnSale: dto.isOnSale,
      isLive: dto.isLive,
      canAcceptBookings: dto.canAcceptBookings,
      canAcceptDiscovery: dto.canAcceptDiscovery,
      isDiscovery: dto.isDiscovery,
      participationCount: dto.participationCount,
      isParticipating: dto.isParticipating,
      isEnded: dto.isEnded,
      externalTicketingUrl: dto.externalTicketingUrl,
    );
  }

  static List<Event> _mapRelatedEvents(
    EventDto dto, {
    String? fallbackVenue,
    String? fallbackCity,
  }) {
    final related = dto.relatedEvents;
    if (related == null || related.isEmpty) return const [];

    final currentId = dto.uuid ?? dto.id.toString();
    return related.where((item) {
      final id = _firstNonEmpty(item.uuid, item.id);
      return id != null &&
          item.slug.trim().isNotEmpty &&
          item.title.trim().isNotEmpty &&
          id != currentId &&
          item.slug != dto.slug;
    }).map((item) {
      final imageUrl = _firstNonEmpty(item.featuredImage, item.coverImage);
      return Event.minimal(
        id: _firstNonEmpty(item.uuid, item.id)!,
        slug: item.slug,
        title: item.title,
        venue: fallbackVenue ?? '',
        city: fallbackCity ?? '',
        images: imageUrl == null ? const [] : [imageUrl],
      );
    }).toList(growable: false);
  }

  static DateTime? _tryParseDateTime(String? value) {
    if (value == null || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }

  static String? _firstNonEmpty(String? primary, String? fallback) {
    final primaryTrimmed = primary?.trim();
    if (primaryTrimmed != null && primaryTrimmed.isNotEmpty) {
      return primaryTrimmed;
    }

    final fallbackTrimmed = fallback?.trim();
    if (fallbackTrimmed != null && fallbackTrimmed.isNotEmpty) {
      return fallbackTrimmed;
    }

    return null;
  }

  static EventCategory _parseCategorySlug(String slug) {
    switch (slug.toLowerCase()) {
      case 'spectacle':
      case 'show':
        return EventCategory.show;
      case 'atelier':
      case 'workshop':
        return EventCategory.workshop;
      case 'sport':
        return EventCategory.sport;
      case 'culture':
        return EventCategory.culture;
      case 'marche':
      case 'market':
        return EventCategory.market;
      case 'loisirs':
      case 'leisure':
        return EventCategory.leisure;
      case 'plein-air':
      case 'outdoor':
        return EventCategory.outdoor;
      case 'interieur':
      case 'indoor':
        return EventCategory.indoor;
      case 'festival':
        return EventCategory.festival;
      case 'exposition':
      case 'exhibition':
        return EventCategory.exhibition;
      case 'concert':
      case 'musique':
        return EventCategory.concert;
      case 'theatre':
      case 'theater':
        return EventCategory.theater;
      case 'cinema':
        return EventCategory.cinema;
      default:
        return EventCategory.other;
    }
  }

  static String _resolveOrganizerIdentifier(EventOrganizerDto? organizer) {
    if (organizer == null) return '';

    // Mobile v2: prefer uuid, then slug
    if (organizer.uuid != null && organizer.uuid!.isNotEmpty) {
      return organizer.uuid!;
    }
    if (organizer.slug != null && organizer.slug!.isNotEmpty) {
      return organizer.slug!;
    }

    // Legacy: extract from profile_url path, then fall back to int id
    final profileUrl = organizer.profileUrl?.trim();
    if (profileUrl != null && profileUrl.isNotEmpty) {
      final uri = Uri.tryParse(profileUrl);
      if (uri != null && uri.pathSegments.isNotEmpty) {
        return uri.pathSegments.last;
      }
      return profileUrl;
    }

    if (organizer.id > 0) {
      return organizer.id.toString();
    }

    return '';
  }

  static EventStatus _determineStatus(DateTime startDate, DateTime endDate) {
    final now = DateTime.now();
    if (now.isBefore(startDate)) {
      return EventStatus.upcoming;
    } else if (now.isAfter(endDate)) {
      return EventStatus.completed;
    } else {
      return EventStatus.ongoing;
    }
  }

  static String _truncateDescription(String description,
      {int maxLength = 150}) {
    if (description.length <= maxLength) return description;
    return '${description.substring(0, maxLength)}...';
  }

  /// Merges three sources of service data into LocationDetails:
  /// 1. Root-level `services` map (new mobile format — highest priority)
  /// 2. `venue.services` map (venue infrastructure)
  /// 3. Legacy `organizer.practicalInfo` (old format fallback)
  static LocationDetails? _resolveLocationDetails(EventDto dto) {
    final practicalInfo = dto.organizer?.practicalInfo;

    // Parse root-level services — API sends either:
    //   nested: { "services": {...}, "accessibility": {...} }
    //   flat:   { "restauration": true, "parking": true, ... }
    Map<String, dynamic>? flatServices;
    Map<String, dynamic>? accessibilityMap;
    if (dto.services != null) {
      if (dto.services!['services'] is Map) {
        flatServices = Map<String, dynamic>.from(dto.services!['services']);
        if (dto.services!['accessibility'] is Map) {
          accessibilityMap =
              Map<String, dynamic>.from(dto.services!['accessibility']);
        }
      } else {
        flatServices = dto.services;
      }
    }

    // Venue services (from the venue object)
    final venueServicesRaw = dto.venueData?['services'];
    final venueServices = venueServicesRaw is Map
        ? Map<String, dynamic>.from(venueServicesRaw)
        : null;

    // Merge: event services override venue services
    final allServices = <String, dynamic>{
      ...?venueServices,
      ...?flatServices,
    };

    bool isTrue(dynamic v) => v == true || v == 1 || v == '1';

    final hasParking =
        isTrue(allServices['parking']) || practicalInfo?.stationnement != null;
    final hasFood = isTrue(allServices['restauration']) ||
        practicalInfo?.restauration == true;
    final hasDrinks = isTrue(allServices['bar']) ||
        isTrue(allServices['boisson']) ||
        practicalInfo?.boisson == true;
    final hasWifi = isTrue(allServices['wifi']);
    final hasTransport = isTrue(allServices['transport']);
    final hasPmr = (accessibilityMap?.values.any(isTrue) == true) ||
        practicalInfo?.pmr == true;

    // Collect remaining services not handled by dedicated fields
    const handledKeys = {
      'parking',
      'restauration',
      'bar',
      'boisson',
      'wifi',
      'transport'
    };
    final otherServices = allServices.entries
        .where((e) => !handledKeys.contains(e.key) && isTrue(e.value))
        .map((e) => e.key)
        .toList();

    // Collect individual accessibility features
    final accessibilityFeatures = accessibilityMap?.entries
            .where((e) => isTrue(e.value))
            .map((e) => e.key)
            .toList() ??
        <String>[];

    final parking = hasParking
        ? RichInfoConfig(
            description: practicalInfo?.stationnement ??
                cachedAppLocalizations().eventParkingAvailableFallback)
        : null;
    final food = hasFood
        ? AccessibilityConfig(
            available: true, note: practicalInfo?.restaurationInfos)
        : null;
    final drinks = hasDrinks
        ? AccessibilityConfig(
            available: true, note: practicalInfo?.boissonInfos)
        : null;
    final pmr = hasPmr
        ? AccessibilityConfig(available: true, note: practicalInfo?.pmrInfos)
        : null;
    final wifi = hasWifi ? const AccessibilityConfig(available: true) : null;
    final transport = hasTransport
        ? RichInfoConfig(
            description:
                cachedAppLocalizations().eventTransportAvailableFallback)
        : null;

    if (parking == null &&
        food == null &&
        drinks == null &&
        pmr == null &&
        wifi == null &&
        transport == null &&
        otherServices.isEmpty &&
        accessibilityFeatures.isEmpty) {
      return null;
    }

    return LocationDetails(
      parking: parking,
      transport: transport,
      pmr: pmr,
      food: food,
      drinks: drinks,
      wifi: wifi,
      otherServices: otherServices,
      accessibilityFeatures: accessibilityFeatures,
    );
  }

  /// Collect all category names from the DTO (mobile v2 categories list, then legacy)
  static List<String> _resolveAllCategoryNames(EventDto dto) {
    if (dto.categories != null && dto.categories!.isNotEmpty) {
      return dto.categories!
          .where((c) => c.name.isNotEmpty)
          .map((c) => c.name)
          .toList();
    }
    if (dto.primaryCategory != null && dto.primaryCategory!.name.isNotEmpty) {
      return [dto.primaryCategory!.name];
    }
    if (dto.category != null && dto.category!.name.isNotEmpty) {
      return [dto.category!.name];
    }
    return [];
  }

  /// Resolve target audience terms from API data (prefer plural, fallback singular)
  static List<TaxonomyTerm> _resolveTargetAudienceTerms(EventDto dto) {
    final source = dto.targetAudiences ?? dto.targetAudience;
    if (source == null || source.isEmpty) return [];
    return source
        .whereType<Map<String, dynamic>>()
        .map((e) => TaxonomyTerm.fromJson(e))
        .toList();
  }

  /// Derive EventAudience enum list from API target audience data
  static List<EventAudience> _resolveTargetAudiences(EventDto dto) {
    final terms = _resolveTargetAudienceTerms(dto);
    if (terms.isEmpty) return const [EventAudience.all];

    final audiences = terms
        .map((t) {
          switch (t.slug.toLowerCase()) {
            case 'familles':
            case 'famille':
            case 'families':
              return EventAudience.family;
            case 'enfants':
            case 'children':
              return EventAudience.children;
            case 'adolescents':
            case 'ados':
            case 'teenagers':
              return EventAudience.teenagers;
            case 'adultes':
            case 'adults':
              return EventAudience.adults;
            case 'seniors':
              return EventAudience.seniors;
            default:
              return EventAudience.all;
          }
        })
        .toSet()
        .toList();

    return audiences.isNotEmpty ? audiences : const [EventAudience.all];
  }

  /// The `dates` block as a schedule, or null when it has no readable
  /// start date. Same parsing as before when the start date is readable.
  static EventSchedule? _scheduleFromDates(EventDatesDto? dates) {
    final rawStart = dates?.startDate;
    if (dates == null || rawStart == null || rawStart.isEmpty) return null;
    var start = DateTime.tryParse(rawStart);
    if (start == null) return null;

    final rawEnd = dates.endDate;
    var end = rawEnd != null && rawEnd.isNotEmpty
        ? DateTime.tryParse(rawEnd) ?? start
        : start;

    start = _withClockTime(start, dates.startTime);
    end = _withClockTime(end, dates.endTime);
    return (start: start, end: end);
  }

  static DateTime _withClockTime(DateTime date, String? time) {
    final parts = time?.split(':');
    if (parts == null || parts.length < 2) return date;
    return DateTime(
      date.year,
      date.month,
      date.day,
      int.tryParse(parts[0]) ?? 0,
      int.tryParse(parts[1]) ?? 0,
    );
  }

  /// The slot a card should show: the earliest one not ended, else the
  /// latest one. Slots without a readable date are ignored rather than
  /// dated today.
  static EventSchedule? _scheduleFromSlots(List<dynamic>? slots, DateTime now) {
    final timings = [
      for (final raw in slots ?? const [])
        if (raw is Map &&
            DateTime.tryParse(raw['date']?.toString() ?? '') != null)
          calendarSlotTiming(
            _parseSlotFromMobileFormat(Map<String, dynamic>.from(raw)),
          ),
    ].nonNulls.toList();
    if (timings.isEmpty) return null;

    final notEnded = timings.where((timing) => !timing.hasEnded(now)).toList();
    final shown = notEnded.isNotEmpty
        ? notEnded.reduce((a, b) => b.startsAt.isBefore(a.startsAt) ? b : a)
        : timings.reduce((a, b) => b.runsUntil.isAfter(a.runsUntil) ? b : a);
    return (start: shown.start, end: shown.end ?? shown.start);
  }

  /// Parse a slot from the mobile v2 format into CalendarDateSlot
  static CalendarDateSlot _parseSlotFromMobileFormat(
      Map<String, dynamic> json) {
    return CalendarDateSlot.fromJson(<String, dynamic>{
      'id': json['uuid']?.toString() ?? json['id']?.toString() ?? '',
      'date': json['date']?.toString() ?? '',
      'end_date': json['end_date'],
      'start_time': json['start_time'],
      'end_time': json['end_time'],
      'time_kind': json['time_kind'],
      // Offset-aware: what timing compares with now, whatever the phone's
      // timezone. The date and times above are the venue's wall clock.
      'start_datetime': json['start_datetime'],
      'end_datetime': json['end_datetime'],
      'spots_remaining': json['available_capacity'] ?? json['spots_remaining'],
      'total_capacity': json['capacity'] ?? json['total_capacity'],
    });
  }

  /// Resolve calendar config: prefer legacy calendar map, fallback to mobile slots
  static CalendarConfig? _resolveCalendar(
    Map<String, dynamic>? legacyCalendarMap,
    List<CalendarDateSlot> mobileSlots,
  ) {
    if (legacyCalendarMap != null) {
      return CalendarConfig.fromJson(legacyCalendarMap);
    }
    if (mobileSlots.isNotEmpty) {
      return CalendarConfig(type: 'manual', dateSlots: mobileSlots);
    }
    return null;
  }
}
