import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:http/http.dart' as http;

class DayChart extends StatefulWidget {
  final String waterMeterId;
  const DayChart({super.key, required this.waterMeterId});

  @override
  State<DayChart> createState() => _DayChartState();
}

class _DayChartState extends State<DayChart> {
  bool isLoading = true;
  List<Data> chartDataUpper = [];
  double _totalWaterFlow = 0.0;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    fetchChartData();
  }

  Future<void> fetchChartData() async {
    if (!mounted) return;
    setState(() => isLoading = true);

    const url = 'https://mp187d82884f09239ed4.free.beeceptor.com/data';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        // ✅ filter data sesuai tanggal yang dipilih
        final filteredData = data.where((item) {
          final time = DateTime.parse(item['time']);
          return time.year == _selectedDate.year &&
              time.month == _selectedDate.month &&
              time.day == _selectedDate.day;
        }).toList();

        if (filteredData.isEmpty) {
          debugPrint("⚠️ Tidak ada data pada tanggal "
              "${DateFormat('dd MMM yyyy').format(_selectedDate)}");
        }

        Map<String, List<String>> timeGroupsUpper = {
          "00:00": ["00:00", "00:30", "01:00", "01:30"],
          "02:00": ["02:00", "02:30", "03:00", "03:30"],
          "04:00": ["04:00", "04:30", "05:00", "05:30"],
          "06:00": ["06:00", "06:30", "07:00", "07:30"],
          "08:00": ["08:00", "08:30", "09:00", "09:30"],
          "10:00": ["10:00", "10:30", "11:00", "11:30"]
        };

        List<Data> parsedData = filteredData
            .map((item) => Data(item['time'], (item['flow'] as num).toDouble()))
            .toList();

        List<Data> groupData(Map<String, List<String>> timeGroups) {
          List<Data> grouped = [];
          for (var entry in timeGroups.entries) {
            String label = entry.key;
            List<String> intervals = entry.value;

            for (int i = 0; i < intervals.length; i++) {
              String startStr = intervals[i];
              DateTime startTime = DateFormat('HH:mm').parse(startStr);
              DateTime endTime = startTime.add(const Duration(minutes: 30));

              double totalFlow = 0.0;
              for (var d in parsedData) {
                DateTime parsedDate = DateTime.parse(d.time);
                String formattedTime = DateFormat('HH:mm').format(parsedDate);
                DateTime dataTime = DateFormat('HH:mm').parse(formattedTime);

                if (!dataTime.isBefore(startTime) && dataTime.isBefore(endTime)) {
                  totalFlow += d.value;
                }
              }
              grouped.add(Data("$label-$i", totalFlow));
            }
          }
          return grouped;
        }

        List<Data> upper = groupData(timeGroupsUpper);
        double total = parsedData.fold(0.0, (sum, d) => sum + d.value);

        if (mounted) {
          setState(() {
            chartDataUpper = upper;
            _totalWaterFlow = total;
            isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
      debugPrint('Error fetching data: $e');
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null && pickedDate != _selectedDate) {
      setState(() {
        _selectedDate = pickedDate;
      });
      await fetchChartData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('d MMMM yyyy').format(_selectedDate);

    return isLoading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
      onRefresh: fetchChartData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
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
                        formattedDate,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Total usage Today",
                        style: TextStyle(fontSize: 14),
                      ),
                      Text(
                        "${_totalWaterFlow.toStringAsFixed(4)} m³",
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                  ElevatedButton(
                    onPressed: () => _selectDate(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Colors.black),
                      elevation: 2,
                    ),
                    child: const Text(
                      "Select Date",
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              const Text(
                "AM (00.00 - 12.00)",
                style:
                TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              const SizedBox(height: 10),

              SizedBox(
                height: 200,
                child: SfCartesianChart(
                  tooltipBehavior: TooltipBehavior(
                    enable: true,
                    tooltipPosition: TooltipPosition.pointer,
                    builder: (dynamic data, dynamic point, dynamic series,
                        int pointIndex, int seriesIndex) {
                      List<String> timeParts = data.time.split('-');
                      String groupLabel = timeParts[0];
                      int index = int.parse(timeParts[1]);

                      Map<String, List<String>> timeGroups = {
                        "00:00": ["00:00", "00:30", "01:00", "01:30"],
                        "02:00": ["02:00", "02:30", "03:00", "03:30"],
                        "04:00": ["04:00", "04:30", "05:00", "05:30"],
                        "06:00": ["06:00", "06:30", "07:00", "07:30"],
                        "08:00": ["08:00", "08:30", "09:00", "09:30"],
                        "10:00": ["10:00", "10:30", "11:00", "11:30"]
                      };

                      String specificTime = timeGroups[groupLabel]![index];
                      List<String> timeSplit = specificTime.split(':');
                      int hour = int.parse(timeSplit[0]);
                      int minute = int.parse(timeSplit[1]);
                      String endMinute =
                      (minute + 29).toString().padLeft(2, '0');
                      String formattedHour =
                      hour.toString().padLeft(2, '0');
                      String endTime = '$formattedHour:$endMinute';

                      double flowIncrement = data.value;

                      return Container(
                        color: Colors.white,
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          'Flow from $specificTime to $endTime: ${flowIncrement.toStringAsFixed(2)} m³',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
                  ),
                  plotAreaBorderWidth: 0,
                  margin: EdgeInsets.zero,
                  primaryXAxis: const CategoryAxis(
                    interval: 1,
                    edgeLabelPlacement: EdgeLabelPlacement.none,
                    labelAlignment: LabelAlignment.end,
                    majorGridLines:
                    MajorGridLines(width: 1, color: Colors.black),
                    axisLine: AxisLine(width: 1, color: Colors.black),
                    majorTickLines: MajorTickLines(width: 0),
                    labelIntersectAction:
                    AxisLabelIntersectAction.wrap,
                  ),
                  primaryYAxis: NumericAxis(
                    minimum: 0,
                    axisLine:
                    const AxisLine(width: 1, color: Colors.black),
                    majorGridLines: const MajorGridLines(width: 0),
                    numberFormat: NumberFormat.decimalPattern(),
                    decimalPlaces: 2,
                  ),
                  series: <CartesianSeries>[
                    for (int i = 0; i < 4; i++)
                      ColumnSeries<Data, String>(
                        dataSource: chartDataUpper
                            .where((data) => data.time.endsWith("-$i"))
                            .toList(),
                        isTrackVisible: true,
                        trackColor: const Color(0xFFC0C0C0),
                        xValueMapper: (Data data, _) =>
                        data.time.split('-').first,
                        yValueMapper: (Data data, _) => data.value,
                        borderRadius:
                        const BorderRadius.all(Radius.circular(15)),
                        color: const Color(0xFF2CA7FF),
                        spacing: 0.4,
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

class Data {
  final String time;
  final double value;
  Data(this.time, this.value);
}
