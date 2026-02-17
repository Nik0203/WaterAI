// lib/Pages/pending_pumps_page.dart
import 'package:flutter/material.dart';
import '../api/fetch_pending_api.dart';
import '../api/fetch_pump_api.dart';
import 'pump_status_page.dart';

class PendingPumpsPage extends StatefulWidget {
  @override
  State<PendingPumpsPage> createState() => _PendingPumpsPageState();
}

class _PendingPumpsPageState extends State<PendingPumpsPage> {
  bool _loading = true;
  List<dynamic> _pumps = [];

  @override
  void initState() {
    super.initState();
    _loadPumps();
  }

  Future<void> _loadPumps() async {

    try {
      final data = await PendingPumpApi.getPendingPumps();


      if (data.isNotEmpty) {

      }

      setState(() {
        _pumps = data;
        _loading = false;
      });

    } catch (e) {

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load pumps")),
      );
    }
  }

  Future<void> _openPump(String imei) async {

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(child: CircularProgressIndicator()),
    );

    try {

      final pump = await PumpApi.searchPump(imei);

      Navigator.pop(context);

      if (pump != null) {

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PumpStatusPage(pump: pump),
          ),
        );
      } else {

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Pump not found")),
        );
      }

    } catch (e) {
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error opening pump")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: Text("Pending Field Testing Pumps")),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: _pumps.length,
        itemBuilder: (context, index) {
          final p = _pumps[index];
          final imei = p['ImeiNumber'];


          return Card(
            margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              leading: Icon(Icons.water, color: Colors.blue),
              title: Text(
                p['Pump'] ?? 'Unknown Pump',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("IMEI: ${imei ?? 'NA'}"),
                  Text("${p['VillageName']}, ${p['DistrictName']}"),
                  Text(
                    "Status: ${p['StatusToShow']}",
                    style: TextStyle(color: Colors.orange),
                  ),
                ],
              ),
              trailing: Icon(Icons.arrow_forward_ios, size: 16),
              onTap: imei == null ? null : () => _openPump(imei),
            ),
          );
        },
      ),
    );
  }
}
