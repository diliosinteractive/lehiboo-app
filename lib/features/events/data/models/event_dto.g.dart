// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$EventDtoImpl _$$EventDtoImplFromJson(Map<String, dynamic> json) =>
    _$EventDtoImpl(
      id: _parseEventId(json['id']),
      uuid: _parseStringOrNull(json['uuid']),
      internalId: _parseIntOrNull(json['internal_id']),
      title: _parseHtmlString(json['title']),
      slug: _parseHtmlString(json['slug']),
      excerpt: _parseHtmlString(json['excerpt']),
      content: _parseHtmlString(json['content']),
      fullDescription: _parseHtmlString(json['description']),
      featuredImage: _parseImage(json['featured_image']),
      thumbnail: _parseStringOrNull(json['thumbnail']),
      gallery: _parseGallery(json['gallery']),
      category: json['category'] == null
          ? null
          : EventCategoryDto.fromJson(json['category'] as Map<String, dynamic>),
      thematique: json['thematique'] == null
          ? null
          : ThematiqueDto.fromJson(json['thematique'] as Map<String, dynamic>),
      dates: json['dates'] == null
          ? null
          : EventDatesDto.fromJson(json['dates'] as Map<String, dynamic>),
      location: json['location'] == null
          ? null
          : EventLocationDto.fromJson(json['location'] as Map<String, dynamic>),
      pricing: json['pricing'] == null
          ? null
          : EventPricingDto.fromJson(json['pricing'] as Map<String, dynamic>),
      availability: json['availability'] == null
          ? null
          : EventAvailabilityDto.fromJson(
              json['availability'] as Map<String, dynamic>),
      ratings: json['ratings'],
      organizer: json['organizer'] == null
          ? null
          : EventOrganizerDto.fromJson(
              json['organizer'] as Map<String, dynamic>),
      tags: _parseStringList(json['tags']),
      ticketTypes: _parseListOrNull(json['ticket_types']),
      tickets: _parseListOrNull(json['tickets']),
      timeSlots: _parseMapOrNull(json['time_slots']),
      calendar: _parseMapOrNull(json['calendar']),
      recurrence: _parseMapOrNull(json['recurrence']),
      extraServices: _parseListOrNull(json['extra_services']),
      indicativePrices: _parseListOrNull(json['indicative_prices']),
      services: _parseMapOrNull(json['services']),
      venueType: _parseStringOrNull(json['venue_type']),
      isFeatured:
          json['is_featured'] == null ? false : _parseBool(json['is_featured']),
      coupons: _parseListOrNull(json['coupons']),
      seatConfig: _parseMapOrNull(json['seat_config']),
      externalBooking: _parseMapOrNull(json['external_booking']),
      eventType: _parseMapOrNull(_readEventTypeMap(json, 'event_type')),
      eventTypeMode:
          _parseStringOrNull(_readEventTypeString(json, 'event_type')),
      eventTag: _parseMapOrNull(json['event_tag']),
      targetAudience: _parseListOrNull(json['target_audience']),
      targetAudiences: _parseListOrNull(json['target_audiences']),
      bookingMode: _parseStringOrNull(json['booking_mode']),
      discoveryPricingType: _parseStringOrNull(json['discovery_pricing_type']),
      locationDetails: _parseMapOrNull(json['location_details']),
      coOrganizers: _parseCoOrganizers(json['coorganizers']),
      socialMedia: _parseMapOrNull(json['social_media']),
      primaryCategory: _parseCategoryOrNull(json['primary_category']),
      categories: _parseCategoriesList(json['categories']),
      relatedEvents: _parseRelatedEvents(json['related_events']),
      slots: _parseListOrNull(json['slots']),
      venueData: _parseMapOrNull(json['venue']),
      creationSource: _parseStringOrNull(json['creation_source']),
      originalOrganizerName:
          _parseStringOrNull(json['original_organizer_name']),
      themes:
          json['themes'] == null ? const [] : _parseNamedList(json['themes']),
      emotions: json['emotions'] == null
          ? const []
          : _parseNamedList(json['emotions']),
      isFavorite: json['is_favorite'] as bool? ?? false,
      isMembersOnly: json['is_members_only'] == null
          ? false
          : _parseBool(json['is_members_only']),
      version: _parseIntOrNull(json['version']),
      calendarMode: _parseStringOrNull(json['calendar_mode']),
      timezone: _parseStringOrNull(json['timezone']),
      venueName: _parseStringOrNull(json['venue_name']),
      venueAddress: _parseStringOrNull(json['venue_address']),
      city: _parseStringOrNull(json['city']),
      postalCode: _parseStringOrNull(json['postal_code']),
      country: _parseStringOrNull(json['country']),
      addressSource: _parseStringOrNull(json['address_source']),
      venueId: _parseStringOrNull(json['venue_id']),
      startDate: _parseStringOrNull(json['start_date']),
      endDate: _parseStringOrNull(json['end_date']),
      priceFrom: _parseDoubleOrNull(json['price_from']),
      allInclusivePriceFrom:
          _parseDoubleOrNull(json['all_inclusive_price_from']),
      isFree: json['is_free'] == null ? false : _parseBool(json['is_free']),
      capacityGlobal: _parseIntOrNull(json['capacity_global']),
      saleStartAt: _parseStringOrNull(json['sale_start_at']),
      saleEndAt: _parseStringOrNull(json['sale_end_at']),
      allowCancellation: json['allow_cancellation'] == null
          ? false
          : _parseBool(json['allow_cancellation']),
      cancelBeforeHours: _parseIntOrNull(json['cancel_before_hours']),
      vendorCancellationPolicy:
          _parseStringOrNull(json['vendor_cancellation_policy']),
      generateQrCodes: json['generate_qr_codes'] == null
          ? false
          : _parseBool(json['generate_qr_codes']),
      status: _parseStringOrNull(json['status']),
      visibility: _parseStringOrNull(json['visibility']),
      isPasswordProtected: json['is_password_protected'] == null
          ? false
          : _parseBool(json['is_password_protected']),
      hasPassword: json['has_password'] == null
          ? false
          : _parseBool(json['has_password']),
      publishedAt: _parseStringOrNull(json['published_at']),
      scheduledPublishAt: _parseStringOrNull(json['scheduled_publish_at']),
      isActive:
          json['is_active'] == null ? true : _parseBool(json['is_active']),
      isOnSale:
          json['is_on_sale'] == null ? false : _parseBool(json['is_on_sale']),
      isLive: json['is_live'] == null ? false : _parseBool(json['is_live']),
      canAcceptBookings: json['can_accept_bookings'] == null
          ? false
          : _parseBool(json['can_accept_bookings']),
      canAcceptDiscovery: json['can_accept_discovery'] == null
          ? false
          : _parseBool(json['can_accept_discovery']),
      isDiscovery: json['is_discovery'] == null
          ? false
          : _parseBool(json['is_discovery']),
      participationCount: _parseIntOrNull(json['participation_count']),
      isParticipating: json['is_participating'] == null
          ? false
          : _parseBool(json['is_participating']),
      isEnded: json['is_ended'] == null ? false : _parseBool(json['is_ended']),
      externalTicketingUrl: _parseStringOrNull(json['external_ticketing_url']),
      otherServices: _parseMapOrNull(json['other_services']),
      entryTypeId: _parseIntOrNull(json['entry_type_id']),
      eventTagId: _parseIntOrNull(json['event_tag_id']),
      metaTitle: _parseStringOrNull(json['meta_title']),
      metaDescription: _parseStringOrNull(json['meta_description']),
      meta: _parseMapOrNull(json['meta']),
      createdAt: _parseStringOrNull(json['created_at']),
      updatedAt: _parseStringOrNull(json['updated_at']),
    );

