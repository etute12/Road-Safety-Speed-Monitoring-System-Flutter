import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:road_safety_monitor/providers/location_provider.dart';
import 'package:road_safety_monitor/screens/map_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => LocationProvider(),
      child: MaterialApp(
        title: 'Road Safety Monitor',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          useMaterial3: true,
        ),
        home: const MapScreen(),
      ),
    );
  }
}
