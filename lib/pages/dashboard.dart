import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../l10n/app_localizations.dart';
import '../settings/language_dropdown.dart';
import 'chart_page.dart';
import 'login_page.dart';
import 'package:http/http.dart' as http;


class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final AppLocalizations _appLocalizations = AppLocalizations();
  List<Map<String, dynamic>> waterMeterData = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    // Daftarkan callback untuk refresh UI ketika bahasa berubah
    _appLocalizations.onLanguageChanged = _refreshOnLanguageChange;
    _fetchData();
  }

  void _refreshOnLanguageChange() {
    setState(() {});
  }

  Future<void> _fetchData() async {
    setState(() {
      isLoading = true;
    });

    const url = 'https://mp1151923c2f7bff0e4e.free.beeceptor.com/data';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        // Parse the JSON response
        final List<dynamic> data = jsonDecode(response.body);

        // Convert the data to the expected format
        setState(() {
          waterMeterData = data.map((item) => {
            'id': item['id'],
            'address': item['address'],
            'totalToday': item['totalToday']
          }).toList();
        });
      } else {
        print('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      print('Error: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_appLocalizations.translate('appTitle')),
        actions: [
          LanguageDropdown(onLanguageChanged: _refreshOnLanguageChange),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await GoogleSignIn().disconnect();
              await FirebaseAuth.instance.signOut();
              await GoogleSignIn().signOut();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
          )
        ],
        elevation: 2.0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: Container(
            height: 1.0,
            color: Colors.black,
          ),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : waterMeterData.isEmpty
          ? Center(child: Text(_appLocalizations.translate('noDataAvailable'))
          )
          : Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.builder(
          itemCount: waterMeterData.length,
          itemBuilder: (context, index) {
            final meter = waterMeterData[index];
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${_appLocalizations.translate('waterMeterID')} : ${meter['id']}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text("${_appLocalizations.translate('address')} : ${meter['address']}"),
                    Text("${_appLocalizations.translate('totalToday')} : ${meter['totalToday']} m³"),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: TextButton(
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChartPage(
                                waterMeterId: meter['id'],
                              ),
                            ),
                          );
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _appLocalizations.translate('details'),
                              style: const TextStyle(
                                color: Color(0xFF595959),
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 5),
                            const Icon(
                              Icons.arrow_forward,
                              size: 16,
                              color: Color(0xFF595959),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