Map<String, dynamic> _$$EventDtoImplToJson(_$EventDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'uuid': instance.uuid,
      'internal_id': instance.internalId,
      'title': instance.title,
      'slug': instance.slug,
      'excerpt': instance.excerpt,
      'content': instance.content,
      'description': instance.fullDescription,
      'featured_image': instance.featuredImage,
      'thumbnail': instance.thumbnail,
      'gallery': instance.gallery,
      'category': instance.category,
      'thematique': instance.thematique,
      'dates': instance.dates,
      'location': instance.location,
      'pricing': instance.pricing,
      'availability': instance.availability,
      'ratings': instance.ratings,
      'organizer': instance.organizer,
      'tags': instance.tags,
      'ticket_types': instance.ticketTypes,
      'tickets': instance.tickets,
      'time_slots': instance.timeSlots,
      'calendar': instance.calendar,
      'recurrence': instance.recurrence,
      'extra_services': instance.extraServices,
      'indicative_prices': instance.indicativePrices,
      'services': instance.services,
      'venue_type': instance.venueType,
      'is_featured': instance.isFeatured,
      'coupons': instance.coupons,
      'seat_config': instance.seatConfig,
      'external_booking': instance.externalBooking,
      'event_tag': instance.eventTag,
      'target_audience': instance.targetAudience,
      'target_audiences': instance.targetAudiences,
      'booking_mode': instance.bookingMode,
      'discovery_pricing_type': instance.discoveryPricingType,
      'location_details': instance.locationDetails,
      'coorganizers': instance.coOrganizers,
      'social_media': instance.socialMedia,
      'primary_category': instance.primaryCategory,
      'categories': instance.categories,
      'related_events': instance.relatedEvents,
      'slots': instance.slots,
      'venue': instance.venueData,
      'creation_source': instance.creationSource,
      'original_organizer_name': instance.originalOrganizerName,
      'themes': instance.themes,
      'emotions': instance.emotions,
      'is_favorite': instance.isFavorite,
      'is_members_only': instance.isMembersOnly,
      'version': instance.version,
      'calendar_mode': instance.calendarMode,
      'timezone': instance.timezone,
      'venue_name': instance.venueName,
      'venue_address': instance.venueAddress,
      'city': instance.city,
      'postal_code': instance.postalCode,
      'country': instance.country,
      'address_source': instance.addressSource,
      'venue_id': instance.venueId,
      'start_date': instance.startDate,
      'end_date': instance.endDate,
      'price_from': instance.priceFrom,
      'all_inclusive_price_from': instance.allInclusivePriceFrom,
      'is_free': instance.isFree,
      'capacity_global': instance.capacityGlobal,
      'sale_start_at': instance.saleStartAt,
      'sale_end_at': instance.saleEndAt,
      'allow_cancellation': instance.allowCancellation,
      'cancel_before_hours': instance.cancelBeforeHours,
      'vendor_cancellation_policy': instance.vendorCancellationPolicy,
      'generate_qr_codes': instance.generateQrCodes,
      'status': instance.status,
      'visibility': instance.visibility,
      'is_password_protected': instance.isPasswordProtected,
      'has_password': instance.hasPassword,
      'published_at': instance.publishedAt,
      'scheduled_publish_at': instance.scheduledPublishAt,
      'is_active': instance.isActive,
      'is_on_sale': instance.isOnSale,
      'is_live': instance.isLive,
      'can_accept_bookings': instance.canAcceptBookings,
      'can_accept_discovery': instance.canAcceptDiscovery,
      'is_discovery': instance.isDiscovery,
      'participation_count': instance.participationCount,
      'is_participating': instance.isParticipating,
      'is_ended': instance.isEnded,
      'external_ticketing_url': instance.externalTicketingUrl,
      'other_services': instance.otherServices,
      'entry_type_id': instance.entryTypeId,
      'event_tag_id': instance.eventTagId,
      'meta_title': instance.metaTitle,
      'meta_description': instance.metaDescription,
      'meta': instance.meta,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };

