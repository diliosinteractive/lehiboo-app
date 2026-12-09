import 'package:freezed_annotation/freezed_annotation.dart';

part 'event_dto.freezed.dart';
part 'event_dto.g.dart';

@freezed
class EventDto with _$EventDto {
  const factory EventDto({
    @JsonKey(fromJson: _parseEventId) required int id,
    @JsonKey(fromJson: _parseStringOrNull) String? uuid, // UUID from API
    @JsonKey(name: 'internal_id', fromJson: _parseIntOrNull)
    int? internalId, // Integer ID from API
    @JsonKey(fromJson: _parseHtmlString) required String title,
    @JsonKey(fromJson: _parseHtmlString) required String slug,
    @JsonKey(fromJson: _parseHtmlString) String? excerpt,
    @JsonKey(fromJson: _parseHtmlString)
    String? content, // Full HTML description (old format)
    @JsonKey(name: 'description', fromJson: _parseHtmlString)
    String? fullDescription, // Full description (new mobile format)
    @JsonKey(name: 'featured_image', fromJson: _parseImage)
    EventImageDto? featuredImage,
    @JsonKey(fromJson: _parseStringOrNull)
    String? thumbnail, // Alternative image field from organizer events API
    @JsonKey(fromJson: _parseGallery)
    List<String>? gallery, // Image gallery URLs
    EventCategoryDto? category,
    ThematiqueDto? thematique, // Main thematique
    EventDatesDto? dates,
    EventLocationDto? location,
    EventPricingDto? pricing,
    EventAvailabilityDto? availability,
    dynamic ratings,
    EventOrganizerDto? organizer,
    @JsonKey(fromJson: _parseStringList) List<String>? tags,
    // New fields for V2 API
    @JsonKey(name: 'ticket_types', fromJson: _parseListOrNull)
    List<dynamic>? ticketTypes,
    @JsonKey(fromJson: _parseListOrNull) List<dynamic>? tickets,
    @JsonKey(name: 'time_slots', fromJson: _parseMapOrNull)
    Map<String, dynamic>? timeSlots,
    @JsonKey(fromJson: _parseMapOrNull) Map<String, dynamic>? calendar,
    @JsonKey(fromJson: _parseMapOrNull) Map<String, dynamic>? recurrence,
    @JsonKey(name: 'extra_services', fromJson: _parseListOrNull)
    List<dynamic>? extraServices,
    @JsonKey(name: 'indicative_prices', fromJson: _parseListOrNull)
    List<dynamic>? indicativePrices,
    @JsonKey(name: 'services', fromJson: _parseMapOrNull)
    Map<String, dynamic>? services,
    @JsonKey(name: 'venue_type', fromJson: _parseStringOrNull)
    String? venueType,
    @JsonKey(name: 'is_featured', fromJson: _parseBool)
    @Default(false)
    bool isFeatured,
    @JsonKey(fromJson: _parseListOrNull) List<dynamic>? coupons,
    @JsonKey(name: 'seat_config', fromJson: _parseMapOrNull)
    Map<String, dynamic>? seatConfig,
    @JsonKey(name: 'external_booking', fromJson: _parseMapOrNull)
    Map<String, dynamic>? externalBooking,
    // Legacy taxonomy term shape (e.g. {id, name, slug}) from the /events API.
    // Coexists with `eventTypeMode` below — they share the JSON key
    // `event_type` and are disambiguated at parse time by value runtime type.
    @JsonKey(
        name: 'event_type',
        readValue: _readEventTypeMap,
        fromJson: _parseMapOrNull,
        includeToJson: false)
    Map<String, dynamic>? eventType,
    // Spec HOME_FEED §4.2: string enum "offline" | "online" | "hybrid".
    @JsonKey(
        name: 'event_type',
        readValue: _readEventTypeString,
        fromJson: _parseStringOrNull,
        includeToJson: false)
    String? eventTypeMode,
    @JsonKey(name: 'event_tag', fromJson: _parseMapOrNull)
    Map<String, dynamic>? eventTag,
    @JsonKey(name: 'target_audience', fromJson: _parseListOrNull)
    List<dynamic>? targetAudience,
    @JsonKey(name: 'target_audiences', fromJson: _parseListOrNull)
    List<dynamic>? targetAudiences,
    @JsonKey(name: 'booking_mode', fromJson: _parseStringOrNull)
    String? bookingMode,
    @JsonKey(name: 'discovery_pricing_type', fromJson: _parseStringOrNull)
    String? discoveryPricingType,

    // Rich Content V2
    @JsonKey(name: 'location_details', fromJson: _parseMapOrNull)
    Map<String, dynamic>? locationDetails,
    @JsonKey(name: 'coorganizers', fromJson: _parseCoOrganizers)
    List<CoOrganizerDto>? coOrganizers,
    @JsonKey(name: 'social_media', fromJson: _parseMapOrNull)
    Map<String, dynamic>? socialMedia,

    // Mobile API v2 fields
    @JsonKey(name: 'primary_category', fromJson: _parseCategoryOrNull)
    EventCategoryDto? primaryCategory,
    @JsonKey(name: 'categories', fromJson: _parseCategoriesList)
    List<EventCategoryDto>? categories,
    @JsonKey(name: 'related_events', fromJson: _parseRelatedEvents)
    List<EventRelatedDto>? relatedEvents,
    @JsonKey(fromJson: _parseListOrNull) List<dynamic>? slots,
    @JsonKey(name: 'venue', fromJson: _parseMapOrNull)
    Map<String, dynamic>? venueData,
    @JsonKey(name: 'creation_source', fromJson: _parseStringOrNull)
    String? creationSource,
    @JsonKey(name: 'original_organizer_name', fromJson: _parseStringOrNull)
    String? originalOrganizerName,
    @JsonKey(fromJson: _parseNamedList) @Default([]) List<String> themes,
    @JsonKey(fromJson: _parseNamedList) @Default([]) List<String> emotions,
    @JsonKey(name: 'is_favorite') @Default(false) bool isFavorite,
    // Spec MEMBERSHIPS_MOBILE_SPEC.md §20: surfaced by both EventResource
    // (snake + camelCase) and MobileEventResource (snake_case only). When
    // true, drives a "Privé 🔒" badge on event cards across all listings.
    @JsonKey(name: 'is_members_only', fromJson: _parseBool)
    @Default(false)
    bool isMembersOnly,

    // ---- HOME_FEED MobileEventResource fields (spec: docs/HOME_FEED_MOBILE_SPEC.md §4) ----

    // §4.1 Identification
    @JsonKey(fromJson: _parseIntOrNull) int? version,

    // §4.2 Scheduling
    @JsonKey(name: 'calendar_mode', fromJson: _parseStringOrNull)
    String? calendarMode,
    @JsonKey(fromJson: _parseStringOrNull) String? timezone,

    // §4.3 Flat venue/location (parallel to nested `location` object)
    @JsonKey(name: 'venue_name', fromJson: _parseStringOrNull)
    String? venueName,
    @JsonKey(name: 'venue_address', fromJson: _parseStringOrNull)
    String? venueAddress,
    @JsonKey(fromJson: _parseStringOrNull) String? city,
    @JsonKey(name: 'postal_code', fromJson: _parseStringOrNull)
    String? postalCode,
    @JsonKey(fromJson: _parseStringOrNull) String? country,
    @JsonKey(name: 'address_source', fromJson: _parseStringOrNull)
    String? addressSource,
    @JsonKey(name: 'venue_id', fromJson: _parseStringOrNull) String? venueId,

    // §4.4 Top-level dates (first slot mirror)
    @JsonKey(name: 'start_date', fromJson: _parseStringOrNull)
    String? startDate,
    @JsonKey(name: 'end_date', fromJson: _parseStringOrNull) String? endDate,

    // §4.5 Top-level pricing
    @JsonKey(name: 'price_from', fromJson: _parseDoubleOrNull)
    double? priceFrom,
    @JsonKey(name: 'all_inclusive_price_from', fromJson: _parseDoubleOrNull)
    double? allInclusivePriceFrom,
    @JsonKey(name: 'is_free', fromJson: _parseBool) @Default(false) bool isFree,

    // §4.6 Capacity (top-level cap)
    @JsonKey(name: 'capacity_global', fromJson: _parseIntOrNull)
    int? capacityGlobal,

    // §4.7 Sale window & cancellation
    @JsonKey(name: 'sale_start_at', fromJson: _parseStringOrNull)
    String? saleStartAt,
    @JsonKey(name: 'sale_end_at', fromJson: _parseStringOrNull)
    String? saleEndAt,
    @JsonKey(name: 'allow_cancellation', fromJson: _parseBool)
    @Default(false)
    bool allowCancellation,
    @JsonKey(name: 'cancel_before_hours', fromJson: _parseIntOrNull)
    int? cancelBeforeHours,
    @JsonKey(name: 'vendor_cancellation_policy', fromJson: _parseStringOrNull)
    String? vendorCancellationPolicy,
    @JsonKey(name: 'generate_qr_codes', fromJson: _parseBool)
    @Default(false)
    bool generateQrCodes,

    // §4.8 Status & flags
    @JsonKey(fromJson: _parseStringOrNull) String? status,
    @JsonKey(fromJson: _parseStringOrNull) String? visibility,
    // Drives the password modal — see spec §4.8 caveat: not the same as `hasPassword`.
    @JsonKey(name: 'is_password_protected', fromJson: _parseBool)
    @Default(false)
    bool isPasswordProtected,
    @JsonKey(name: 'has_password', fromJson: _parseBool)
    @Default(false)
    bool hasPassword,
    @JsonKey(name: 'published_at', fromJson: _parseStringOrNull)
    String? publishedAt,
    @JsonKey(name: 'scheduled_publish_at', fromJson: _parseStringOrNull)
    String? scheduledPublishAt,
    @JsonKey(name: 'is_active', fromJson: _parseBool)
    @Default(true)
    bool isActive,
    @JsonKey(name: 'is_on_sale', fromJson: _parseBool)
    @Default(false)
    bool isOnSale,
    @JsonKey(name: 'is_live', fromJson: _parseBool) @Default(false) bool isLive,

    // §4.9 Booking capabilities
    @JsonKey(name: 'can_accept_bookings', fromJson: _parseBool)
    @Default(false)
    bool canAcceptBookings,
    @JsonKey(name: 'can_accept_discovery', fromJson: _parseBool)
    @Default(false)
    bool canAcceptDiscovery,
    @JsonKey(name: 'is_discovery', fromJson: _parseBool)
    @Default(false)
    bool isDiscovery,
    // §4.9: only present when bookingMode == "discovery".
    @JsonKey(name: 'participation_count', fromJson: _parseIntOrNull)
    int? participationCount,
    @JsonKey(name: 'is_participating', fromJson: _parseBool)
    @Default(false)
    bool isParticipating,
    @JsonKey(name: 'is_ended', fromJson: _parseBool)
    @Default(false)
    bool isEnded,
    @JsonKey(name: 'external_ticketing_url', fromJson: _parseStringOrNull)
    String? externalTicketingUrl,

    // §4.10 Services & attributes
    @JsonKey(name: 'other_services', fromJson: _parseMapOrNull)
    Map<String, dynamic>? otherServices,
    @JsonKey(name: 'entry_type_id', fromJson: _parseIntOrNull) int? entryTypeId,
    @JsonKey(name: 'event_tag_id', fromJson: _parseIntOrNull) int? eventTagId,

    // §4.12 SEO & metadata
    @JsonKey(name: 'meta_title', fromJson: _parseStringOrNull)
    String? metaTitle,
    @JsonKey(name: 'meta_description', fromJson: _parseStringOrNull)
    String? metaDescription,
    @JsonKey(fromJson: _parseMapOrNull) Map<String, dynamic>? meta,
    @JsonKey(name: 'created_at', fromJson: _parseStringOrNull)
    String? createdAt,
    @JsonKey(name: 'updated_at', fromJson: _parseStringOrNull)
    String? updatedAt,
  }) = _EventDto;

