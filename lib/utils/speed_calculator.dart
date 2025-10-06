import 'package:geolocator/geolocator.dart';

class SpeedCalculator {
  // Calculate speed from two positions
  static double calculateSpeed(Position previous, Position current) {
    // Calculate time difference in seconds
    final timeDiff = current.timestamp.difference(previous.timestamp).inMilliseconds / 1000;
    
    // Calculate distance in meters
    final distance = Geolocator.distanceBetween(
      previous.latitude,
      previous.longitude,
      current.latitude,
      current.longitude,
    );
    
    // Calculate speed in m/s
    final speedMps = distance / timeDiff;
    
    // Convert to km/h
    return speedMps * 3.6;
  }
}