_$EventImageDtoImpl _$$EventImageDtoImplFromJson(Map<String, dynamic> json) =>
    _$EventImageDtoImpl(
      thumbnail: json['thumbnail'] as String?,
      medium: json['medium'] as String?,
      large: json['large'] as String?,
      full: json['full'] as String?,
    );

Map<String, dynamic> _$$EventImageDtoImplToJson(_$EventImageDtoImpl instance) =>
    <String, dynamic>{
      'thumbnail': instance.thumbnail,
      'medium': instance.medium,
      'large': instance.large,
      'full': instance.full,
    };

_$EventRelatedDtoImpl _$$EventRelatedDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$EventRelatedDtoImpl(
      id: _parseStringOrNull(json['id']),
      uuid: _parseStringOrNull(json['uuid']),
      title: json['title'] == null ? '' : _parseHtmlString(json['title']),
      slug: json['slug'] == null ? '' : _parseHtmlString(json['slug']),
      featuredImage: _parseStringOrNull(json['featured_image']),
      coverImage: _parseStringOrNull(json['cover_image']),
      excerpt: _parseHtmlString(json['excerpt']),
    );

Map<String, dynamic> _$$EventRelatedDtoImplToJson(
        _$EventRelatedDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'uuid': instance.uuid,
      'title': instance.title,
      'slug': instance.slug,
      'featured_image': instance.featuredImage,
      'cover_image': instance.coverImage,
      'excerpt': instance.excerpt,
    };

