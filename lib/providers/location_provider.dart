import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:road_safety_monitor/models/road_type.dart';
import 'package:road_safety_monitor/models/traffic_condition.dart';
import 'package:road_safety_monitor/models/special_zone.dart';
import 'package:road_safety_monitor/services/road_service.dart';
import 'package:road_safety_monitor/services/traffic_service.dart';
import 'package:road_safety_monitor/services/zone_service.dart';

class LocationProvider with ChangeNotifier {
  Position? _currentLocation;
  double _currentSpeed = 0;
  RoadType _currentRoadType = RoadType.residential;
  TrafficCondition _trafficCondition = TrafficCondition.normal;
  SpecialZone? _specialZone;
  List<Position> _locationHistory = [];
  
  final RoadService _roadService = RoadService();
  final TrafficService _trafficService = TrafficService();
  final ZoneService _zoneService = ZoneService();
  
  StreamSubscription<Position>? _positionStreamSubscription;

  Position? get currentLocation => _currentLocation;
  double get currentSpeed => _currentSpeed;
  RoadType get currentRoadType => _currentRoadType;
  TrafficCondition get trafficCondition => _trafficCondition;
  SpecialZone? get specialZone => _specialZone;
  List<Position> get locationHistory => _locationHistory;

  Future<void> initializeLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Location services are not enabled
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // Permissions are denied
        return Future.error('Location permissions are denied');
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever
      return Future.error(
        'Location permissions are permanently denied, we cannot request permissions.');
    }

    // Get the current position
    _currentLocation = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high
    );
    _locationHistory.add(_currentLocation!);
    notifyListeners();
  }

  void startLocationUpdates() {
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5,
    );

    _positionStreamSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen((Position position) async {
      _currentLocation = position;
      _locationHistory.add(position);
      
      // Keep only the last 100 positions to avoid memory issues
      if (_locationHistory.length > 100) {
        _locationHistory.removeAt(0);
      }
      
      // Convert m/s to km/h
      _currentSpeed = position.speed * 3.6;
      
      // Get road type from the road service
      _currentRoadType = await _roadService.getRoadType(position);
      
      // Get traffic condition from the traffic service
      _trafficCondition = await _trafficService.getTrafficCondition(position);
      
      // Get special zone from the zone service
      _specialZone = await _zoneService.getSpecialZone(position);
      
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _positionStreamSubscription?.cancel();
    super.dispose();
  }
}