  factory EventDto.fromJson(Map<String, dynamic> json) =>
      _$EventDtoFromJson(json);
}

/// Parse gallery which can be a list of strings or list of objects
List<String>? _parseGallery(dynamic value) {
  if (value == null) return null;
  if (value is List) {
    return value
        .map((item) {
          if (item is String) return item;
          if (item is Map) {
            return item['url']?.toString() ?? item['full']?.toString() ?? '';
          }
          return '';
        })
        .where((s) => s.isNotEmpty)
        .toList();
  }
  return null;
}

EventImageDto? _parseImage(dynamic value) {
  if (value == null) return null;
  if (value is String) {
    if (value.isEmpty) return null;
    // If it's a direct URL string, use it for all sizes
    return EventImageDto(
      thumbnail: value,
      medium: value,
      large: value,
      full: value,
    );
  }
  if (value is Map) {
    // Sanitize the map to ensure we don't pass booleans to fromJson
    // which would cause "type 'bool' is not a subtype of type 'String?'"
    final safeMap = <String, dynamic>{};

    // Helper to safely get string
    String? getSafeString(dynamic v) {
      if (v is String && v.isNotEmpty) return v;
      if (v is int) return null;
      if (v is bool) return null;
      return null;
    }

    safeMap['thumbnail'] = getSafeString(value['thumbnail']);
    safeMap['medium'] = getSafeString(value['medium']);
    safeMap['large'] = getSafeString(value['large']);
    safeMap['full'] = getSafeString(value['full']);

    // Remove null keys to let Freezed handle them (though we put nulls above, handled by fromJson?)
    // Actually EventImageDto.fromJson handles explicit nulls fine for nullable fields.
    // The issue was non-nulls being WRONG types.

    return EventImageDto.fromJson(safeMap);
  }
  return null;
}

