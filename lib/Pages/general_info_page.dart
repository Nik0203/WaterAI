// general_info_page.dart
import 'dart:convert';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart';
import 'package:wattr_ai/Pages/pump_status_page.dart';

import 'dart:convert';
import 'package:wattr_ai/models/form_data.dart';

import '../api/fetch_pump_api.dart';
import '../helpers/common_widgets.dart';
import '../services/camera_service.dart';
import '../services/storage_service.dart';
import '../utils/validators.dart';

const String BASE_URL = 'https://phmc.bitbison.in/appadapter_installer.asmx';

class ApiService {
  final String baseUrl;
  ApiService({required this.baseUrl});

  Future<String?> getTokenFromPrefs() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString('accessToken');
  }

  Future<void> saveTokenToPrefs(String token) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString('accessToken', token);
  }

  void printParams(Map<String, String> params) {
     params.forEach((key, value) {
      print("$key : $value");
    });
   }

  Future<String?> login({
    required String username,
    required String password,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/login?UserName=$username&Password=$password&From=Mobile',
    );

    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final body = json.decode(res.body);
      final token = body['Token'];
      if (token != null && token is String && token.isNotEmpty) {
        await saveTokenToPrefs(token);
        return token;
      }
    }
    return null;
  }

  Future<Map<String, String>> _authHeaders() async {
    final token = await getTokenFromPrefs();
    final headers = <String, String>{'Accept': '*/*'};
    if (token != null && token.isNotEmpty) {
      headers['Authentication'] = token;
    }
    return headers;
  }


  Future<List<Map<String, dynamic>>> getServiceEngineers(BuildContext context) async {
    final headers = await _authHeaders();
    final uri = Uri.parse('$baseUrl/GetServiceEngineers');

    final res = await http.get(uri, headers: headers);

    if (res.statusCode == 200) {
      final decoded = json.decode(res.body);

      if (decoded["Status"] == "Success") {
        return List<Map<String, dynamic>>.from(decoded["ServiceEngineers"]);
      }
    }
    return [];
  }


  Future<List<Map<String, dynamic>>> _getList(
      BuildContext context,
      String path, {
        Map<String, String>? params,
      }) async {
    String query = '';
    if (params != null && params.isNotEmpty) {
      query = '?' +
          params.entries
              .map((e) =>
          '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
              .join('&');
    }

    final uri = Uri.parse('$baseUrl/$path$query');
    final headers = await _authHeaders();
    final res = await http.get(uri, headers: headers);



    if (res.statusCode == 200) {
      final decoded = json.decode(res.body);

      // 🔥 CHECK API "Status"
      if (decoded is Map && decoded["Status"] == "Failure") {
        // Throw API message
        throw Exception(decoded["Message"] ?? "Unknown error");
      }

      if (decoded is List) {
        return List<Map<String, dynamic>>.from(decoded);
      }

      if (decoded is Map<String, dynamic>) {
        for (var entry in decoded.entries) {
          if (entry.value is List) {
            return List<Map<String, dynamic>>.from(entry.value);
          }
        }
      }

      return [];
    }

    if (res.statusCode == 401) throw Exception('Unauthorized (401)');
    throw Exception('Failed ${res.statusCode}');
  }



  Future<List<Map<String, dynamic>>> getClientList({
    required BuildContext context,
    String search = '',
  }) async {
    return await _getList(
      context,
      'getClients',
      params: {'SearchText': search},
    );
  }


  Future<List<Map<String, dynamic>>> getStates({
    required BuildContext context,
    String search = '',
  }) async {
    return await _getList(
      context,
      'getStates',
      params: {'SearchText': search},
    );
  }


  Future<List<Map<String, dynamic>>> getDistricts({
    required BuildContext context,
    required int stateId,
    String search = '',
  }) async {
    return await _getList(
      context,
      'getDistricts',
      params: {
        'StateId': stateId.toString(),
        'SearchText': search,
      },
    );
  }


  Future<List<Map<String, dynamic>>> getBlocks({
    required BuildContext context,  // <-- add context here

    required int stateId,
    required int districtId,
    String search = '',
  }) async {
    return await _getList(
      context,
      'getBlocks',
      params: {
        'StateId': stateId.toString(),
        'DistrictId': districtId.toString(),
        'SearchText': search,
      },
    );
  }

  Future<List<Map<String, dynamic>>> getVillages({
    required BuildContext context,
    required int stateId,
    required int districtId,
    required int blockId,
    String search = '',
  }) async {
    return await _getList(
      context,
      'getVillages',
      params: {
        'StateId': stateId.toString(),
        'DistrictId': districtId.toString(),
        'BlockId': blockId.toString(),
        'SearchText': search,
        'PageNumber': '1',
        'PageSize': '200', // 🔥 reduced from 1000
      },
    );
  }

  Future<List<Map<String, dynamic>>> getFeeders({
    required BuildContext context,
    required int stateId,
    required int districtId,
    required int blockId,
    String search = '',
  }) async {
    return await _getList(
      context,
      'getFeeders',
      params: {
        'StateId': stateId.toString(),
        'DistrictId': districtId.toString(),
        'BlockId': blockId.toString(),
        'SearchText': search,
        'PageNumber': '1',
        'PageSize': '300', // 🔥 reduced from 9999
      },
    );
  }


  Future<http.Response> createInstallation(Map<String, String> params) async {
    // Build query string
    final query = params.entries
        .map((e) =>
    '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');

    final uri = Uri.parse('$baseUrl/createInstallation?$query');
    final headers = await _authHeaders();

    params.forEach((key, value) {
      print(" - $key : $value");
    });


    // Call API
    final res = await http.get(uri, headers: headers);



    // Try decode JSON and print clean output
    try {
      final decoded = json.decode(res.body);


      if (decoded is Map && decoded.containsKey("Status")) {

      }
    } catch (e) {
     }


    return res;
  }

}

class GeneralInfoPage extends StatefulWidget {
  final FormData formData;
  final Function(bool) onPageComplete;

  const GeneralInfoPage({
    required this.formData,
    required this.onPageComplete,
    Key? key,
  }) : super(key: key);

