import 'package:flutter/material.dart';
import 'package:road_safety_monitor/models/road_type.dart';
import 'package:road_safety_monitor/models/traffic_condition.dart';
import 'package:road_safety_monitor/models/special_zone.dart';
import 'package:road_safety_monitor/services/road_service.dart';
import 'package:road_safety_monitor/services/traffic_service.dart';
import 'package:road_safety_monitor/services/zone_service.dart';

class RoadInfoPanel extends StatelessWidget {
  final RoadType roadType;
  final TrafficCondition trafficCondition;
  final SpecialZone? specialZone;
  
  final RoadService _roadService = RoadService();
  final TrafficService _trafficService = TrafficService();
  final ZoneService _zoneService = ZoneService();

  RoadInfoPanel({
    Key? key,
    required this.roadType,
    required this.trafficCondition,
    required this.specialZone,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_getRoadIcon(roadType), color: _getRoadColor(roadType)),
              const SizedBox(width: 8),
              Text(
                _roadService.getRoadTypeName(roadType),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getRoadColor(roadType).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_roadService.getSpeedLimit(roadType)} km/h',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: _getRoadColor(roadType),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(_getTrafficIcon(trafficCondition), color: _getTrafficColor(trafficCondition)),
              const SizedBox(width: 8),
              Text(
                _trafficService.getTrafficConditionName(trafficCondition),
                style: const TextStyle(
                  fontSize: 14,
                ),
              ),
            ],
          ),
          if (specialZone != null && specialZone != SpecialZone.none) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(_getZoneIcon(specialZone!), color: _getZoneColor(specialZone!)),
                const SizedBox(width: 8),
                Text(
                  _zoneService.getZoneName(specialZone),
                  style: const TextStyle(
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
  
  IconData _getRoadIcon(RoadType roadType) {
    switch (roadType) {
      case RoadType.expressway:
        return Icons.directions_car;
      case RoadType.highway:
        return Icons.directions_car;
      case RoadType.arterial:
        return Icons.directions_car;
      case RoadType.residential:
        return Icons.home;
      case RoadType.construction:
        return Icons.construction;
      case RoadType.business:
        return Icons.business;
      case RoadType.school:
        return Icons.school;
      case RoadType.unknown:
        return Icons.help_outline;
    }
  }
  
  Color _getRoadColor(RoadType roadType) {
    switch (roadType) {
      case RoadType.expressway:
        return Colors.blue;
      case RoadType.highway:
        return Colors.blue.shade700;
      case RoadType.arterial:
        return Colors.green;
      case RoadType.residential:
        return Colors.teal;
      case RoadType.construction:
        return Colors.orange;
      case RoadType.business:
        return Colors.purple;
      case RoadType.school:
        return Colors.red;
      case RoadType.unknown:
        return Colors.grey;
    }
  }
  
  IconData _getTrafficIcon(TrafficCondition condition) {
    switch (condition) {
      case TrafficCondition.light:
        return Icons.directions_car;
      case TrafficCondition.normal:
        return Icons.traffic;
      case TrafficCondition.heavy:
        return Icons.traffic;
      case TrafficCondition.congested:
        return Icons.traffic;
      case TrafficCondition.unknown:
        return Icons.help_outline;
    }
  }
  
  Color _getTrafficColor(TrafficCondition condition) {
    switch (condition) {
      case TrafficCondition.light:
        return Colors.green;
      case TrafficCondition.normal:
        return Colors.orange;
      case TrafficCondition.heavy:
        return Colors.deepOrange;
      case TrafficCondition.congested:
        return Colors.red;
      case TrafficCondition.unknown:
        return Colors.grey;
    }
  }
  
  IconData _getZoneIcon(SpecialZone zone) {
    switch (zone) {
      case SpecialZone.school:
        return Icons.school;
      case SpecialZone.construction:
        return Icons.construction;
      case SpecialZone.business:
        return Icons.business;
      case SpecialZone.residential:
        return Icons.home;
      case SpecialZone.none:
        return Icons.help_outline;
    }
  }
  
  Color _getZoneColor(SpecialZone zone) {
    switch (zone) {
      case SpecialZone.school:
        return Colors.red;
      case SpecialZone.construction:
        return Colors.orange;
      case SpecialZone.business:
        return Colors.purple;
      case SpecialZone.residential:
        return Colors.teal;
      case SpecialZone.none:
        return Colors.grey;
    }
  }
}