@freezed
class EventImageDto with _$EventImageDto {
  const factory EventImageDto({
    String? thumbnail,
    String? medium,
    String? large,
    String? full,
  }) = _EventImageDto;

  factory EventImageDto.fromJson(Map<String, dynamic> json) =>
      _$EventImageDtoFromJson(json);
}

@freezed
class EventRelatedDto with _$EventRelatedDto {
  const factory EventRelatedDto({
    @JsonKey(fromJson: _parseStringOrNull) String? id,
    @JsonKey(fromJson: _parseStringOrNull) String? uuid,
    @JsonKey(fromJson: _parseHtmlString) @Default('') String title,
    @JsonKey(fromJson: _parseHtmlString) @Default('') String slug,
    @JsonKey(name: 'featured_image', fromJson: _parseStringOrNull)
    String? featuredImage,
    @JsonKey(name: 'cover_image', fromJson: _parseStringOrNull)
    String? coverImage,
    @JsonKey(fromJson: _parseHtmlString) String? excerpt,
  }) = _EventRelatedDto;

  factory EventRelatedDto.fromJson(Map<String, dynamic> json) =>
      _$EventRelatedDtoFromJson(json);
}

@freezed
class EventDatesDto with _$EventDatesDto {
  const factory EventDatesDto({
    @JsonKey(name: 'start_date', fromJson: _parseStringOrNull)
    String? startDate,
    @JsonKey(name: 'end_date', fromJson: _parseStringOrNull) String? endDate,
    @JsonKey(name: 'start_time', fromJson: _parseStringOrNull)
    String? startTime,
    @JsonKey(name: 'end_time', fromJson: _parseStringOrNull) String? endTime,
    @JsonKey(fromJson: _parseStringOrNull) String? display,
    @JsonKey(name: 'duration_minutes', fromJson: _parseIntOrNull)
    int? durationMinutes,
    @JsonKey(name: 'is_recurring', fromJson: _parseBool)
    @Default(false)
    bool isRecurring,
  }) = _EventDatesDto;