  @override
  _GeneralInfoPageState createState() => _GeneralInfoPageState();
}

class _GeneralInfoPageState extends State<GeneralInfoPage> {

  // ---------- LOCATION CACHE (PERFORMANCE FIX) ----------
  final Map<int, List<Map<String, dynamic>>> _districtCache = {};
  final Map<String, List<Map<String, dynamic>>> _blockCache = {};
  final Map<String, List<Map<String, dynamic>>> _villageCache = {};
  final Map<String, List<Map<String, dynamic>>> _feederCache = {};


  bool _loadingDistricts = false;
  bool _loadingBlocks = false;
  bool _loadingVillages = false;
  bool _loadingFeeders = false;


  final _formKey = GlobalKey<FormState>();
  final DateFormat _dateFmt = DateFormat('dd-MM-yyyy');

  // controllers
  final TextEditingController _installDateCtrl = TextEditingController();
  final TextEditingController _stateCtrl = TextEditingController();
  final TextEditingController _districtCtrl = TextEditingController();
  final TextEditingController _blockCtrl = TextEditingController();
  final TextEditingController _villageCtrl = TextEditingController();
  final TextEditingController _farmerNameCtrl = TextEditingController();
  final TextEditingController _fatherNameCtrl = TextEditingController();
  final TextEditingController _mobileCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _addressCtrl = TextEditingController();
  final TextEditingController _gpsCtrl = TextEditingController();
  final TextEditingController _landAreaCtrl = TextEditingController();
  final TextEditingController _totalFarmerPumpsCtrl = TextEditingController();


  // pump + device controllers
  final TextEditingController _pumpHpCtrl = TextEditingController();
  final TextEditingController _yearInstalledPumpCtrl = TextEditingController();
  final TextEditingController _imeiCtrl = TextEditingController();

  final TextEditingController _technicianNameCtrl = TextEditingController();


  // converted value not shown in UI but saved to formData
  String _selectedLandUnit = 'Acres';

  // caste, landWith, feeders
//  String? _selectedCaste;


  String? _selectedLandWith;

  int? _selectedCasteId;

  final List<Map<String, Object>> _casteCategories = [
    {'Id': 1, 'Name': 'General'},
     {'Id': 2, 'Name': 'SC'},

  ];


  List<String> _landUnits = [
    'Acres',
    'Killa',
    'Hectares',
    'Bigha',
    'Guntha',
    'Gaj',
  ];
  List<String> _landWithOptions = ['Owned', 'Rented'];
  List<Map<String, dynamic>> _clients = [];


  // API lists and selected entries (store both id and name)
  List<Map<String, dynamic>> _states = [];
  List<Map<String, dynamic>> _districts = [];
  List<Map<String, dynamic>> _blocks = [];
  List<Map<String, dynamic>> _villages = [];
  List<Map<String, dynamic>> _feeders = [];
  List<Map<String, dynamic>> _clientID = [];

  Map<String, dynamic>? _selectedState;
  Map<String, dynamic>? _selectedDistrict;
  Map<String, dynamic>? _selectedBlock;
  Map<String, dynamic>? _selectedVillage;
  Map<String, dynamic>? _selectedFeeder;
  Map<String, dynamic>? _selectedClientID;

  // pump & device selections
  List<String> _pumpTypes = ['Submersible', 'Monoblock', 'Other'];
  List<String> _starterTypes = ['Star-Delta', 'DOL', 'Oil Emersed'];
  List<String> _simOperators = ['Airtel', 'VI', 'Jio', 'BSNL'];

  bool _hasLocation = false;
  double? _latitude;
  double? _longitude;
  bool _isFetchingLocation = false;

  bool _allowManualIMEI = false;


  late ApiService _api;

  List<Map<String, dynamic>> _technicians = [];

  Map<String, dynamic>? _selectedTech1;
  Map<String, dynamic>? _selectedTech2;


