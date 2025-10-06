import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:road_safety_monitor/models/road_type.dart';

class RoadService {
  static const String _apiKey = 'AIzaSyAKssTi-4yuaQ4Yef0OfA7mLHWJgXwVGFU'; // Replace with your API key

  Future<RoadType> getRoadType(Position position) async {
    try {
      final url = 'https://roads.googleapis.com/v1/nearestRoads?points=${position.latitude},${position.longitude}&key=$_apiKey';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Parse the response to determine road type
        if (data['snappedPoints'] != null && data['snappedPoints'].isNotEmpty) {
          final snappedPoint = data['snappedPoints'][0];
          final placeId = snappedPoint['placeId'];

          // Get road details using the place ID
          final detailsUrl = 'https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&fields=types,address_components&key=$_apiKey';
          final detailsResponse = await http.get(Uri.parse(detailsUrl));

          if (detailsResponse.statusCode == 200) {
            final detailsData = json.decode(detailsResponse.body);
            final result = detailsData['result'];

            if (result != null) {
              final types = result['types'];
              final addressComponents = result['address_components'];

              // Determine road type based on the place types and address components
              if (types.contains('highway')) {
                return RoadType.expressway;
              } else if (types.contains('route') && _isHighway(addressComponents)) {
                return RoadType.highway;
              } else if (types.contains('route') && _isArterial(addressComponents)) {
                return RoadType.arterial;
              } else if (types.contains('route') && _isResidential(addressComponents)) {
                return RoadType.residential;
              }

              // Check for special zones - these need to be awaited since they're async
              if (await _isSchoolZone(position)) {
                return RoadType.school;
              }

              if (await _isBusinessZone(position)) {
                return RoadType.business;
              }

              if (await _isConstructionZone(position)) {
                return RoadType.construction;
              }
            }
          }
        }

        // Default to residential if we can't determine the road type
        return RoadType.residential;
      }

      return RoadType.unknown;
    } catch (e) {
      print('Error getting road type: $e');
      return RoadType.unknown;
    }
  }

  bool _isHighway(List<dynamic> addressComponents) {
    for (var component in addressComponents) {
      final types = component['types'];
      final longName = component['long_name'];

      if (types.contains('route') &&
          (longName.contains('Highway') ||
              longName.contains('Freeway') ||
              longName.contains('Motorway'))) {
        return true;
      }
    }
    return false;
  }

  bool _isArterial(List<dynamic> addressComponents) {
    for (var component in addressComponents) {
      final types = component['types'];
      final longName = component['long_name'];

      if (types.contains('route') &&
          (longName.contains('Avenue') ||
              longName.contains('Boulevard') ||
              longName.contains('Road'))) {
        return true;
      }
    }
    return false;
  }

  bool _isResidential(List<dynamic> addressComponents) {
    for (var component in addressComponents) {
      final types = component['types'];
      final longName = component['long_name'];

      if (types.contains('route') &&
          (longName.contains('Street') ||
              longName.contains('Lane') ||
              longName.contains('Drive'))) {
        return true;
      }
    }
    return false;
  }

  Future<bool> _isSchoolZone(Position position) async {
    try {
      final url = 'https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=${position.latitude},${position.longitude}&radius=200&type=school&key=$_apiKey';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['results'] != null && data['results'].isNotEmpty;
      }

      return false;
    } catch (e) {
      print('Error checking for school zone: $e');
      return false;
    }
  }

  Future<bool> _isBusinessZone(Position position) async {
    try {
      final url = 'https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=${position.latitude},${position.longitude}&radius=200&type=business|store|shopping_mall&key=$_apiKey';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['results'] != null && data['results'].isNotEmpty;
      }

      return false;
    } catch (e) {
      print('Error checking for business zone: $e');
      return false;
    }
  }

  Future<bool> _isConstructionZone(Position position) async {
    // This is more challenging as there's no direct API for construction zones
    // In a real app, you might use a specialized API or database for this
    // For now, we'll check for construction-related businesses nearby
    try {
      final url = 'https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=${position.latitude},${position.longitude}&radius=100&keyword=construction&key=$_apiKey';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['results'] != null && data['results'].isNotEmpty;
      }

      return false;
    } catch (e) {
      print('Error checking for construction zone: $e');
      return false;
    }
  }

  int getSpeedLimit(RoadType roadType) {
    // Speed limits in km/h
    switch (roadType) {
      case RoadType.expressway:
        return 100;
      case RoadType.highway:
        return 80;
      case RoadType.arterial:
        return 60;
      case RoadType.residential:
        return 30;
      case RoadType.construction:
        return 20;
      case RoadType.business:
        return 40;
      case RoadType.school:
        return 25;
      case RoadType.unknown:
        return 50;
    }
  }

  String getRoadTypeName(RoadType roadType) {
    switch (roadType) {
      case RoadType.expressway:
        return 'Expressway';
      case RoadType.highway:
        return 'Highway';
      case RoadType.arterial:
        return 'Arterial Road';
      case RoadType.residential:
        return 'Residential Street';
      case RoadType.construction:
        return 'Construction Zone';
      case RoadType.business:
        return 'Business Zone';
      case RoadType.school:
        return 'School Zone';
      case RoadType.unknown:
        return 'Unknown Road';
    }
  }
}