  factory EventDatesDto.fromJson(Map<String, dynamic> json) =>
      _$EventDatesDtoFromJson(json);
}

@freezed
class EventPricingDto with _$EventPricingDto {
  const factory EventPricingDto({
    @JsonKey(name: 'is_free', fromJson: _parseBool) @Default(false) bool isFree,
    @JsonKey(fromJson: _parseDouble) @Default(0) double min,
    @JsonKey(fromJson: _parseDouble) @Default(0) double max,
    @Default('EUR') String currency,
    @JsonKey(fromJson: _parseStringOrNull) String? display,
    @JsonKey(name: 'all_inclusive_min', fromJson: _parseDoubleOrNull)
    double? allInclusiveMin,
    @JsonKey(name: 'all_inclusive_max', fromJson: _parseDoubleOrNull)
    double? allInclusiveMax,
    @JsonKey(name: 'all_inclusive_display', fromJson: _parseStringOrNull)
    String? allInclusiveDisplay,
  }) = _EventPricingDto;

  factory EventPricingDto.fromJson(Map<String, dynamic> json) =>
      _$EventPricingDtoFromJson(json);
}

@freezed
class EventAvailabilityDto with _$EventAvailabilityDto {
  const factory EventAvailabilityDto({
    @JsonKey(fromJson: _parseStringOrNull) String? status,
    @JsonKey(name: 'total_capacity', fromJson: _parseIntOrNull)
    int? totalCapacity,
    @JsonKey(name: 'spots_remaining', fromJson: _parseIntOrNull)
    int? spotsRemaining,
    @JsonKey(name: 'percentage_filled', fromJson: _parseIntOrNull)
    int? percentageFilled,
  }) = _EventAvailabilityDto;

  factory EventAvailabilityDto.fromJson(Map<String, dynamic> json) =>
      _$EventAvailabilityDtoFromJson(json);
}

@freezed
class EventCategoryDto with _$EventCategoryDto {
  const factory EventCategoryDto({
    @JsonKey(fromJson: _parseInt) @Default(0) int id,
    @JsonKey(name: 'parent_id', fromJson: _parseIntOrNull) int? parentId,
    @JsonKey(fromJson: _parseHtmlString) @Default('') String name,
    @JsonKey(fromJson: _parseHtmlString) @Default('') String slug,
    @JsonKey(fromJson: _parseHtmlString) String? description,
    @JsonKey(fromJson: _parseStringOrNull) String? icon,
    @JsonKey(fromJson: _parseStringOrNull) String? color,
    @JsonKey(
        name: 'event_count',
        readValue: _readCategoryEventCount,
        fromJson: _parseIntOrNull)
    int? eventCount,
    @JsonKey(
        name: 'image_url',
        readValue: _readImageUrl,
        fromJson: _parseStringOrNull)
    String? imageUrl,
    @JsonKey(
        name: 'image_alt',
        readValue: _readImageAlt,
        fromJson: _parseStringOrNull)
    String? imageAlt,
    @JsonKey(name: 'is_primary', fromJson: _parseBool)
    @Default(false)
    bool isPrimary,
    @JsonKey(fromJson: _parseCategoryOrNull) EventCategoryDto? parent,
    @JsonKey(fromJson: _parseCategoriesListOrEmpty)
    @Default([])
    List<EventCategoryDto> children,
  }) = _EventCategoryDto;

  factory EventCategoryDto.fromJson(Map<String, dynamic> json) =>
      _$EventCategoryDtoFromJson(json);
}

@freezed
class EventPriceDto with _$EventPriceDto {
  const factory EventPriceDto({
    @JsonKey(name: 'is_free') @Default(false) bool isFree,
    @JsonKey(fromJson: _parseDoubleOrNull) double? min,
    @JsonKey(fromJson: _parseDoubleOrNull) double? max,
    @Default('EUR') String currency,
  }) = _EventPriceDto;

