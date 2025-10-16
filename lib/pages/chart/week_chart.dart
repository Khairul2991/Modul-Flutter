import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class WeekChart extends StatefulWidget {
  final String waterMeterId;
  const WeekChart({Key? key, required this.waterMeterId}) : super(key: key);

  @override
  State<WeekChart> createState() => _WeekChartState();
}

class _WeekChartState extends State<WeekChart> {
  List<ChartSampleData> chartData = [];
  bool isLoading = true;
  String weekRange = '';

  DateTime? _selectedStartDate;
  DateTime? _selectedEndDate;

  @override
  void initState() {
    super.initState();
    _initializeWeekRange();
  }

  void _initializeWeekRange() {
    final now = DateTime.now();

    // Tentukan minggu berjalan (Senin - Minggu)
    final startOfWeek =
    now.subtract(Duration(days: now.weekday - DateTime.monday));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));

    _selectedStartDate = startOfWeek;
    _selectedEndDate = endOfWeek;

    _updateWeekRangeText();
    _fetchChartData(startOfWeek, endOfWeek);
  }

  void _updateWeekRangeText() {
    final start = _selectedStartDate!;
    final end = _selectedEndDate!;
    final formatter = DateFormat('d MMM yyyy');
    setState(() {
      weekRange = '${formatter.format(start)} - ${formatter.format(end)}';
    });
  }

  Future<void> _fetchChartData(DateTime start, DateTime end) async {
    setState(() => isLoading = true);

    const url = 'https://mp187d82884f09239ed4.free.beeceptor.com/data';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        // Filter hanya data dalam rentang tanggal yang dipilih
        final filteredData = data.where((item) {
          final time = DateTime.parse(item['time']);
          return time.isAfter(start.subtract(const Duration(seconds: 1))) &&
              time.isBefore(end.add(const Duration(days: 1)));
        }).toList();

        // Kelompokkan berdasarkan hari
        final Map<String, double> dailyTotals = {};
        for (var item in filteredData) {
          final time = DateTime.parse(item['time']);
          final dayName = DateFormat('E').format(time); // Contoh: Mon, Tue
          final flow = (item['flow'] as num).toDouble();

          dailyTotals.update(dayName, (v) => v + flow, ifAbsent: () => flow);
        }

        // Urutkan sesuai urutan hari (Senin - Minggu)
        final orderedDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        final sortedData = orderedDays
            .map((d) => ChartSampleData(
              x: d,
              y: dailyTotals.containsKey(d) ? dailyTotals[d]! : 0.0,
            ))
            .toList();

        setState(() {
          chartData = sortedData;
        });
      } else {
        debugPrint('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching data: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _selectWeek(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime firstDate = now.subtract(const Duration(days: 730));
    final DateTime lastDate = now.add(const Duration(days: 730));

    final pickedRange = await showDateRangePicker(
      context: context,
      firstDate: firstDate,
      lastDate: lastDate,
      initialDateRange: DateTimeRange(
        start: _selectedStartDate!,
        end: _selectedEndDate!,
      ),
    );

    if (pickedRange != null) {
      // Pastikan rentang ≤ 7 hari
      final daysDiff =
          pickedRange.end.difference(pickedRange.start).inDays + 1;
      if (daysDiff > 7) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please select a range of 7 days or less!'),
        ));
        return;
      }

      setState(() {
        _selectedStartDate = pickedRange.start;
        _selectedEndDate = pickedRange.end;
        _updateWeekRangeText();
      });

      await _fetchChartData(pickedRange.start, pickedRange.end);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalUsage =
    chartData.fold(0.0, (sum, data) => sum + (data.y ?? 0.0));

    return isLoading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
      onRefresh: () =>
          _fetchChartData(_selectedStartDate!, _selectedEndDate!),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        weekRange,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      const Text("Total usage this week",
                          style: TextStyle(fontSize: 14)),
                      Text('${totalUsage.toStringAsFixed(4)} m³',
                          style: const TextStyle(fontSize: 14)),
                    ],
                  ),
                  ElevatedButton(
                    onPressed: () => _selectWeek(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Colors.black),
                    ),
                    child: const Text(
                      "Select Week",
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 50),
              SizedBox(
                height: 300,
                child: SfCartesianChart(
                  primaryXAxis: const CategoryAxis(
                    majorGridLines: MajorGridLines(width: 0),
                    axisLine: AxisLine(width: 1, color: Colors.black),
                  ),
                  primaryYAxis: const NumericAxis(
                    axisLine: AxisLine(width: 1, color: Colors.black),
                    majorGridLines: MajorGridLines(width: 0),
                    labelFormat: '{value}',
                  ),
                  tooltipBehavior: TooltipBehavior(enable: true),
                  series: <ColumnSeries<ChartSampleData, String>>[
                    ColumnSeries<ChartSampleData, String>(
                      dataSource: chartData,
                      xValueMapper: (data, _) => data.x,
                      yValueMapper: (data, _) => data.y,
                      color: const Color(0xFF2CA7FF),
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(50)),
                      isTrackVisible: true,
                      trackColor: const Color(0xFFC0C0C0),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ChartSampleData {
  final String x;
  final double? y;
  ChartSampleData({required this.x, required this.y});
}