_$EventDatesDtoImpl _$$EventDatesDtoImplFromJson(Map<String, dynamic> json) =>
    _$EventDatesDtoImpl(
      startDate: _parseStringOrNull(json['start_date']),
      endDate: _parseStringOrNull(json['end_date']),
      startTime: _parseStringOrNull(json['start_time']),
      endTime: _parseStringOrNull(json['end_time']),
      display: _parseStringOrNull(json['display']),
      durationMinutes: _parseIntOrNull(json['duration_minutes']),
      isRecurring: json['is_recurring'] == null
          ? false
          : _parseBool(json['is_recurring']),
    );

Map<String, dynamic> _$$EventDatesDtoImplToJson(_$EventDatesDtoImpl instance) =>
    <String, dynamic>{
      'start_date': instance.startDate,
      'end_date': instance.endDate,
      'start_time': instance.startTime,
      'end_time': instance.endTime,
      'display': instance.display,
      'duration_minutes': instance.durationMinutes,
      'is_recurring': instance.isRecurring,
    };

_$EventPricingDtoImpl _$$EventPricingDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$EventPricingDtoImpl(
      isFree: json['is_free'] == null ? false : _parseBool(json['is_free']),
      min: json['min'] == null ? 0 : _parseDouble(json['min']),
      max: json['max'] == null ? 0 : _parseDouble(json['max']),
      currency: json['currency'] as String? ?? 'EUR',
      display: _parseStringOrNull(json['display']),
      allInclusiveMin: _parseDoubleOrNull(json['all_inclusive_min']),
      allInclusiveMax: _parseDoubleOrNull(json['all_inclusive_max']),
      allInclusiveDisplay: _parseStringOrNull(json['all_inclusive_display']),
    );

Map<String, dynamic> _$$EventPricingDtoImplToJson(
        _$EventPricingDtoImpl instance) =>
    <String, dynamic>{
      'is_free': instance.isFree,
      'min': instance.min,
      'max': instance.max,
      'currency': instance.currency,
      'display': instance.display,
      'all_inclusive_min': instance.allInclusiveMin,
      'all_inclusive_max': instance.allInclusiveMax,
      'all_inclusive_display': instance.allInclusiveDisplay,
    };

_$EventAvailabilityDtoImpl _$$EventAvailabilityDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$EventAvailabilityDtoImpl(
      status: _parseStringOrNull(json['status']),
      totalCapacity: _parseIntOrNull(json['total_capacity']),
      spotsRemaining: _parseIntOrNull(json['spots_remaining']),
      percentageFilled: _parseIntOrNull(json['percentage_filled']),
    );

Map<String, dynamic> _$$EventAvailabilityDtoImplToJson(
        _$EventAvailabilityDtoImpl instance) =>
    <String, dynamic>{
      'status': instance.status,
      'total_capacity': instance.totalCapacity,
      'spots_remaining': instance.spotsRemaining,
      'percentage_filled': instance.percentageFilled,
    };

