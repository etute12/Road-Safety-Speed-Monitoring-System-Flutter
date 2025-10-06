import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:road_safety_monitor/models/special_zone.dart';

class ZoneService {
  static const String _apiKey = 'AIzaSyAKssTi-4yuaQ4Yef0OfA7mLHWJgXwVGFU'; // Replace with your API key
  
  Future<SpecialZone?> getSpecialZone(Position position) async {
    try {
      // Check for school zones
      if (await _isNearSchool(position)) {
        return SpecialZone.school;
      }
      
      // Check for construction zones
      if (await _isInConstructionZone(position)) {
        return SpecialZone.construction;
      }
      
      // Check for business zones
      if (await _isInBusinessZone(position)) {
        return SpecialZone.business;
      }
      
      // Check for residential zones
      if (await _isInResidentialZone(position)) {
        return SpecialZone.residential;
      }
      
      return SpecialZone.none;
    } catch (e) {
      print('Error getting special zone: $e');
      return null;
    }
  }
  
  Future<bool> _isNearSchool(Position position) async {
    final url = 'https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=${position.latitude},${position.longitude}&radius=200&type=school&key=$_apiKey';
    
    final response = await http.get(Uri.parse(url));
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['results'] != null && data['results'].isNotEmpty;
    }
    
    return false;
  }
  
  Future<bool> _isInConstructionZone(Position position) async {
    // This would ideally use a specialized API or database for construction zones
    // For now, we'll check for construction-related businesses nearby
    final url = 'https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=${position.latitude},${position.longitude}&radius=100&keyword=construction&key=$_apiKey';
    
    final response = await http.get(Uri.parse(url));
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['results'] != null && data['results'].isNotEmpty;
    }
    
    return false;
  }
  
  Future<bool> _isInBusinessZone(Position position) async {
    final url = 'https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=${position.latitude},${position.longitude}&radius=200&type=store|shopping_mall|restaurant|office&key=$_apiKey';
    
    final response = await http.get(Uri.parse(url));
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['results'] != null && data['results'].length > 3; // If there are multiple businesses nearby
    }
    
    return false;
  }
  
  Future<bool> _isInResidentialZone(Position position) async {
    final url = 'https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=${position.latitude},${position.longitude}&radius=200&type=residential|housing|apartment&key=$_apiKey';
    
    final response = await http.get(Uri.parse(url));
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['results'] != null && data['results'].isNotEmpty;
    }
    
    return false;
  }
  
  String getZoneName(SpecialZone? zone) {
    if (zone == null) return 'No Special Zone';
    
    switch (zone) {
      case SpecialZone.school:
        return 'School Zone';
      case SpecialZone.construction:
        return 'Construction Zone';
      case SpecialZone.business:
        return 'Business Zone';
      case SpecialZone.residential:
        return 'Residential Zone';
      case SpecialZone.none:
        return 'No Special Zone';
    }
  }
}
