import 'dart:convert';
import 'package:carenes/app/data/models/place_search_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class GooglePlacesService {
  final String apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '';

  Future<List<PlaceSearchModel>> searchPlaces(String input) async {
    if (apiKey.isEmpty) {
      if (kDebugMode) debugPrint('GooglePlacesService: API key is empty!');
      return [];
    }

    final String url =
        'https://maps.googleapis.com/maps/api/place/autocomplete/json'
        '?input=${Uri.encodeComponent(input)}&key=$apiKey&types=address';

    try {
      final response = await http.get(Uri.parse(url));
      final jsonResponse = json.decode(response.body);
      final status = jsonResponse['status'] as String? ?? 'UNKNOWN';

      if (kDebugMode) {
        debugPrint('Places API status: $status');
        if (status != 'OK' && status != 'ZERO_RESULTS') {
          debugPrint(
              'Places error message: ${jsonResponse['error_message'] ?? 'none'}');
        }
      }

      if (status == 'OK') {
        return (jsonResponse['predictions'] as List)
            .map((result) => PlaceSearchModel.fromJson(result))
            .toList();
      } else if (status == 'ZERO_RESULTS') {
        return []; // No suggestions — not an error
      } else {
        // REQUEST_DENIED, INVALID_REQUEST, OVER_QUERY_LIMIT, etc.
        return [];
      }
    } catch (e) {
      if (kDebugMode) debugPrint('GooglePlacesService exception: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> getPlaceDetails(String placeId) async {
    final String url =
        'https://maps.googleapis.com/maps/api/place/details/json'
        '?place_id=$placeId&key=$apiKey';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      var jsonResponse = json.decode(response.body);
      final status = jsonResponse['status'] as String? ?? 'UNKNOWN';

      if (kDebugMode) debugPrint('Place Details API status: $status');

      if (status == 'OK') {
        return jsonResponse['result']['geometry']['location'];
      } else {
        throw Exception(
            'Place details error: $status — ${jsonResponse['error_message'] ?? ''}');
      }
    } else {
      throw Exception(
          'Place details HTTP error: ${response.statusCode}');
    }
  }
}