_$EventCategoryDtoImpl _$$EventCategoryDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$EventCategoryDtoImpl(
      id: json['id'] == null ? 0 : _parseInt(json['id']),
      parentId: _parseIntOrNull(json['parent_id']),
      name: json['name'] == null ? '' : _parseHtmlString(json['name']),
      slug: json['slug'] == null ? '' : _parseHtmlString(json['slug']),
      description: _parseHtmlString(json['description']),
      icon: _parseStringOrNull(json['icon']),
      color: _parseStringOrNull(json['color']),
      eventCount: _parseIntOrNull(_readCategoryEventCount(json, 'event_count')),
      imageUrl: _parseStringOrNull(_readImageUrl(json, 'image_url')),
      imageAlt: _parseStringOrNull(_readImageAlt(json, 'image_alt')),
      isPrimary:
          json['is_primary'] == null ? false : _parseBool(json['is_primary']),
      parent: _parseCategoryOrNull(json['parent']),
      children: json['children'] == null
          ? const []
          : _parseCategoriesListOrEmpty(json['children']),
    );

Map<String, dynamic> _$$EventCategoryDtoImplToJson(
        _$EventCategoryDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'parent_id': instance.parentId,
      'name': instance.name,
      'slug': instance.slug,
      'description': instance.description,
      'icon': instance.icon,
      'color': instance.color,
      'event_count': instance.eventCount,
      'image_url': instance.imageUrl,
      'image_alt': instance.imageAlt,
      'is_primary': instance.isPrimary,
      'parent': instance.parent,
      'children': instance.children,
    };

_$EventPriceDtoImpl _$$EventPriceDtoImplFromJson(Map<String, dynamic> json) =>
    _$EventPriceDtoImpl(
      isFree: json['is_free'] as bool? ?? false,
      min: _parseDoubleOrNull(json['min']),
      max: _parseDoubleOrNull(json['max']),
      currency: json['currency'] as String? ?? 'EUR',
    );

Map<String, dynamic> _$$EventPriceDtoImplToJson(_$EventPriceDtoImpl instance) =>
    <String, dynamic>{
      'is_free': instance.isFree,
      'min': instance.min,
      'max': instance.max,
      'currency': instance.currency,
    };

_$EventLocationDtoImpl _$$EventLocationDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$EventLocationDtoImpl(
      venueName: _parseStringOrNull(_readLocationName(json, 'venue_name')),
      address: _parseStringOrNull(json['address']),
      city: _parseStringOrNull(json['city']),
      postalCode: _parseStringOrNull(json['postal_code']),
      country: _parseStringOrNull(json['country']),
      lat: _parseDoubleOrNull(json['lat']),
      lng: _parseDoubleOrNull(json['lng']),
      distanceKm: _parseDoubleOrNull(json['distance_km']),
    );

Map<String, dynamic> _$$EventLocationDtoImplToJson(
        _$EventLocationDtoImpl instance) =>
    <String, dynamic>{
      'venue_name': instance.venueName,
      'address': instance.address,
      'city': instance.city,
      'postal_code': instance.postalCode,
      'country': instance.country,
      'lat': instance.lat,
      'lng': instance.lng,
      'distance_km': instance.distanceKm,
    };