  @override
  void initState() {
    super.initState();
     _api = ApiService(baseUrl: BASE_URL);
    _loadSavedData();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _ensureLoggedInAndLoadStates();
      _fetchClients();
      _fetchTechnicians();   // <-- ADD THIS
      _updatePageCompletion();
    });
  }

  void _loadSavedData() {
    _installDateCtrl.text = widget.formData.installDate;
    _stateCtrl.text = widget.formData.state;
    _districtCtrl.text = widget.formData.district;
    _blockCtrl.text = widget.formData.block;
    _villageCtrl.text = widget.formData.village;
    _farmerNameCtrl.text = widget.formData.farmerName;
    _fatherNameCtrl.text = widget.formData.fatherName;
    _mobileCtrl.text = widget.formData.mobile;
    _passwordCtrl.text = widget.formData.mobile;
    _addressCtrl.text = widget.formData.address;
    if (widget.formData.latitude != 0.0 || widget.formData.longitude != 0.0) {
      _hasLocation = true;
      _latitude = widget.formData.latitude;
      _longitude = widget.formData.longitude;
      _gpsCtrl.text =
          '${_latitude?.toStringAsFixed(6)}, ${_longitude?.toStringAsFixed(6)}';
    }
    _landAreaCtrl.text = widget.formData.landArea;
    _selectedLandUnit = ((widget.formData.landUnit ?? '').isNotEmpty
        ? widget.formData.landUnit
        : _selectedLandUnit)!;
    if ((widget.formData.caste ?? '').isNotEmpty) {
      _selectedCasteId = int.tryParse(widget.formData.caste!);
    }
     _selectedLandWith = (widget.formData.landWith ?? '').isNotEmpty ? widget.formData.landWith : null;
    //
    _pumpHpCtrl.text = widget.formData.pumpHp;
    _yearInstalledPumpCtrl.text = widget.formData.yearInstalled;
    _imeiCtrl.text = widget.formData.imei;



  }


  Future<void> _fetchClients() async {
    try {
      final list = await _api.getClientList(context: context);

      final prefs = await SharedPreferences.getInstance();
      final savedClientId = prefs.getString("clientId") ?? "";

      Map<String, dynamic>? selected;

      if (savedClientId.isNotEmpty) {
        selected = list.firstWhere(
              (item) => item["Id"].toString() == savedClientId,
          orElse: () => {},
        );
        if (selected.isEmpty) selected = null;
      }

      setState(() {
        _clients = list;
        _selectedClientID = selected;
      });


    } catch (e) {
     }
  }



  Future<void> _fetchTechnicians() async {
    try {
      final list = await _api.getServiceEngineers(context);

      setState(() {
        _technicians = list;
      });
    } catch (e) {
     }
  }


  Future<void> _ensureLoggedInAndLoadStates() async {

    try {
      String? token = await _api.getTokenFromPrefs();

      if (token == null || token.isEmpty) {

        final prefs = await SharedPreferences.getInstance();
        final username = prefs.getString('username');
        final password = prefs.getString('password');


        if (username != null && username.isNotEmpty &&
            password != null && password.isNotEmpty) {

           final t = await _api.login(username: username, password: password);

          if (t == null) {
             ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text('Login failed (auto)')));
            return;
          }

        } else {
         }
      }

       await _fetchStates(); // ADD AWAIT


    } catch (e) {
     }
  }

  Future<void> _fetchStates() async {
    try {
      final list = await _api.getStates(context: context);
      setState(() {
        _states = list;
      });
    } catch (e) {

      AppPopup.showMessage(
        context,
        status: "Failure",
        message: e.toString().replaceAll("Exception:", "").trim(),
      );
    }
  }


  Future<void> _fetchDistricts(int stateId) async {
    if (_districtCache.containsKey(stateId)) {
      setState(() => _districts = _districtCache[stateId]!);
      return;
    }

    setState(() => _loadingDistricts = true);

    try {
      final list = await _api.getDistricts(
        stateId: stateId,
        context: context,
      );

      _districtCache[stateId] = list;

      setState(() {
        _districts = list;
      });
    } finally {
      setState(() => _loadingDistricts = false);
    }
  }


  Future<void> _fetchBlocks(int stateId, int districtId) async {
    final key = "$stateId-$districtId";

    if (_blockCache.containsKey(key)) {
      setState(() => _blocks = _blockCache[key]!);
      return;
    }

    setState(() => _loadingBlocks = true);

    try {
      final list = await _api.getBlocks(
        context: context,
        stateId: stateId,
        districtId: districtId,
      );

      _blockCache[key] = list;

      setState(() => _blocks = list);
    } finally {
      setState(() => _loadingBlocks = false);
    }
  }

  Future<void> _fetchVillages(int stateId, int districtId, int blockId) async {
    final key = "$stateId-$districtId-$blockId";

    if (_villageCache.containsKey(key)) {
      setState(() => _villages = _villageCache[key]!);
      return;
    }

    setState(() => _loadingVillages = true);

    try {
      final list = await _api.getVillages(
        context: context,
        stateId: stateId,
        districtId: districtId,
        blockId: blockId,
      );

      _villageCache[key] = list;

      setState(() => _villages = list);
    } finally {
      setState(() => _loadingVillages = false);
    }
  }

  Future<void> _fetchFeeders(int stateId, int districtId, int blockId) async {
    final key = "$stateId-$districtId-$blockId";

    if (_feederCache.containsKey(key)) {
      setState(() => _feeders = _feederCache[key]!);
      return;
    }

    setState(() => _loadingFeeders = true);

    try {
      final list = await _api.getFeeders(
        context: context,
        stateId: stateId,
        districtId: districtId,
        blockId: blockId,
      );

      _feederCache[key] = list;

      setState(() => _feeders = list);
    } finally {
      setState(() => _loadingFeeders = false);
    }
  }


  Future<void> submitInstallation(FormData data) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken') ?? '';

    //    final prefs = await SharedPreferences.getInstance();
    final clientId = prefs.getString('clientId') ?? '';

    final params = <String, String>{
      'VillageId': data.village?.toString() ?? '0',
      'FarmerName': data.farmerName ?? '',
      'FatherName': data.fatherName ?? '',
      'FarmerContactNumber': data.mobile ?? '',
      'Latitude': data.latitude?.toString() ?? '0',
      'Longitude': data.longitude?.toString() ?? '0',
      'FarmerCasteCategory': data.caste ?? '',
      'LandArea': data.landArea?.toString() ?? '0',
      'LandType': data.landWith ?? '',
      'FeederId': data.feederId?.toString() ?? '0',
      'ImeiNumber': data.imei ?? '',
      'SimOperator': data.simOperator ?? '',
      'PumpType': data.pumpType ?? '',
      'PumpHP': data.pumpHp?.toString() ?? '0',
      'YearOfPumpInstallation': data.year?.toString() ?? '0',
       'ExistingAutomationPanel': data.existingAutomationPanel == true ? '1' : '0',
       'ExistingCapacitorAvailable': data.existingCapacitorAvailable == true ? '1' : '0',

      //   'CapacitorSize': '0',//data.capacitorSize?.toString() ?? '0',
      'ClientId': clientId, // must be number in SharedPrefs
      'Password': data.mobile ?? '',
      // 'CoTechnician1': _selectedTech1?["Id"]?.toString() ?? "",
      // 'CoTechnician2': _selectedTech2?["Id"]?.toString() ?? "",

      'CoTechnician1': _selectedTech1?["Id"]?.toString() ?? "0",
      'CoTechnician2': _selectedTech2?["Id"]?.toString() ?? "0",






    };

    final uri = Uri.parse(
      'https://phmc.bitbison.in/appadapter_installer.asmx/createInstallation',
    ).replace(queryParameters: params);

    final res = await http.get(
      uri,
      headers: {'Authentication': token, 'Accept': '*/*'},
    );



    if (res.statusCode != 200) {
      throw Exception('Server error ${res.statusCode}');
    }

    final body = json.decode(res.body);
    // handle server-specific response shape if needed
    if (body['Status'] == 'Failure') {
      throw Exception(
        body['Message'] ?? 'Create failed: ${body['Reason'] ?? 'unknown'}',
      );
    }
  }

  Future<void> debugCreateInstallation(Map<String, String> params) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken') ?? '';

    final query = params.entries
        .map((e) =>
    '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');

    final url =
        'https://phmc.bitbison.in/appadapter_installer.asmx/createInstallation?$query';

    params.forEach((key, value) => print(" - $key : $value"));

    final res = await http.get(
      Uri.parse(url),
      headers: {'Authentication': token, 'Accept': '*/*'},
    );



    final body = res.body.trim();

    // =============== CASE 1: JSON RESPONSE ===============
    if (body.startsWith("{") || body.startsWith("[")) {
      try {
        final decoded = json.decode(body);



        await AppPopup.showMessage(
          context,
          status: decoded["Status"] ?? "Unknown",
          message: decoded["Message"] ?? "No message",
        );

        return;

      } catch (jsonErr) {
         // Fall through to NON-JSON handler
      }
    }

    // =============== CASE 2: NON-JSON RESPONSE (Error from server) ===============


    await AppPopup.showMessage(
      context,
      status: "Failure",
      message: body, // show raw server error
    );

    throw Exception(body);
  }

  void _saveDataToForm() {
    widget.formData.installDate = _installDateCtrl.text;
    widget.formData.state = _stateCtrl.text;
    widget.formData.district = _districtCtrl.text;
    widget.formData.block = _blockCtrl.text;
    widget.formData.village = _villageCtrl.text;
    widget.formData.farmerName = _farmerNameCtrl.text;
    widget.formData.fatherName = _fatherNameCtrl.text;
    widget.formData.mobile = _mobileCtrl.text;
    widget.formData.password = _mobileCtrl.text;
    widget.formData.address = _addressCtrl.text;
    widget.formData.gps = _gpsCtrl.text;
    widget.formData.latitude = _latitude ?? 0.0;
    widget.formData.longitude = _longitude ?? 0.0;
   //  widget.formData.caste = _selectedCaste ?? '';
    widget.formData.caste = _selectedCasteId?.toString() ?? '0';

    widget.formData.landArea = _landAreaCtrl.text;
    widget.formData.landUnit = _selectedLandUnit;
     widget.formData.landWith = _selectedLandWith ?? '';
     widget.formData.feederId = _selectedFeeder != null ? _selectedFeeder!['Id'].toString() : '';
     widget.formData.feederName = _selectedFeeder != null ? _selectedFeeder!['Name']?.toString() ?? '' : '';

    // pump & device
    widget.formData.pumpType = widget.formData.pumpType; // already bound via dropdown
    widget.formData.pumpHp = _pumpHpCtrl.text;
    widget.formData.yearInstalled = _yearInstalledPumpCtrl.text;
    widget.formData.starterType = widget.formData.starterType;
    widget.formData.existingAutomation = widget.formData.existingAutomation ?? 'No';
    widget.formData.imei = _imeiCtrl.text;


    // store converted land area into FormData.landAreaSqGaj
    final parsed = double.tryParse(_landAreaCtrl.text) ?? 0.0;
    widget.formData.landAreaSqGaj = convertToSquareGaj(
      parsed,
      _selectedLandUnit,
    );

    widget.formData.coTechnician1 = _selectedTech1?["Id"]?.toString() ?? "";
    widget.formData.coTechnician2 = _selectedTech2?["Id"]?.toString() ?? "";

    widget.formData.totalFarmerPumps = _totalFarmerPumpsCtrl.text;



  }

  void _updatePageCompletion() {
    bool isComplete =
        _farmerNameCtrl.text.isNotEmpty &&
        _mobileCtrl.text.length == 10 &&
        _districtCtrl.text.isNotEmpty &&
        _hasLocation;
    widget.onPageComplete(isComplete);
  }

  double convertToSquareGaj(double value, String unit) {
    if (value <= 0) return 0.0;
    const double sqGajPerAcre = 4840.04;
    switch (unit.toLowerCase()) {
      case 'acres':
      case 'acre':
        return value * sqGajPerAcre;
      case 'killa':
        return value * sqGajPerAcre;
      case 'hectares':
      case 'hectare':
        final perHectare = sqGajPerAcre / 0.404686;
        return value * perHectare;
      case 'bigha':
        final perBigha = sqGajPerAcre / 1.613;
        return value * perBigha;
      case 'guntha':
      case 'gunthas':
        final perGuntha = sqGajPerAcre / 40;
        return value * perGuntha;
      case 'gaj':
      case 'sq gaj':
      case 'square gaj':
        return value;
      default:
        return value * sqGajPerAcre;
    }
  }

  Future<void> _scanWithCamera() async {
    setState(() {
      _allowManualIMEI = false;
    });

    try {
      final result = await Future.any([
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => IMEIScannerScreen()),
        ),
        Future.delayed(Duration(seconds: 5), () => "SCAN_TIMEOUT"),
      ]);

      // ---- Handle timeout ----
      if (result == "SCAN_TIMEOUT") {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Scan timed out. Please try again."),
            backgroundColor: Colors.orange,
          ),
        );
        return; // STOP HERE
      }

      // ---- User cancelled scanner ----
      if (result == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Scan cancelled."),
            backgroundColor: Colors.red,
          ),
        );
        return; // STOP HERE
      }

      // ---- Valid result ----
      String scanned = result.toString().trim();

      if (RegExp(r'^[0-9]{15}$').hasMatch(scanned)) {
        setState(() {
          _imeiCtrl.text = scanned;
        });

        _saveDataAndUpdate();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Scanned IMEI: $scanned"),
            backgroundColor: Colors.green,
          ),
        );

        return;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Invalid IMEI format in QR"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      // ---- Any unexpected error ----
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error while scanning: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      // Always allow manual IMEI entry again
      setState(() {
        _allowManualIMEI = true;
      });
    }
  }


  void _saveDataAndUpdate() {
    _saveDataToForm();
    _updatePageCompletion();
  }

  void _setLocation(Position position) {
    setState(() {
      _latitude = position.latitude;
      _longitude = position.longitude;
      _gpsCtrl.text =
      '${_latitude!.toStringAsFixed(6)}, ${_longitude!.toStringAsFixed(6)}';
      _hasLocation = true;
    });

    _saveDataAndUpdate();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Location fetched successfully')),
    );
  }


  Future<void> _ensureLocation() async {
    if (_isFetchingLocation) return;

    setState(() => _isFetchingLocation = true);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        await _showLocationRequiredDialog(
          'Please enable location services on your device.',
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          await _showLocationRequiredDialog('Location permission required.');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        await _showLocationRequiredDialog(
          'Location permissions are permanently denied. Enable from app settings.',
        );
        return;
      }

      //  STEP 1: TRY LAST KNOWN LOCATION (FAST)
      Position? lastPos = await Geolocator.getLastKnownPosition();

      if (lastPos != null) {
        _setLocation(lastPos);
        return;
      }

      //  STEP 2: FALLBACK TO LIVE GPS
      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
        timeLimit: Duration(seconds: 15),
      );

      _setLocation(position);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to get location')),
      );
    } finally {
      setState(() => _isFetchingLocation = false);
    }
  }

  Future<void> _showLocationRequiredDialog(String message) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        title: Text('Location Required'),
        content: Text(message),
        actions: [
          TextButton(
            child: Text('OK'),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Colors.teal[800],
        ),
      ),
    );
  }

  Widget _buildFieldTitleText(String title, {bool required = false}) {
    return RichText(
      text: TextSpan(
        text: title.replaceAll('*', ''), // remove '*' from main text
        style: TextStyle(
          fontSize: 16,
          color: Colors.black,
          fontWeight: FontWeight.w500,
        ),
        children: required
            ? [
          TextSpan(
            text: ' *',
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
        ]
            : [],
      ),
    );
  }


  Widget _buildChecklistTile(String title, Function(bool) onChanged, bool value) {
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      value: value,
      onChanged: (v) {
        if (v == null) return;
        onChanged(v);
        _saveDataAndUpdate();
      },
    );
  }



  Widget _buildTextField(
    String title,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    VoidCallback? onTap,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldTitleText(title, required: validator != null),
        SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          readOnly: readOnly,
          onTap: onTap,
          decoration: InputDecoration(
            border: OutlineInputBorder(),
            hintText: title,
          ),
          validator: validator,
          onChanged: (_) => _saveDataAndUpdate(),
        ),
        SizedBox(height: 14),
      ],
    );
  }

  Widget _buildFeederDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldTitleText('Feeder *'),
        SizedBox(height: 8),
        DropdownButtonFormField<Map<String, dynamic>>(

          decoration: InputDecoration(
            hintText: _feeders.isEmpty ? 'Loading feeders...' : 'Select Feeder',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),

          isExpanded: true, // <-- important: makes dropdown take full width
          items: _feeders.map((feeder) {
            return DropdownMenuItem<Map<String, dynamic>>(
              value: feeder,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 300), // adjust as needed
                child: Text(
                  feeder['Name']?.toString() ?? 'Unknown Feeder',
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            );
          }).toList(),
          value: _selectedFeeder,
          onChanged: (val) {
            setState(() => _selectedFeeder = val);
            _saveDataAndUpdate();
          },
        ),

        SizedBox(height: 16),
        if (_selectedFeeder != null)
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selected Feeder Details:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.teal[700],
                  ),
                ),
                SizedBox(height: 8),
                Text('Name: ${_selectedFeeder!['Name'] ?? 'N/A'}'),
                if (_selectedFeeder!['Division'] != null)
                  Text('Division: ${_selectedFeeder!['Division']}'),
                if (_selectedFeeder!['SubDivision'] != null)
                  Text('Sub-Division: ${_selectedFeeder!['SubDivision']}'),
                if (_selectedFeeder!['State'] != null)
                  Text('State: ${_selectedFeeder!['State']}'),
                if (_selectedFeeder!['District'] != null)
                  Text('District: ${_selectedFeeder!['District']}'),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildDropdown<T>({
    required String title,
    required List<T> items,
    required T? value,
    required void Function(T?) onChanged,
    bool requiredField = true,
    String? Function(T?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldTitleText(title, required: requiredField),
        SizedBox(height: 8),

        DropdownButtonFormField2<T>(

          decoration: InputDecoration(
            hintText: 'Select $title',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),


           buttonStyleData: const ButtonStyleData(
            width: double.infinity,
          ),

           dropdownStyleData: DropdownStyleData(
            width: 220,
            maxHeight: 300,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
            ),
          ),

          items: items.map((T item) {
            return DropdownMenuItem<T>(
              value: item,
              child: Text(item.toString()),
            );
          }).toList(),

           value: items.contains(value) ? value : null,

          onChanged: onChanged,

          validator: validator ??
                  (v) {
                if (requiredField && v == null) return 'Required';
                return null;
              },
        ),

        SizedBox(height: 16),
      ],
    );
  }

  Widget _buildBlockTypeAhead() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldTitleText('Block *'),
        SizedBox(height: 8),
        DropdownButtonFormField2<Map<String, dynamic>>(
          value: _selectedBlock,
          decoration: InputDecoration(
            hintText: _loadingBlocks ? 'Loading blocks...' : 'Select Block',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            suffixIcon: _loadingBlocks
                ? Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
                : null,
          ),
          isExpanded: true,
          buttonStyleData: const ButtonStyleData(
            width: double.infinity,
          ),
          dropdownStyleData: DropdownStyleData(
            maxHeight: 300,
            width: 220,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          items: _blocks
              .map(
                (item) => DropdownMenuItem(
              value: item,
              child: Text(item['Name'] ?? ''),
            ),
          )
              .toList(),
          onChanged: _loadingBlocks
              ? null
              : (value) {
            setState(() {
              _selectedBlock = value;

              _villages = [];
              _feeders = [];
              _selectedVillage = null;
              _selectedFeeder = null;
              _villageCtrl.clear();
            });

            final stateId =
            int.parse(_selectedState!['Id'].toString());
            final districtId =
            int.parse(_selectedDistrict!['Id'].toString());
            final blockId =
            int.parse(value!['Id'].toString());

            _fetchVillages(stateId, districtId, blockId);
            _fetchFeeders(stateId, districtId, blockId);

            _saveDataAndUpdate();
          },
          validator: (v) => v == null ? 'Required' : null,
        ),
        SizedBox(height: 16),
      ],
    );
  }






  @override
  Widget build(BuildContext context) {
    // If not yet fetched location -> present dimmed UI + blocking prompt on top
    Widget form = SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('General Information'),

            _buildFieldTitleText('Client ID *'),
            SizedBox(height: 8),

          DropdownButtonFormField2<Map<String, dynamic>>(
            value: _selectedClientID,

            decoration: InputDecoration(
              hintText: 'Select Client ID',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),

            buttonStyleData: ButtonStyleData(
              width: double.infinity,  // SAME width as your field
            ),

            dropdownStyleData: DropdownStyleData(
              maxHeight: 300,
              width: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
              ),
              offset: const Offset(0, -5), // optional small upward shift
            ),

            items: _clients.map((item) {
              return DropdownMenuItem(
                value: item,
                child: Text(item['Name']),
              );
            }).toList(),

            onChanged: (value) async {
              setState(() {
                _selectedClientID = value;
              });

              final prefs = await SharedPreferences.getInstance();
              await prefs.setString("clientId", value!["Id"].toString());
            },

            validator: (v) => v == null ? 'Required' : null,
          ),


          SizedBox(height: 16),

            // State
            _buildFieldTitleText('State *'),
            SizedBox(height: 8),

          DropdownButtonFormField2<Map<String, dynamic>>(
            value: _selectedState,

            decoration: InputDecoration(
              hintText: 'Select State',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),

             buttonStyleData: const ButtonStyleData(
              width: double.infinity,
            ),

             dropdownStyleData: DropdownStyleData(
              maxHeight: 300,
              width: 220,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
              ),
            ),

            items: _states.map((item) {

              return DropdownMenuItem(
                value: item,
                child: Text(item['Name']),
              );
            }).toList(),

            onChanged: (value) {
              setState(() {
                _selectedState = value;
                _selectedDistrict = null;
                _selectedBlock = null;
                _selectedVillage = null;

                _districts = [];
                _blocks = [];
                _villages = [];

                _fetchDistricts(int.parse(value!['Id'].toString()));
              });
            },

            validator: (v) => v == null ? 'Required' : null,
          ),

          SizedBox(height: 16),

            // District
            _buildFieldTitleText('District *'),
            SizedBox(height: 8),
            DropdownButtonFormField2<Map<String, dynamic>>(
              value: _selectedDistrict,
              decoration: InputDecoration(
                hintText: _loadingDistricts ? 'Loading districts...' : 'Select District',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: _loadingDistricts
                    ? Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
                    : null,
              ),


               buttonStyleData: const ButtonStyleData(
                width: double.infinity,
              ),
               dropdownStyleData: DropdownStyleData(
                maxHeight: 300,
                width: 220,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),

              items: _districts.map((item) {
                return DropdownMenuItem(value: item, child: Text(item['Name']));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedDistrict = value;
                  _selectedBlock = null;
                  _selectedVillage = null;

                  _blocks = [];
                  _villages = [];

                  _fetchBlocks(
                    int.parse(_selectedState!['Id'].toString()),
                    int.parse(value!['Id'].toString()),
                  );
                });
              },
              validator: (v) => v == null ? 'Required' : null,
            ),

            SizedBox(height: 16),

            // Block
            _buildBlockTypeAhead(),

            // Village
            _buildFieldTitleText('Village *'),
            SizedBox(height: 8),
            DropdownButtonFormField2<Map<String, dynamic>>(
              value: _selectedVillage,
              decoration: InputDecoration(
                hintText: _loadingVillages ? 'Loading villages...' : 'Select Village',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: _loadingVillages
                    ? Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
                    : null,
              ),
              buttonStyleData: const ButtonStyleData(
                width: double.infinity,
              ),
              dropdownStyleData: DropdownStyleData(
                maxHeight: 300,
                width: 220,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: _villages.map((item) {
                return DropdownMenuItem(value: item, child: Text(item['Name']));
              }).toList(),
              onChanged: _loadingVillages
                  ? null
                  : (value) {
                setState(() => _selectedVillage = value);
                _saveDataAndUpdate();
              },
              validator: (v) => v == null ? 'Required' : null,
            ),


            SizedBox(height: 16),

            // Farmer Name
            _buildTextField(
              'Farmer Name *',
              _farmerNameCtrl,
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            ),

            // Father Name (optional)
            _buildTextField(
              'Father Name',
              _fatherNameCtrl,
              validator: (v) => null,
            ),

            // Contact Number (validated to start with 6-9 and 10 digits)
            _buildTextField(
              'Farmer Contact Number *',
              _mobileCtrl,
              keyboardType: TextInputType.phone,
              validator: FieldValidators.validateMobile,

            ),
            RichText(
              text: TextSpan(
                text: "Farmer Caste", // normal text
                style: TextStyle(
                   fontSize: 16,
                  color: Colors.black,
                  fontWeight: FontWeight.bold// text color
                ),
                children: [
                  TextSpan(
                    text: " *", // red asterisk
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8),


            DropdownButtonFormField2<int>(
              decoration: InputDecoration(
                //labelText: 'Farmer Caste Category *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              value: _selectedCasteId,
               buttonStyleData: const ButtonStyleData(
                width: double.infinity,
              ),

               dropdownStyleData: DropdownStyleData(
                maxHeight: 300,
                width: 220,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),

              items: _casteCategories.map((c) {
                return DropdownMenuItem<int>(
                  value: c['Id'] as int, // cast dynamic → int
                  child: Text(c['Name'] as String),
                );
              }).toList(),
              onChanged: (val) {
                setState(() => _selectedCasteId = val);
                _saveDataAndUpdate();
              },
              validator: (val) {
                if (val == null) return 'Please select caste';
                return null;
              },
            ),

            SizedBox(height: 10,),

            Row(
              children: [
                // Left: Area TextField (70%)
                Expanded(
                  flex: 7,
                  child: _buildTextField(
                    'Pump Coverage(Area)*',
                    _landAreaCtrl,
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Required';
                      if (double.tryParse(v) == null) return 'Enter valid number';
                      return null;
                    },
                  ),
                ),

                SizedBox(width: 10),

                // Right: Unit Dropdown (30%)
                Expanded(
                  flex: 4,
                  child: _buildDropdown<String>(
                    title: 'Unit *',
                    items: _landUnits,
                    value: _selectedLandUnit,
                    requiredField: true,
                    onChanged: (val) {
                      setState(() => _selectedLandUnit = val.toString());
                      _saveDataAndUpdate();
                    },
                  ),
                ),
              ],
            ),

            // Land With
            _buildDropdown<String>(
              title: 'Agricultural Land*',
              items: _landWithOptions,
              value: _selectedLandWith,
              onChanged: (val) {
                setState(() => _selectedLandWith = val);
                _saveDataAndUpdate();
              },
              requiredField: true,
            ),

            // Feeder
            _buildFeederDropdown(),

            Divider(height: 32, thickness: 1),

            // ----- DEVICE DETAILS (merged) -----
            _buildSectionTitle('Device Details'),
            SizedBox(height: 8),

            // IMEI number + scan button
            RichText(
              text: TextSpan(
                text: "IMEI Number", // normal text
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.black, // text color
                ),
                children: [
                  TextSpan(
                    text: " *", // red asterisk
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  flex: 6,
                  child: TextFormField(
                    controller: _imeiCtrl,
                    enabled: _allowManualIMEI, // only allow typing if scan fails
                    decoration: InputDecoration(
                      hintText: 'Enter 15-digit Serial number',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: FieldValidators.validateIMEI,

                    onChanged: (_) => _saveDataAndUpdate(),
                  ),
                ),


                SizedBox(width: 12),

                Expanded(
                  flex: 4,
                  child: ElevatedButton.icon(
                    onPressed:
                        _scanWithCamera, // <--- NOW CONNECTED TO REAL SCANNER
                    icon: Icon(Icons.qr_code_scanner),
                    label: Text('Scan'),
                  ),
                ),
              ],
            ),


            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(12),
              margin: EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[100]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info, color: Colors.blue, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Use the scanner button to capture IMEI from camera. Manual entry will be prompted if scanning fails.',
                      style: TextStyle(fontSize: 12, color: Colors.blue[800]),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 16),

            // SIM Operator
            _buildDropdown<String>(
              title: 'SIM Operator *',
              items: _simOperators,
              value: widget.formData.simOperator,
              onChanged: (v) {
                setState(() => widget.formData.simOperator = v);
                _saveDataAndUpdate();
              },
              requiredField: true,
              validator: (v) => v == null ? 'SIM operator is required' : null,
            ),


            Divider(height: 32, thickness: 1),

            // ----- PUMP DETAILS (merged) -----
            _buildSectionTitle('Pump Details'),
            SizedBox(height: 8),
            // Pump Type
            _buildDropdown<String>(
              title: 'Pump Type *',
              items: _pumpTypes,
              value: widget.formData.pumpType,
              onChanged: (v) {
                setState(() {
                  widget.formData.pumpType = v;
                });
                _saveDataAndUpdate();
              },
              requiredField: true,
              validator: (v) => v == null ? 'Required' : null,
            ),

            // Pump HP
            _buildTextField(
              'Pump HP *',
              _pumpHpCtrl,
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || v.isEmpty) return 'Required';
                if (!RegExp(r'^[0-9]+\.?[0-9]*$').hasMatch(v))
                  return 'Enter valid number only';
                return null;
              },
            ),



            // Year of Pump Installation
            _buildTextField(
              'Year of Pump Installation *',
              _yearInstalledPumpCtrl,
              readOnly: true,
              onTap: () async {
                final DateTime? picked = await showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return Dialog(
                      child: Container(
                        height: 300,
                        child: YearPicker(
                          firstDate: DateTime(1960),
                          lastDate: DateTime.now(),
                          initialDate: DateTime.now(),
                          selectedDate: _yearInstalledPumpCtrl.text.isNotEmpty
                              ? DateTime(int.parse(_yearInstalledPumpCtrl.text))
                              : DateTime.now(),
                          onChanged: (DateTime dateTime) {
                            Navigator.pop(context);
                            setState(() {
                              _yearInstalledPumpCtrl.text = dateTime.year
                                  .toString();
                              _saveDataAndUpdate();
                            });
                          },
                        ),
                      ),
                    );
                  },
                );
              },
              validator: (v) {
                if (v == null || v.isEmpty) return 'Required';
                return null;
              },
            ),

            SizedBox(height: 8,),
            // Total Farmer Pumps
            _buildTextField(
              'Total Farmer Pumps *',
              _totalFarmerPumpsCtrl,
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || v.isEmpty) return 'Required';
                if (!RegExp(r'^[0-9]+$').hasMatch(v)) return 'Enter numbers only';
                return null;
              },
            ),


            // Any existing automation (Yes/No)
            SizedBox(height: 8),
            RichText(
              text: TextSpan(
                text: "Any Existing Capacitor *", // normal text
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.black, // text color
                ),
                children: [
                  TextSpan(
                    text: " *", // red asterisk
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 8),
            Container(
              height: 60,
              padding: EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.formData.existingAutomation == null ||
                            widget.formData.existingAutomation!.isEmpty
                        ? 'Select a button'
                        : widget.formData.existingAutomation!,
                  ),
                  Switch.adaptive(
                    value: widget.formData.existingAutomation == 'Yes',
                    onChanged: (bool value) {
                      setState(() {
                        widget.formData.existingAutomation = value
                            ? 'Yes'
                            : 'No';
                        _saveDataAndUpdate();
                      });
                    },
                    activeColor: Colors.blue,
                  ),
                ],
              ),
            ),

            SizedBox(height: 8,),


            // ---------------- CHECKLIST SECTION ----------------

            _buildSectionTitle("Supportive Technicians"),

            Text("Technician 1 *", style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            DropdownButtonFormField2<Map<String, dynamic>>(
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Select Technician 1",
              ),
              value: _selectedTech1,
              items: _technicians.map((t) {
                return DropdownMenuItem(
                  value: t,
                  child: Text(t["Name"]),
                );
              }).toList(),
              onChanged: (v) {


                setState(() => _selectedTech1 = v);
              },

              // onChanged: (v) {
              //   setState(() => _selectedTech1 = v);
              // },
              validator: (v) => v == null ? "Required" : null,
            ),

            SizedBox(height: 16),

            Text("Technician 2 *", style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            DropdownButtonFormField2<Map<String, dynamic>>(
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Select Technician 2",
              ),
              value: _selectedTech2,
              items: _technicians.map((t) {
                return DropdownMenuItem(
                  value: t,
                  child: Text(t["Name"]),
                );
              }).toList(),
              onChanged: (v) {


                setState(() => _selectedTech2 = v);
              },

              // onChanged: (v) {
              //   setState(() => _selectedTech2 = v);
              // },
              validator: (v) => v == null ? "Required" : null,
            ),

            Divider(),


            SizedBox(height: 16),

            // Submit
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber, // Orange background
                foregroundColor: Colors.black,   // Black text
                elevation: 4,
                padding: EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {

                if (!_formKey.currentState!.validate()) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Please fix required fields'))
                  );
                  return;
                }

                if (!_hasLocation) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Location is required'))
                  );
                  return;
                }

                _saveDataToForm();

                 final prefs = await SharedPreferences.getInstance();
                final clientId = prefs.getString("clientId") ?? "";


                final params = <String, String>{
                  'VillageId': _selectedVillage?['Id']?.toString() ?? '',
                  'FarmerName': widget.formData.farmerName ?? '',
                  'FatherName': widget.formData.fatherName ?? '',
                  'FarmerContactNumber': widget.formData.mobile ?? '',
                  'Latitude': widget.formData.latitude?.toString() ?? '',
                  'Longitude': widget.formData.longitude?.toString() ?? '',
                  'FarmerCasteCategory': widget.formData.caste ?? '',
                  'LandArea': widget.formData.landArea ?? '',
                  'LandType': widget.formData.landWith ?? '',
                  'FeederId': widget.formData.feederId ?? '',
                  'ImeiNumber': widget.formData.imei ?? '',
                  'SimOperator': widget.formData.simOperator ?? '',
                  'PumpType': widget.formData.pumpType ?? '',
                  'PumpHP': widget.formData.pumpHp ?? '',
                  'YearOfPumpInstallation': widget.formData.yearInstalled ?? '',
                  'ExistingAutomationPanel':
                  (widget.formData.existingAutomation?.toLowerCase() == 'yes')
                      ? 'true'
                      : 'false',
                  'ExistingCapacitorAvailable':
                  (widget.formData.existingCapacitor?.toLowerCase() == 'yes')
                      ? 'true'
                      : 'false',
                  'CapacitorSize': widget.formData.newCapSize ?? '0',
                  'ClientId': clientId,
                  'Password': widget.formData.mobile ?? '',

                  // 'CoTechnician1': _selectedTech1?["Id"]?.toString() ?? "0",
                  // 'CoTechnician2': _selectedTech2?["Id"]?.toString() ?? "0",

                  'CoTechnician1': _selectedTech1?["Id"]?.toString() ?? "0",
                  'CoTechnician2': _selectedTech2?["Id"]?.toString() ?? "0",

                  'TotalFarmerPumps': _totalFarmerPumpsCtrl.text,




                };

                try {
                   await debugCreateInstallation(params);

                   final imei = widget.formData.imei ?? '';

                  if (imei.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("IMEI not available")),
                    );
                    return;
                  }

                  // show loading
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) => Center(child: CircularProgressIndicator()),
                  );

                   final pumpInfo = await PumpApi.searchPump(imei);

                  Navigator.pop(context); // remove loader

                  if (pumpInfo != null) {
                     Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PumpStatusPage(pump: pumpInfo),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Pump not found for IMEI: $imei")),
                    );
                  }
                } catch (e, stack) {
                  Navigator.pop(context); // close loader



                  final errStr = e.toString().trim();

                  // ---------- CASE 1: Error looks like JSON ----------
                  if (errStr.startsWith("{") || errStr.startsWith("[")) {
                    try {
                      final decoded = json.decode(errStr);


                      final msg = decoded["Message"] ??
                          decoded["Reason"] ??
                          decoded["Status"] ??
                          "Unknown error";

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: Colors.red,
                          content: Text("Error: $msg"),
                        ),
                      );

                    } catch (jsonError) {


                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: Colors.red,
                          content: Text(errStr),
                        ),
                      );
                    }
                  }

                  // ---------- CASE 2: Error is NOT JSON (System.Exception, HTML, Text) ----------
                  else {


                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: Colors.red,
                        content: Text(errStr),
                      ),
                    );
                  }

                 }

              },


              child: Text('Submit / Create Installation'),
            ),
            SizedBox(height: 24),
          ],
        ),
      ),
    );

    // RETURN FULL PAGE WITH APPBAR + GPS OVERLAY
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Pump Installation Form',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      // If location not present -> dim background and show blocking dialog in center
      body: !_hasLocation
          ? Stack(
              children: [
                Opacity(opacity: 0.3, child: AbsorbPointer(child: form)),
                // keep visible but non-interactive
                Center(
                  child: Card(
                    elevation: 12,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.9,
                      padding: EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Location Required',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Please allow location (turn on GPS) and fetch current location to continue.',
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _isFetchingLocation
                                ? null
                                : _ensureLocation,
                            icon: _isFetchingLocation
                                ? SizedBox(
                                    height: 16,
                                    width: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Icon(Icons.my_location),
                            label: Text(
                              _isFetchingLocation
                                  ? 'Fetching...'
                                  : 'Fetch Location',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            )
          : form,
    );
  }

}
