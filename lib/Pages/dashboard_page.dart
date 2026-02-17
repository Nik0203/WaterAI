// dashboard_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:wattr_ai/Pages/pending_pumps_page.dart';
import 'package:wattr_ai/Pages/pump_details.dart';
import 'package:wattr_ai/Pages/pump_status_page.dart';
import 'package:wattr_ai/models/form_data.dart';
import '../api/fetch_pump_api.dart';
import '../services/camera_service.dart';
import 'general_info_page.dart';
import 'pump_form_navigation.dart';
import 'app_login_page.dart';

class DashboardPage extends StatefulWidget {


  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {

  List<FormData> _forms = [];
  List<FormData> _filteredForms = [];
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;

  final Color _orange = Color(0xFFFF9800);
  final Color _lightBlue = Color(0xFFE3F2FD);

  final String baseUrl = 'https://phmc.bitbison.in/appadapter_installer.asmx';

  @override
  void initState() {
    super.initState();

    _refreshTokenOnStart().then((_) => _loadForms());
  }

  Future<void> _refreshTokenOnStart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final username = prefs.getString('username');
      final password = prefs.getString('password');

      if (username != null && password != null && username.isNotEmpty && password.isNotEmpty) {
        final uri = Uri.parse('$baseUrl/login?UserName=$username&Password=$password&From=Mobile');
        final res = await http.get(uri);
        if (res.statusCode == 200) {
          final body = json.decode(res.body);
          final token = body['Token'];
          if (token != null && token is String && token.isNotEmpty) {
            await prefs.setString('accessToken', token);
            print('Token refreshed on startup');
          } else {
            print('No token returned during refresh');
          }
        } else {
          print('Refresh token failed code: ${res.statusCode}');
        }
      } else {
        print('No stored username/password for token refresh');
      }
    } catch (e) {
      print('Token refresh error: $e');
    }
  }

  Future<void> _loadForms() async {
    await Future.delayed(Duration(seconds: 1));
    setState(() {
      _forms = [];
      _filteredForms = [];
      _isLoading = false;
    });
  }

  void _searchForms(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredForms = _forms;
      });
    } else {
      setState(() {
        _filteredForms = _forms.where((form) {
          return form.farmerName?.toLowerCase().contains(query.toLowerCase()) == true ||
              form.village?.toLowerCase().contains(query.toLowerCase()) == true ||
              form.mobile?.contains(query) == true;
        }).toList();
      });
    }
  }

  // void _createNewForm() {
  //   Navigator.push(
  //     context,
  //     MaterialPageRoute(
  //       builder: (context) =>GeneralInfoPage();     // PumpFormNavigationPage(),
  //     ),
  //   );
  // }
  _createNewForm() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GeneralInfoPage(
          formData: FormData(),
          onPageComplete: (_) {},
        ),
      ),
    );
  }


  Future<void> _performSearch() async {
    final searchText = _searchController.text.trim();

    if (searchText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please enter Pump ID / IMEI / Phone")),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(child: CircularProgressIndicator()),
    );

    try {
      final pumpInfo = await PumpApi.searchPump(searchText);
      Navigator.pop(context); // remove loader

      if (pumpInfo != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PumpStatusPage(pump: pumpInfo),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("No pump found or token invalid")),
        );
      }
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }


  void _viewForm(FormData form) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PumpFormNavigationPage(),
      ),
    );
  }

  void _logout() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Logout'),
        content: Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('accessToken');
              await prefs.remove('username');
              await prefs.remove('password');
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginPage()));
            },
            child: Text('Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Home'),
        backgroundColor: _lightBlue,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          IconButton(icon: Icon(Icons.logout, color: _orange), onPressed: _logout, tooltip: 'Logout'),
        ],
      ),
      backgroundColor: _lightBlue,
      body: Stack(
    children: [
      Column(
        children: [
          SizedBox(height: 40),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: InkWell(
                onTap: _createNewForm,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  height: 120,
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [_lightBlue, Colors.white]),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _orange.withOpacity(0.3), width: 2),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(color: _orange.withOpacity(0.1), borderRadius: BorderRadius.circular(35), border: Border.all(color: _orange, width: 2)),
                        child: Icon(Icons.add, size: 35, color: _orange),
                      ),
                      SizedBox(width: 20),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text('Create New Installation', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
                          SizedBox(height: 6),
                        ]),
                      ),
                      Icon(Icons.arrow_forward_ios, color: _orange, size: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 40),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2))],
                border: Border.all(color: _orange.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Enter Pump ID / IMEI / Phone...',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      ),
                    ),
                  ),

                  // ---------------- QR SCAN BUTTON ----------------
                  IconButton(
                    icon: Icon(Icons.qr_code_scanner, color: Colors.blueGrey),
                    tooltip: "Scan QR",
                    onPressed: () async {
                      final result = await Future.any([
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => IMEIScannerScreen()),
                        ),
                        Future.delayed(Duration(seconds: 5), () => null),
                      ]);

                      if (result != null && result is String && result.isNotEmpty) {
                        setState(() {
                          _searchController.text = result;   // Autofill scanned number
                        });
                        _performSearch();                    // Auto-search after scanning
                      }
                    },
                  ),

                  // ---------------- SEARCH BUTTON ----------------
                  IconButton(
                    icon: Icon(Icons.search, color: _orange),
                    onPressed: _performSearch,
                  ),
                ],
              )


            ),
          ),
          SizedBox(height: 20,),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => PendingPumpsPage()),
                  );
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  height: 60,
                  padding: EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Icon(Icons.pending_actions, size: 30, color: Colors.orange),
                      SizedBox(width: 20),
                      Expanded(
                        child: Text(
                          "Pending Field Testing Pumps",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios),
                    ],
                  ),
                ),
              ),
            ),
          ),

        ],
      ),
      Positioned(
        right: 20,
        bottom: 10,

        child: Text(
          "V 0.1",
          style: TextStyle(
            fontSize: 14,
            color: Colors.black54,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

    ])
    );
  }
}