_$EventOrganizerDtoImpl _$$EventOrganizerDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$EventOrganizerDtoImpl(
      id: json['id'] == null ? 0 : _parseInt(json['id']),
      name: json['name'] == null ? '' : _parseHtmlString(json['name']),
      avatar: _parseStringOrNull(json['avatar']),
      description: _parseHtmlString(json['description']),
      logo: _parseStringOrNull(json['logo']),
      logoSizes: _parseMapOrNull(json['logo_sizes']),
      website: _parseStringOrNull(json['website']),
      phone: _parseStringOrNull(json['phone']),
      email: _parseStringOrNull(json['email']),
      coverImage: _parseStringOrNull(json['cover_image']),
      contact: json['contact'] == null
          ? null
          : OrganizerContactDto.fromJson(
              json['contact'] as Map<String, dynamic>),
      location: json['location'] == null
          ? null
          : OrganizerLocationDto.fromJson(
              json['location'] as Map<String, dynamic>),
      practicalInfo: json['practical_info'] == null
          ? null
          : OrganizerPracticalInfoDto.fromJson(
              json['practical_info'] as Map<String, dynamic>),
      socialLinks: _parseSocialLinks(json['social_links']),
      stats: json['stats'] == null
          ? null
          : OrganizerStatsDto.fromJson(json['stats'] as Map<String, dynamic>),
      categories: _parseCategories(json['categories']),
      partnerships: _parseCoOrganizers(json['partnerships']),
      profileUrl: _parseStringOrNull(json['profile_url']),
      memberSince: _parseStringOrNull(json['member_since']),
      verified: json['verified'] == null ? false : _parseBool(json['verified']),
      isPlatform:
          json['is_platform'] == null ? false : _parseBool(json['is_platform']),
      uuid: _parseStringOrNull(json['uuid']),
      slug: _parseStringOrNull(json['slug']),
      eventsCount: _parseIntOrNull(json['events_count']),
      venueTypes: _parseStringList(json['venue_types']),
      followersCount: _parseIntOrNull(json['followers_count']),
      allowPublicContact: json['allow_public_contact'] == null
          ? false
          : _parseBool(json['allow_public_contact']),
    );

Map<String, dynamic> _$$EventOrganizerDtoImplToJson(
        _$EventOrganizerDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'avatar': instance.avatar,
      'description': instance.description,
      'logo': instance.logo,
      'logo_sizes': instance.logoSizes,
      'website': instance.website,
      'phone': instance.phone,
      'email': instance.email,
      'cover_image': instance.coverImage,
      'contact': instance.contact,
      'location': instance.location,
      'practical_info': instance.practicalInfo,
      'social_links': instance.socialLinks,
      'stats': instance.stats,
      'categories': instance.categories,
      'partnerships': instance.partnerships,
      'profile_url': instance.profileUrl,
      'member_since': instance.memberSince,
      'verified': instance.verified,
      'is_platform': instance.isPlatform,
      'uuid': instance.uuid,
      'slug': instance.slug,
      'events_count': instance.eventsCount,
      'venue_types': instance.venueTypes,
      'followers_count': instance.followersCount,
      'allow_public_contact': instance.allowPublicContact,
    };

_$OrganizerSocialLinkDtoImpl _$$OrganizerSocialLinkDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$OrganizerSocialLinkDtoImpl(
      type: _parseStringOrNull(json['type']),
      url: _parseStringOrNull(json['url']),
      icon: _parseStringOrNull(json['icon']),
    );

Map<String, dynamic> _$$OrganizerSocialLinkDtoImplToJson(
        _$OrganizerSocialLinkDtoImpl instance) =>
    <String, dynamic>{
      'type': instance.type,
      'url': instance.url,
      'icon': instance.icon,
    };

_$OrganizerStatsDtoImpl _$$OrganizerStatsDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$OrganizerStatsDtoImpl(
      totalEvents: _parseIntOrNull(json['total_events']),
    );

Map<String, dynamic> _$$OrganizerStatsDtoImplToJson(
        _$OrganizerStatsDtoImpl instance) =>
    <String, dynamic>{
      'total_events': instance.totalEvents,
    };

_$OrganizerContactDtoImpl _$$OrganizerContactDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$OrganizerContactDtoImpl(
      phone: _parseStringOrNull(json['phone']),
      email: _parseStringOrNull(json['email']),
      website: _parseStringOrNull(json['website']),
    );

Map<String, dynamic> _$$OrganizerContactDtoImplToJson(
        _$OrganizerContactDtoImpl instance) =>
    <String, dynamic>{
      'phone': instance.phone,
      'email': instance.email,
      'website': instance.website,
    };

_$OrganizerLocationDtoImpl _$$OrganizerLocationDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$OrganizerLocationDtoImpl(
      city: _parseStringOrNull(json['city']),
      country: _parseStringOrNull(json['country']),
      postcode: _parseStringOrNull(json['postcode']),
      address: _parseStringOrNull(json['address']),
    );

