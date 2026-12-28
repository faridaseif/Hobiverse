// Owner: M4.
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/geo_point.dart';
import 'address_service.dart';

/// Looks up addresses with Nominatim, OpenStreetMap's free service.
/// Its rules: at most one request a second, only when the user asks, and the
/// app says who it is. So this runs only when someone confirms a pin.
class NominatimAddressService implements AddressService {
  /// Creates the service. Tests pass their own [client].
  NominatimAddressService({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

  static const _patience = Duration(seconds: 8);

  @override
  Future<String?> addressOf(GeoPoint point, String languageCode) async {
    final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
      'format': 'jsonv2',
      'lat': point.lat.toStringAsFixed(5),
      'lon': point.lng.toStringAsFixed(5),
      'zoom': '18',
      'accept-language': languageCode,
    });
    final response = await _client.get(uri, headers: {
      // A browser sends the site's address instead and refuses this header.
      if (!kIsWeb) 'User-Agent': 'com.hobiverse.hobiverse',
    }).timeout(_patience);
    if (response.statusCode != 200) {
      throw Exception('address lookup failed: ${response.statusCode}');
    }
    final body = jsonDecode(utf8.decode(response.bodyBytes));
    if (body is! Map<String, dynamic>) return null;
    return shortAddress(body, languageCode);
  }

  /// "Place, street, district, city" from Nominatim's answer, or null.
  static String? shortAddress(Map<String, dynamic> body, String languageCode) {
    final address = body['address'];
    if (address is! Map<String, dynamic>) return null;
    // The first of these that the answer has.
    String? first(List<String> keys) {
      for (final key in keys) {
        final value = address[key];
        if (value is String && value.trim().isNotEmpty) return value.trim();
      }
      return null;
    }

    final name = body['name'];
    final parts = <String>[];
    for (final part in [
      name is String ? name.trim() : null,
      first(['road', 'pedestrian', 'square']),
      first(['neighbourhood', 'suburb', 'quarter', 'city_district']),
      first(['city', 'town', 'village', 'state']),
    ]) {
      if (part == null || part.isEmpty || parts.contains(part)) continue;
      parts.add(part);
    }
    if (parts.isEmpty) return null;
    return parts.join(languageCode == 'ar' ? '، ' : ', ');
  }
}
