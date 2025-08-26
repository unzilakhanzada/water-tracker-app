import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const DailyWaterTrackerApp());
}

class DailyWaterTrackerApp extends StatelessWidget {
  const DailyWaterTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daily Water Tracker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const WaterTrackerScreen(),
    );
  }
}

class WaterTrackerScreen extends StatefulWidget {
  const WaterTrackerScreen({super.key});

  @override
  State<WaterTrackerScreen> createState() => _WaterTrackerScreenState();
}

class _WaterTrackerScreenState extends State<WaterTrackerScreen> {
  int _waterCount = 0;
  String _lastSavedDate = "";

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int savedCount = prefs.getInt('waterCount') ?? 0;
    String savedDate = prefs.getString('lastDate') ?? "";

    String today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    if (savedDate == today) {
      setState(() {
        _waterCount = savedCount;
        _lastSavedDate = savedDate;
      });
    } else {
      // new day → reset
      setState(() {
        _waterCount = 0;
        _lastSavedDate = today;
      });
      await prefs.setInt('waterCount', 0);
      await prefs.setString('lastDate', today);
    }
  }

  Future<void> _incrementWater() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _waterCount++;
    });
    await prefs.setInt('waterCount', _waterCount);
    await prefs.setString(
        'lastDate', DateFormat('yyyy-MM-dd').format(DateTime.now()));
  }

  Future<void> _resetWater() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _waterCount = 0;
    });
    await prefs.setInt('waterCount', 0);
    await prefs.setString(
        'lastDate', DateFormat('yyyy-MM-dd').format(DateTime.now()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daily Water Tracker"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetWater,
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.local_drink, size: 80, color: Colors.blue),
            const SizedBox(height: 20),
            Text(
              "Glasses Drank Today",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              "$_waterCount",
              style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: _incrementWater,
              icon: const Icon(Icons.add),
              label: const Text("Add a Glass"),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                textStyle: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