Map<String, dynamic> _$$OrganizerLocationDtoImplToJson(
        _$OrganizerLocationDtoImpl instance) =>
    <String, dynamic>{
      'city': instance.city,
      'country': instance.country,
      'postcode': instance.postcode,
      'address': instance.address,
    };

_$OrganizerPracticalInfoDtoImpl _$$OrganizerPracticalInfoDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$OrganizerPracticalInfoDtoImpl(
      pmr: json['pmr'] as bool? ?? false,
      pmrInfos: _parseStringOrNull(json['pmr_infos']),
      restauration: json['restauration'] as bool? ?? false,
      restaurationInfos: _parseStringOrNull(json['restauration_infos']),
      boisson: json['boisson'] as bool? ?? false,
      boissonInfos: _parseStringOrNull(json['boisson_infos']),
      stationnement: _parseStringOrNull(json['stationnement']),
      eventType: _parseStringOrNull(json['event_type']),
    );

Map<String, dynamic> _$$OrganizerPracticalInfoDtoImplToJson(
        _$OrganizerPracticalInfoDtoImpl instance) =>
    <String, dynamic>{
      'pmr': instance.pmr,
      'pmr_infos': instance.pmrInfos,
      'restauration': instance.restauration,
      'restauration_infos': instance.restaurationInfos,
      'boisson': instance.boisson,
      'boisson_infos': instance.boissonInfos,
      'stationnement': instance.stationnement,
      'event_type': instance.eventType,
    };

_$CoOrganizerDtoImpl _$$CoOrganizerDtoImplFromJson(Map<String, dynamic> json) =>
    _$CoOrganizerDtoImpl(
      id: json['id'] == null ? 0 : _parseInt(json['id']),
      name: json['name'] == null ? '' : _parseHtmlString(json['name']),
      logo: _parseStringOrNull(json['logo']),
      role: _parseStringOrNull(json['role']),
      roleLabel: _parseStringOrNull(json['role_label']),
      city: _parseStringOrNull(json['city']),
      profileUrl: _parseStringOrNull(json['profile_url']),
    );

Map<String, dynamic> _$$CoOrganizerDtoImplToJson(
        _$CoOrganizerDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'logo': instance.logo,
      'role': instance.role,
      'role_label': instance.roleLabel,
      'city': instance.city,
      'profile_url': instance.profileUrl,
    };

_$EventCapacityDtoImpl _$$EventCapacityDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$EventCapacityDtoImpl(
      total: (json['total'] as num?)?.toInt(),
      available: (json['available'] as num?)?.toInt(),
    );

Map<String, dynamic> _$$EventCapacityDtoImplToJson(
        _$EventCapacityDtoImpl instance) =>
    <String, dynamic>{
      'total': instance.total,
      'available': instance.available,
    };

