import 'package:flutter/material.dart';

class CustomChart extends StatefulWidget {
  final String waterMeterId;
  const CustomChart({super.key, required this.waterMeterId});

  @override
  State<CustomChart> createState() => _CustomChartState();
}

class _CustomChartState extends State<CustomChart> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(
          child: Text(
            'Custom Chart Content Goes Here',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
        ),
      ),
    );
  }
}
