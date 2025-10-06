import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:road_safety_monitor/models/traffic_condition.dart';

class TrafficService {
  static const String _apiKey = 'AIzaSyAKssTi-4yuaQ4Yef0OfA7mLHWJgXwVGFU'; // Replace with your API key
  
  Future<TrafficCondition> getTrafficCondition(Position position) async {
    try {
      // Use the Google Maps Distance Matrix API to get traffic conditions
      // We'll calculate the time it takes to travel a short distance ahead
      final destinationLat = position.latitude + 0.01; // Roughly 1km ahead
      final destinationLng = position.longitude + 0.01;
      
      final url = 'https://maps.googleapis.com/maps/api/distancematrix/json?origins=${position.latitude},${position.longitude}&destinations=$destinationLat,$destinationLng&departure_time=now&key=$_apiKey';
      
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['rows'] != null && 
            data['rows'].isNotEmpty && 
            data['rows'][0]['elements'] != null && 
            data['rows'][0]['elements'].isNotEmpty) {
          
          final element = data['rows'][0]['elements'][0];
          
          if (element['status'] == 'OK') {
            final durationInTraffic = element['duration_in_traffic']['value']; // seconds
            final normalDuration = element['duration']['value']; // seconds
            
            // Calculate traffic ratio (how much longer it takes compared to normal)
            final trafficRatio = durationInTraffic / normalDuration;
            
            if (trafficRatio > 2.0) {
              return TrafficCondition.congested;
            } else if (trafficRatio > 1.5) {
              return TrafficCondition.heavy;
            } else if (trafficRatio > 1.2) {
              return TrafficCondition.normal;
            } else {
              return TrafficCondition.light;
            }
          }
        }
      }
      
      return TrafficCondition.unknown;
    } catch (e) {
      print('Error getting traffic condition: $e');
      return TrafficCondition.unknown;
    }
  }
  
  String getTrafficConditionName(TrafficCondition condition) {
    switch (condition) {
      case TrafficCondition.light:
        return 'Light Traffic';
      case TrafficCondition.normal:
        return 'Normal Traffic';
      case TrafficCondition.heavy:
        return 'Heavy Traffic';
      case TrafficCondition.congested:
        return 'Traffic Congestion';
      case TrafficCondition.unknown:
        return 'Unknown Traffic';
    }
  }
}
