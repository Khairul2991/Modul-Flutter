import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'chart/custom_chart.dart';
import 'chart/day_chart.dart';
import 'chart/month_chart.dart';
import 'chart/week_chart.dart';

class ChartPage extends StatefulWidget {
  final String waterMeterId;

  const ChartPage({super.key, required this.waterMeterId});

  @override
  _ChartPageState createState() => _ChartPageState();
}

class _ChartPageState extends State<ChartPage> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
  }

  Widget _buildChartButton(String label, int index, bool isFirst, bool isLast) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.only(
          left: isFirst ? 0 : 6,
          right: isLast ? 0 : 6,
        ),
        child: ElevatedButton(
          onPressed: () {
            setState(() {
              _selectedIndex = index;
            });
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: _selectedIndex == index ? const Color(0xFF2CA7FF) : null,
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: const BorderSide(color: Colors.black, width: 1),
            ),
            elevation: 3,
            // Fixed height and full width
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              AppLocalizations().translate(label),
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> contentWidgets = [
      DayChart(waterMeterId: widget.waterMeterId),
      WeekChart(waterMeterId: widget.waterMeterId),
      MonthChart(waterMeterId: widget.waterMeterId),
      CustomChart(waterMeterId: widget.waterMeterId),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.waterMeterId),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(4.0),
          child: Divider(color: Colors.black),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Use Row to align buttons with space between
            Row(
              children: [
                _buildChartButton('Day', 0, true, false),
                _buildChartButton('Week', 1, false, false),
                _buildChartButton('Month', 2, false, false),
                _buildChartButton('Custom', 3, false, true),
              ],
            ),

            const SizedBox(height: 20),
            Expanded(
              child: IndexedStack(
                index: _selectedIndex,
                children: contentWidgets,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
