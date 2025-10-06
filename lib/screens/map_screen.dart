import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:road_safety_monitor/providers/location_provider.dart';
import 'package:road_safety_monitor/services/road_service.dart';
import 'package:road_safety_monitor/widgets/speed_indicator.dart';
import 'package:road_safety_monitor/widgets/road_info_panel.dart';
import 'package:road_safety_monitor/widgets/alert_overlay.dart';
import 'package:audioplayers/audioplayers.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({Key? key}) : super(key: key);

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  final RoadService _roadService = RoadService();
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isAlertVisible = false;
  String _alertMessage = '';
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};

  @override
  void initState() {
    super.initState();
    _initLocationTracking();
  }

  Future<void> _initLocationTracking() async {
    final locationProvider = Provider.of<LocationProvider>(context, listen: false);
    await locationProvider.initializeLocation();
    
    // Start continuous location updates
    locationProvider.startLocationUpdates();
    
    // Listen for speed limit violations
    locationProvider.addListener(() {
      _checkSpeedLimit(locationProvider);
      _updateMapCamera(locationProvider);
    });
  }

  Future<void> _updateMapCamera(LocationProvider locationProvider) async {
    if (locationProvider.currentLocation == null) return;
    
    final controller = await _controller.future;
    final currentLocation = locationProvider.currentLocation!;
    
    // Update camera position to follow the driver
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(
            currentLocation.latitude,
            currentLocation.longitude,
          ),
          zoom: 17,
          bearing: currentLocation.heading,
          tilt: 45,
        ),
      ),
    );
    
    // Update marker for current location
    setState(() {
      _markers = {
        Marker(
          markerId: const MarkerId('current_location'),
          position: LatLng(
            currentLocation.latitude,
            currentLocation.longitude,
          ),
          rotation: currentLocation.heading,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        ),
      };
      
      // Update polyline for the path
      if (locationProvider.locationHistory.length > 1) {
        _polylines = {
          Polyline(
            polylineId: const PolylineId('path'),
            points: locationProvider.locationHistory
                .map((loc) => LatLng(loc.latitude, loc.longitude))
                .toList(),
            color: Colors.blue,
            width: 5,
          ),
        };
      }
    });
  }

  void _checkSpeedLimit(LocationProvider locationProvider) async {
    if (locationProvider.currentLocation == null) return;
    
    final currentSpeed = locationProvider.currentSpeed;
    final roadType = locationProvider.currentRoadType;
    final speedLimit = _roadService.getSpeedLimit(roadType);
    
    if (currentSpeed > speedLimit) {
      // Play alert sound
      await _audioPlayer.play(AssetSource('sounds/alert.mp3'));
      
      setState(() {
        _isAlertVisible = true;
        _alertMessage = 'Slow down! Speed limit for ${_roadService.getRoadTypeName(roadType)} is $speedLimit km/h';
      });
      
      // Hide alert after 3 seconds
      Timer(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _isAlertVisible = false;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<LocationProvider>(
        builder: (context, locationProvider, child) {
          final currentLocation = locationProvider.currentLocation;
          
          if (currentLocation == null) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Acquiring location...'),
                ],
              ),
            );
          }
          
          final cameraPosition = CameraPosition(
            target: LatLng(
              currentLocation.latitude,
              currentLocation.longitude,
            ),
            zoom: 17,
            bearing: currentLocation.heading,
            tilt: 45,
          );
          
          return Stack(
            children: [
              GoogleMap(
                mapType: MapType.normal,
                initialCameraPosition: cameraPosition,
                myLocationEnabled: true,
                myLocationButtonEnabled: true,
                compassEnabled: true,
                trafficEnabled: true,
                markers: _markers,
                polylines: _polylines,
                onMapCreated: (GoogleMapController controller) {
                  _controller.complete(controller);
                },
              ),
              Positioned(
                top: 50,
                left: 0,
                right: 0,
                child: RoadInfoPanel(
                  roadType: locationProvider.currentRoadType,
                  trafficCondition: locationProvider.trafficCondition,
                  specialZone: locationProvider.specialZone,
                ),
              ),
              Positioned(
                bottom: 30,
                right: 30,
                child: SpeedIndicator(
                  currentSpeed: locationProvider.currentSpeed,
                  speedLimit: _roadService.getSpeedLimit(locationProvider.currentRoadType),
                ),
              ),
              if (_isAlertVisible)
                AlertOverlay(message: _alertMessage),
            ],
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    final locationProvider = Provider.of<LocationProvider>(context, listen: false);
    locationProvider.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }
}
