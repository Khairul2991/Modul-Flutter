import 'package:flutter/material.dart';

class MonthChart extends StatefulWidget {
  final String waterMeterId;
  const MonthChart({super.key, required this.waterMeterId});

  @override
  State<MonthChart> createState() => _MonthChartState();
}

class _MonthChartState extends State<MonthChart> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(
          child: Text(
            'Month Chart Content Goes Here',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
        ),
      ),
    );
  }
}
