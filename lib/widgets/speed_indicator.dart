import 'package:flutter/material.dart';

class SpeedIndicator extends StatelessWidget {
  final double currentSpeed;
  final int speedLimit;

  const SpeedIndicator({
    Key? key,
    required this.currentSpeed,
    required this.speedLimit,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isOverSpeeding = currentSpeed > speedLimit;
    final speedPercentage = (currentSpeed / speedLimit) * 100;
    
    return Container(
      width: 150,
      height: 150,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(75),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Stack(
        children: [
          // Speed gauge background
          Center(
            child: SizedBox(
              width: 130,
              height: 130,
              child: CircularProgressIndicator(
                value: speedPercentage > 150 ? 1.0 : speedPercentage / 150,
                strokeWidth: 10,
                backgroundColor: Colors.grey.shade200,
                color: _getSpeedColor(speedPercentage),
              ),
            ),
          ),
          // Speed text
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${currentSpeed.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: isOverSpeeding ? Colors.red : Colors.black,
                  ),
                ),
                const Text(
                  'km/h',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isOverSpeeding ? Colors.red.withOpacity(0.2) : Colors.green.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Limit: $speedLimit',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isOverSpeeding ? Colors.red : Colors.green,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Color _getSpeedColor(double speedPercentage) {
    if (speedPercentage <= 80) {
      return Colors.green;
    } else if (speedPercentage <= 100) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }
}