  factory EventPriceDto.fromJson(Map<String, dynamic> json) =>
      _$EventPriceDtoFromJson(json);
}

@freezed
class EventLocationDto with _$EventLocationDto {
  const factory EventLocationDto({
    // HOME_FEED §4.3 uses `name`; legacy /events used `venue_name`. Accept both.
    @JsonKey(
        name: 'venue_name',
        readValue: _readLocationName,
        fromJson: _parseStringOrNull)
    String? venueName,
    @JsonKey(fromJson: _parseStringOrNull) String? address,
    @JsonKey(fromJson: _parseStringOrNull) String? city,
    @JsonKey(name: 'postal_code', fromJson: _parseStringOrNull)
    String? postalCode,
    @JsonKey(fromJson: _parseStringOrNull) String? country,
    @JsonKey(fromJson: _parseDoubleOrNull) double? lat,
    @JsonKey(fromJson: _parseDoubleOrNull) double? lng,
    @JsonKey(name: 'distance_km', fromJson: _parseDoubleOrNull)
    double? distanceKm,
  }) = _EventLocationDto;

  factory EventLocationDto.fromJson(Map<String, dynamic> json) =>
      _$EventLocationDtoFromJson(json);
}

/// Parse a value that might be String, Map, List, bool, or null to String?
String? _parseStringOrNull(dynamic value) {
  if (value == null) return null;
  if (value is bool) return null; // API sometimes sends false instead of null
  if (value is List) return null; // Fix for "[]" appearing in UI
  if (value is String) return value.isEmpty ? null : value;
  if (value is Map) {
    // Try known keys first
    final result = value['url']?.toString() ??
        value['full']?.toString() ??
        value['large']?.toString() ??
        value['name']?.toString() ??
        value['rendered']?.toString();
    if (result != null) return result;

    // If no known keys, extract the first value (handles {1: "Villa Apartments"})
    if (value.isNotEmpty) {
      final firstValue = value.values.first;
      if (firstValue is String && firstValue.isNotEmpty) return firstValue;
      if (firstValue != null) return firstValue.toString();
    }
    return null;
  }
  return value.toString();
}

/// Parse boolean that might be int (0/1), string ("true"/"false"), or bool
bool _parseBool(dynamic value) {
  if (value == null) return false;
  if (value is bool) return value;
  if (value is int) return value != 0;
  if (value is String) return value.toLowerCase() == 'true' || value == '1';
  return false;
}

/// Parse int that might be String or null
int? _parseIntOrNull(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is String) return int.tryParse(value);
  if (value is double) return value.toInt();
  return null;
}

/// HOME_FEED §4.2: pick the Map shape when `event_type` is the legacy taxonomy
/// term object. Returns null for the spec's String enum so the sibling
/// `eventTypeMode` field handles it.
Object? _readEventTypeMap(Map map, Object key) {
  final value = map['event_type'];
  return value is Map ? value : null;
}

/// HOME_FEED §4.2: pick the String shape when `event_type` is the spec enum
/// ("offline" | "online" | "hybrid"). Returns null for legacy Map payloads.
Object? _readEventTypeString(Map map, Object key) {
  final value = map['event_type'];
  return value is String ? value : null;
}

Object? _readCategoryEventCount(Map map, Object key) {
  return map['event_count'] ?? map['events_count'] ?? map['eventsCount'];
}

Object? _readImageUrl(Map map, Object key) {
  return map['image_url'] ?? map['imageUrl'];
}

Object? _readImageAlt(Map map, Object key) {
  return map['image_alt'] ?? map['imageAlt'];
}

/// HOME_FEED §4.3 location object uses `name`; legacy /events uses
/// `venue_name`. Prefer the spec key, fall back to legacy.
Object? _readLocationName(Map map, Object key) {
  return map['name'] ?? map['venue_name'];
}

/// Helper to safely parse Map<String, dynamic>, handling empty Lists []
Map<String, dynamic>? _parseMapOrNull(dynamic value) {
  if (value == null) return null;
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return Map<String, dynamic>.from(value); // Cast if generic Map
  }
  return null; // Ignore Lists, Strings, etc.
}

/// Helper to safely parse List<dynamic>, handling Maps and other unexpected types
List<dynamic>? _parseListOrNull(dynamic value) {
  if (value == null) return null;
  if (value is List) return value;
  return null; // Ignore Maps, Strings, etc.
}

/// Helper to safely parse List<CoOrganizerDto>, filtering non-Map elements
List<CoOrganizerDto>? _parseCoOrganizers(dynamic value) {
  if (value == null) return null;
  if (value is! List) return null;
  return value
      .whereType<Map<String, dynamic>>()
      .map((e) => CoOrganizerDto.fromJson(e))
      .toList();
}

List<EventRelatedDto>? _parseRelatedEvents(dynamic value) {
  if (value == null) return null;
  if (value is! List) return null;
  return value
      .whereType<Map>()
      .map((e) {
        try {
          return EventRelatedDto.fromJson(Map<String, dynamic>.from(e));
        } catch (_) {
          return null;
        }
      })
      .whereType<EventRelatedDto>()
      .toList();
}

