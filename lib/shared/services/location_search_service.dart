import 'dart:convert';
import 'package:http/http.dart' as http;

class PlaceSearchResult {
  final String displayName;
  final double latitude;
  final double longitude;
  final String? address;

  PlaceSearchResult({
    required this.displayName,
    required this.latitude,
    required this.longitude,
    this.address,
  });

  factory PlaceSearchResult.fromJson(Map<String, dynamic> json) {
    return PlaceSearchResult(
      displayName: json['display_name'] ?? '',
      latitude: double.parse(json['lat'] ?? '0'),
      longitude: double.parse(json['lon'] ?? '0'),
      address: json['address']?['road'] ?? json['address']?['city'],
    );
  }
}

class LocationSearchService {
  static const String _baseUrl = 'https://nominatim.openstreetmap.org';

  /// Search for places using Nominatim (OpenStreetMap) API
  /// Returns a list of search results
  static Future<List<PlaceSearchResult>> searchPlaces(String query) async {
    if (query.isEmpty) return [];

    try {
      final response = await http.get(
        Uri.parse(
          '$_baseUrl/search?q=$query&format=json&addressdetails=1&limit=5',
        ),
        headers: {
          'User-Agent': 'DigitalTripPlanner/1.0',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => PlaceSearchResult.fromJson(item)).toList();
      } else {
        print('Error searching places: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Exception while searching places: $e');
      return [];
    }
  }

  /// Reverse geocode - get place name from coordinates
  static Future<String?> getPlaceFromCoordinates(
      double latitude, double longitude) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$_baseUrl/reverse?lat=$latitude&lon=$longitude&format=json',
        ),
        headers: {
          'User-Agent': 'DigitalTripPlanner/1.0',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['display_name'];
      }
      return null;
    } catch (e) {
      print('Exception while reverse geocoding: $e');
      return null;
    }
  }
}