_$EventsResponseDtoImpl _$$EventsResponseDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$EventsResponseDtoImpl(
      events: (json['events'] as List<dynamic>)
          .map((e) => EventDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination:
          PaginationDto.fromJson(json['pagination'] as Map<String, dynamic>),
      filtersApplied: _parseFiltersApplied(json['filters_applied']),
    );

Map<String, dynamic> _$$EventsResponseDtoImplToJson(
        _$EventsResponseDtoImpl instance) =>
    <String, dynamic>{
      'events': instance.events,
      'pagination': instance.pagination,
      'filters_applied': instance.filtersApplied,
    };

_$PaginationDtoImpl _$$PaginationDtoImplFromJson(Map<String, dynamic> json) =>
    _$PaginationDtoImpl(
      currentPage:
          json['current_page'] == null ? 1 : _parseInt(json['current_page']),
      perPage: json['per_page'] == null ? 10 : _parseInt(json['per_page']),
      totalItems:
          json['total_items'] == null ? 0 : _parseInt(json['total_items']),
      totalPages:
          json['total_pages'] == null ? 0 : _parseInt(json['total_pages']),
      hasNext: json['has_next'] == null ? false : _parseBool(json['has_next']),
      hasPrev: json['has_prev'] == null ? false : _parseBool(json['has_prev']),
    );

Map<String, dynamic> _$$PaginationDtoImplToJson(_$PaginationDtoImpl instance) =>
    <String, dynamic>{
      'current_page': instance.currentPage,
      'per_page': instance.perPage,
      'total_items': instance.totalItems,
      'total_pages': instance.totalPages,
      'has_next': instance.hasNext,
      'has_prev': instance.hasPrev,
    };

_$FiltersResponseDtoImpl _$$FiltersResponseDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$FiltersResponseDtoImpl(
      categories: (json['categories'] as List<dynamic>)
          .map((e) => EventCategoryDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      thematiques: (json['thematiques'] as List<dynamic>)
          .map((e) => ThematiqueDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      cities:
          (json['cities'] as List<dynamic>).map((e) => e as String).toList(),
      priceRange:
          PriceRangeDto.fromJson(json['price_range'] as Map<String, dynamic>),
      sortOptions: (json['sort_options'] as List<dynamic>)
          .map((e) => SortOptionDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      additionalFilters: (json['additional_filters'] as List<dynamic>?)
          ?.map((e) => AdditionalFilterDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$$FiltersResponseDtoImplToJson(
        _$FiltersResponseDtoImpl instance) =>
    <String, dynamic>{
      'categories': instance.categories,
      'thematiques': instance.thematiques,
      'cities': instance.cities,
      'price_range': instance.priceRange,
      'sort_options': instance.sortOptions,
      'additional_filters': instance.additionalFilters,
    };

_$ThematiqueDtoImpl _$$ThematiqueDtoImplFromJson(Map<String, dynamic> json) =>
    _$ThematiqueDtoImpl(
      id: json['id'] == null ? 0 : _parseInt(json['id']),
      name: json['name'] == null ? '' : _parseHtmlString(json['name']),
      slug: json['slug'] == null ? '' : _parseHtmlString(json['slug']),
      eventCount: _parseIntOrNull(json['event_count']),
    );

Map<String, dynamic> _$$ThematiqueDtoImplToJson(_$ThematiqueDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'slug': instance.slug,
      'event_count': instance.eventCount,
    };

_$PriceRangeDtoImpl _$$PriceRangeDtoImplFromJson(Map<String, dynamic> json) =>
    _$PriceRangeDtoImpl(
      min: (json['min'] as num).toDouble(),
      max: (json['max'] as num).toDouble(),
    );

Map<String, dynamic> _$$PriceRangeDtoImplToJson(_$PriceRangeDtoImpl instance) =>
    <String, dynamic>{
      'min': instance.min,
      'max': instance.max,
    };

_$SortOptionDtoImpl _$$SortOptionDtoImplFromJson(Map<String, dynamic> json) =>
    _$SortOptionDtoImpl(
      value: json['value'] as String,
      label: json['label'] as String,
    );

Map<String, dynamic> _$$SortOptionDtoImplToJson(_$SortOptionDtoImpl instance) =>
    <String, dynamic>{
      'value': instance.value,
      'label': instance.label,
    };

_$AdditionalFilterDtoImpl _$$AdditionalFilterDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$AdditionalFilterDtoImpl(
      key: json['key'] as String,
      label: json['label'] as String,
      type: json['type'] as String,
    );

Map<String, dynamic> _$$AdditionalFilterDtoImplToJson(
        _$AdditionalFilterDtoImpl instance) =>
    <String, dynamic>{
      'key': instance.key,
      'label': instance.label,
      'type': instance.type,
    };

_$CityDtoImpl _$$CityDtoImplFromJson(Map<String, dynamic> json) =>
    _$CityDtoImpl(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      slug: json['slug'] as String,
      parentId: (json['parent_id'] as num?)?.toInt(),
      eventCount: (json['event_count'] as num?)?.toInt(),
    );

Map<String, dynamic> _$$CityDtoImplToJson(_$CityDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'slug': instance.slug,
      'parent_id': instance.parentId,
      'event_count': instance.eventCount,
    };