/// Helper to safely parse List<OrganizerSocialLinkDto>, filtering non-Map elements
List<OrganizerSocialLinkDto>? _parseSocialLinks(dynamic value) {
  if (value == null) return null;
  if (value is! List) return null;
  return value
      .whereType<Map<String, dynamic>>()
      .map((e) => OrganizerSocialLinkDto.fromJson(e))
      .toList();
}

/// Parse a single EventCategoryDto from a dynamic value.
/// Strips nested 'parent' to prevent unbounded recursion on malformed data.
EventCategoryDto? _parseCategoryOrNull(dynamic value) {
  if (value == null) return null;
  if (value is! Map) return null;
  try {
    final map = Map<String, dynamic>.from(value);
    // Cap recursion at depth 1: strip parent's parent to avoid StackOverflowError
    if (map['parent'] is Map) {
      final parentMap = Map<String, dynamic>.from(map['parent'] as Map);
      parentMap.remove('parent');
      map['parent'] = parentMap;
    }
    return EventCategoryDto.fromJson(map);
  } catch (_) {
    return null;
  }
}

/// Helper to safely parse List<EventCategoryDto>, filtering non-Map elements
List<EventCategoryDto>? _parseCategoriesList(dynamic value) {
  if (value == null) return null;
  if (value is! List) return null;
  return value
      .whereType<Map<String, dynamic>>()
      .map((e) => EventCategoryDto.fromJson(e))
      .toList();
}

List<EventCategoryDto> _parseCategoriesListOrEmpty(dynamic value) {
  return _parseCategoriesList(value) ?? [];
}

/// Alias for backward compatibility (used by EventOrganizerDto.categories)
List<EventCategoryDto>? _parseCategories(dynamic value) =>
    _parseCategoriesList(value);

List<String>? _parseStringList(dynamic value) {
  if (value == null) return null;
  if (value is List) {
    return value.map((e) => e.toString()).toList();
  }
  return [];
}

/// Parse a list of { "id": ..., "name": "..." } objects into a list of name strings
List<String> _parseNamedList(dynamic value) {
  if (value == null) return [];
  if (value is List) {
    return value
        .whereType<Map>()
        .map((e) => e['name']?.toString() ?? '')
        .where((name) => name.isNotEmpty)
        .toList();
  }
  return [];
}

/// Parsing helper for HTML content that might be { "rendered": "..." } or string
String _parseHtmlString(dynamic value) {
  if (value == null) return '';
  if (value is String) return value;
  if (value is Map) {
    return value['rendered']?.toString() ?? value['content']?.toString() ?? '';
  }
  return value.toString();
}

/// Parse a value that might be double, int, or null to double?
double? _parseDoubleOrNull(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

/// Parse a value to double with default 0 (for non-nullable fields)
double _parseDouble(dynamic value) {
  if (value == null) return 0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}

int _parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

/// Parse event ID which can be int, UUID string, or needs to be derived from internal_id
/// The API may return:
/// - int: direct integer ID
/// - String (numeric): "123" -> 123
/// - String (UUID): "550e8400-e29b-41d4-a716-446655440000" -> hashCode for stable int
int _parseEventId(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is String) {
    // Try to parse as int first (for "123" format)
    final intValue = int.tryParse(value);
    if (intValue != null) return intValue;

    // If it's a UUID string, use hashCode for a stable integer representation
    // This ensures the same UUID always maps to the same int
    return value.hashCode.abs();
  }
  return 0;
}

@freezed
class EventOrganizerDto with _$EventOrganizerDto {
  const factory EventOrganizerDto({
    @JsonKey(fromJson: _parseInt) @Default(0) int id,
    @JsonKey(fromJson: _parseHtmlString) @Default('') String name,
    @JsonKey(fromJson: _parseStringOrNull) String? avatar,
    @JsonKey(fromJson: _parseHtmlString) String? description,
    @JsonKey(fromJson: _parseStringOrNull) String? logo,
    @JsonKey(name: 'logo_sizes', fromJson: _parseMapOrNull)
    Map<String, dynamic>? logoSizes,
    @JsonKey(fromJson: _parseStringOrNull) String? website,
    @JsonKey(fromJson: _parseStringOrNull) String? phone,
    @JsonKey(fromJson: _parseStringOrNull) String? email,
    @JsonKey(name: 'cover_image', fromJson: _parseStringOrNull)
    String? coverImage,
    OrganizerContactDto? contact,
    OrganizerLocationDto? location,
    @JsonKey(name: 'practical_info') OrganizerPracticalInfoDto? practicalInfo,
    @JsonKey(name: 'social_links', fromJson: _parseSocialLinks)
    List<OrganizerSocialLinkDto>? socialLinks,
    @JsonKey(name: 'stats') OrganizerStatsDto? stats,
    @JsonKey(name: 'categories', fromJson: _parseCategories)
    List<EventCategoryDto>? categories,
    @JsonKey(name: 'partnerships', fromJson: _parseCoOrganizers)
    List<CoOrganizerDto>? partnerships,
    @JsonKey(name: 'profile_url', fromJson: _parseStringOrNull)
    String? profileUrl,
    @JsonKey(name: 'member_since', fromJson: _parseStringOrNull)
    String? memberSince,
    @JsonKey(fromJson: _parseBool) @Default(false) bool verified,
    @JsonKey(name: 'is_platform', fromJson: _parseBool)
    @Default(false)
    bool isPlatform,
    // Mobile API v2 unified organizer fields
    @JsonKey(fromJson: _parseStringOrNull) String? uuid,
    @JsonKey(fromJson: _parseStringOrNull) String? slug,
    @JsonKey(name: 'events_count', fromJson: _parseIntOrNull) int? eventsCount,
    @JsonKey(name: 'venue_types', fromJson: _parseStringList)
    List<String>? venueTypes,
    @JsonKey(name: 'followers_count', fromJson: _parseIntOrNull)
    int? followersCount,
    @JsonKey(name: 'allow_public_contact', fromJson: _parseBool)
    @Default(false)
    bool allowPublicContact,
  }) = _EventOrganizerDto;

  factory EventOrganizerDto.fromJson(Map<String, dynamic> json) =>
      _$EventOrganizerDtoFromJson(json);
}

@freezed
class OrganizerSocialLinkDto with _$OrganizerSocialLinkDto {
  const factory OrganizerSocialLinkDto({
    @JsonKey(fromJson: _parseStringOrNull) String? type,
    @JsonKey(fromJson: _parseStringOrNull) String? url,
    @JsonKey(fromJson: _parseStringOrNull) String? icon,
  }) = _OrganizerSocialLinkDto;

  factory OrganizerSocialLinkDto.fromJson(Map<String, dynamic> json) =>
      _$OrganizerSocialLinkDtoFromJson(json);
}

@freezed
class OrganizerStatsDto with _$OrganizerStatsDto {
  const factory OrganizerStatsDto({
    @JsonKey(name: 'total_events', fromJson: _parseIntOrNull) int? totalEvents,
  }) = _OrganizerStatsDto;

  factory OrganizerStatsDto.fromJson(Map<String, dynamic> json) =>
      _$OrganizerStatsDtoFromJson(json);
}

@freezed
class OrganizerContactDto with _$OrganizerContactDto {
  const factory OrganizerContactDto({
    @JsonKey(fromJson: _parseStringOrNull) String? phone,
    @JsonKey(fromJson: _parseStringOrNull) String? email,
    @JsonKey(fromJson: _parseStringOrNull) String? website,
  }) = _OrganizerContactDto;

  factory OrganizerContactDto.fromJson(Map<String, dynamic> json) =>
      _$OrganizerContactDtoFromJson(json);
}

@freezed
class OrganizerLocationDto with _$OrganizerLocationDto {
  const factory OrganizerLocationDto({
    @JsonKey(fromJson: _parseStringOrNull) String? city,
    @JsonKey(fromJson: _parseStringOrNull) String? country,
    @JsonKey(fromJson: _parseStringOrNull) String? postcode,
    @JsonKey(fromJson: _parseStringOrNull) String? address,
  }) = _OrganizerLocationDto;

  factory OrganizerLocationDto.fromJson(Map<String, dynamic> json) =>
      _$OrganizerLocationDtoFromJson(json);
}

@freezed
class OrganizerPracticalInfoDto with _$OrganizerPracticalInfoDto {
  const factory OrganizerPracticalInfoDto({
    // PMR
    @Default(false) bool pmr,
    @JsonKey(name: 'pmr_infos', fromJson: _parseStringOrNull) String? pmrInfos,

    // Restauration
    @Default(false) bool restauration,
    @JsonKey(name: 'restauration_infos', fromJson: _parseStringOrNull)
    String? restaurationInfos,

    // Boisson
    @Default(false) bool boisson,
    @JsonKey(name: 'boisson_infos', fromJson: _parseStringOrNull)
    String? boissonInfos,

    // Stationnement
    @JsonKey(fromJson: _parseStringOrNull) String? stationnement,

    // Event Type
    @JsonKey(name: 'event_type', fromJson: _parseStringOrNull)
    String? eventType,
  }) = _OrganizerPracticalInfoDto;

  factory OrganizerPracticalInfoDto.fromJson(Map<String, dynamic> json) =>
      _$OrganizerPracticalInfoDtoFromJson(json);
}

@freezed
class CoOrganizerDto with _$CoOrganizerDto {
  const factory CoOrganizerDto({
    @JsonKey(fromJson: _parseInt) @Default(0) int id,
    @JsonKey(fromJson: _parseHtmlString) @Default('') String name,
    @JsonKey(fromJson: _parseStringOrNull) String? logo,
    @JsonKey(fromJson: _parseStringOrNull) String? role,
    @JsonKey(name: 'role_label', fromJson: _parseStringOrNull)
    String? roleLabel,
    @JsonKey(fromJson: _parseStringOrNull) String? city,
    @JsonKey(name: 'profile_url', fromJson: _parseStringOrNull)
    String? profileUrl,
  }) = _CoOrganizerDto;

  factory CoOrganizerDto.fromJson(Map<String, dynamic> json) =>
      _$CoOrganizerDtoFromJson(json);
}

@freezed
class EventCapacityDto with _$EventCapacityDto {
  const factory EventCapacityDto({
    int? total,
    int? available,
  }) = _EventCapacityDto;

  factory EventCapacityDto.fromJson(Map<String, dynamic> json) =>
      _$EventCapacityDtoFromJson(json);
}

@freezed
class EventsResponseDto with _$EventsResponseDto {
  const factory EventsResponseDto({
    required List<EventDto> events,
    required PaginationDto pagination,
    @JsonKey(name: 'filters_applied', fromJson: _parseFiltersApplied)
    dynamic filtersApplied,
  }) = _EventsResponseDto;

  factory EventsResponseDto.fromJson(Map<String, dynamic> json) =>
      _$EventsResponseDtoFromJson(json);
}

// Handle filters_applied being either [] or {} from API
Map<String, dynamic>? _parseFiltersApplied(dynamic value) {
  return _parseMapOrNull(value);
}

@freezed
class PaginationDto with _$PaginationDto {
  const factory PaginationDto({
    @JsonKey(name: 'current_page', fromJson: _parseInt)
    @Default(1)
    int currentPage,
    @JsonKey(name: 'per_page', fromJson: _parseInt) @Default(10) int perPage,
    @JsonKey(name: 'total_items', fromJson: _parseInt)
    @Default(0)
    int totalItems,
    @JsonKey(name: 'total_pages', fromJson: _parseInt)
    @Default(0)
    int totalPages,
    @JsonKey(name: 'has_next', fromJson: _parseBool)
    @Default(false)
    bool hasNext,
    @JsonKey(name: 'has_prev', fromJson: _parseBool)
    @Default(false)
    bool hasPrev,
  }) = _PaginationDto;

  factory PaginationDto.fromJson(Map<String, dynamic> json) =>
      _$PaginationDtoFromJson(json);
}

@freezed
class FiltersResponseDto with _$FiltersResponseDto {
  const factory FiltersResponseDto({
    required List<EventCategoryDto> categories,
    required List<ThematiqueDto> thematiques,
    required List<String> cities,
    @JsonKey(name: 'price_range') required PriceRangeDto priceRange,
    @JsonKey(name: 'sort_options') required List<SortOptionDto> sortOptions,
    @JsonKey(name: 'additional_filters')
    List<AdditionalFilterDto>? additionalFilters,
  }) = _FiltersResponseDto;

  factory FiltersResponseDto.fromJson(Map<String, dynamic> json) =>
      _$FiltersResponseDtoFromJson(json);
}

@freezed
class ThematiqueDto with _$ThematiqueDto {
  const factory ThematiqueDto({
    @JsonKey(fromJson: _parseInt) @Default(0) int id,
    @JsonKey(fromJson: _parseHtmlString) @Default('') String name,
    @JsonKey(fromJson: _parseHtmlString) @Default('') String slug,
    @JsonKey(name: 'event_count', fromJson: _parseIntOrNull) int? eventCount,
  }) = _ThematiqueDto;

  factory ThematiqueDto.fromJson(Map<String, dynamic> json) =>
      _$ThematiqueDtoFromJson(json);
}

@freezed
class PriceRangeDto with _$PriceRangeDto {
  const factory PriceRangeDto({
    required double min,
    required double max,
  }) = _PriceRangeDto;

  factory PriceRangeDto.fromJson(Map<String, dynamic> json) =>
      _$PriceRangeDtoFromJson(json);
}

@freezed
class SortOptionDto with _$SortOptionDto {
  const factory SortOptionDto({
    required String value,
    required String label,
  }) = _SortOptionDto;

  factory SortOptionDto.fromJson(Map<String, dynamic> json) =>
      _$SortOptionDtoFromJson(json);
}

@freezed
class AdditionalFilterDto with _$AdditionalFilterDto {
  const factory AdditionalFilterDto({
    required String key,
    required String label,
    required String type,
  }) = _AdditionalFilterDto;

  factory AdditionalFilterDto.fromJson(Map<String, dynamic> json) =>
      _$AdditionalFilterDtoFromJson(json);
}

@freezed
class CityDto with _$CityDto {
  const factory CityDto({
    required int id,
    required String name,
    required String slug,
    @JsonKey(name: 'parent_id') int? parentId,
    @JsonKey(name: 'event_count') int? eventCount,
  }) = _CityDto;

  factory CityDto.fromJson(Map<String, dynamic> json) =>
      _$CityDtoFromJson(json);
}
