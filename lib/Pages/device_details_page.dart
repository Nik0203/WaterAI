import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/form_data.dart';

class DeviceDetailsPage extends StatefulWidget {
  final FormData formData;
  final Function(bool) onPageComplete;

  const DeviceDetailsPage({required this.formData, required this.onPageComplete});

  @override
  _DeviceDetailsPageState createState() => _DeviceDetailsPageState();
}

class _DeviceDetailsPageState extends State<DeviceDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  final TextEditingController _imeiCtrl = TextEditingController();
  final List<String> _simOperators = ['Airtel M2M', 'Vi M2M', 'Jio', 'BSNL'];

  @override
  void initState() {
    super.initState();
    _loadSavedData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updatePageCompletion();
    });
  }

  void _loadSavedData() {
    _imeiCtrl.text = widget.formData.imei;
  }

  void _saveData() {
    widget.formData.imei = _imeiCtrl.text;
    _updatePageCompletion();
  }

  void _updatePageCompletion() {
    bool isComplete = _imeiCtrl.text.isNotEmpty &&
        widget.formData.simOperator != null;
    widget.onPageComplete(isComplete);
  }


  // Scan with camera
  Future<void> _scanWithCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 90,
      );

      if (image != null) {
        await _processImage(File(image.path), 'camera');
      }
    } catch (e) {
      print('Camera error: $e');
      _showManualEntryAfterFailure('Camera error: Please enter IMEI manually');
    }
  }

  // Select from gallery
  Future<void> _selectFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 90,
      );

      if (image != null) {
        await _processImage(File(image.path), 'gallery');
      }
    } catch (e) {
      print('Gallery error: $e');
      _showManualEntryAfterFailure('Gallery error: Please enter IMEI manually');
    }
  }

  // Process the image and extract IMEI
  Future<void> _processImage(File imageFile, String source) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('Processing Image'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Extracting IMEI from image...'),
          ],
        ),
      ),
    );

    // Simulate image processing delay
    await Future.delayed(Duration(seconds: 2));

    Navigator.of(context).pop(); // Close processing dialog

    // Simulate extraction failure 30% of the time to show manual entry
    bool shouldFail = DateTime.now().millisecond % 100 < 30;

    if (!shouldFail) {
      // Success case - simulated IMEI
      String simulatedIMEI = _simulateIMEIExtraction();

      setState(() {
        _imeiCtrl.text = simulatedIMEI;
      });
      _saveData();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('IMEI scanned successfully: $simulatedIMEI'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );
    } else {
      // Failure case - show manual entry
      _showManualEntryAfterFailure('Could not detect IMEI in the image. Please enter manually.');
    }
  }

  // Show manual entry when scanning fails
  void _showManualEntryAfterFailure(String errorMessage) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('Scanning Failed'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: Colors.orange, size: 48),
            SizedBox(height: 16),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showManualEntry();
            },
            child: Text('Enter Manually'),
          ),
        ],
      ),
    );
  }

  // Manual IMEI entry option
  void _showManualEntry() {
    TextEditingController manualController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Enter IMEI Manually'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Please enter the 15-digit IMEI number:'),
            SizedBox(height: 16),
            TextFormField(
              controller: manualController,
              keyboardType: TextInputType.number,
              maxLength: 15,
              decoration: InputDecoration(
                hintText: 'Enter 15-digit IMEI',
                border: OutlineInputBorder(),
                counterText: '',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              String value = manualController.text;
              if (value.length == 15 && _isValidIMEI(value)) {
                setState(() {
                  _imeiCtrl.text = value;
                });
                _saveData();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('IMEI saved successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Please enter a valid 15-digit IMEI'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  // Simulate IMEI extraction
  String _simulateIMEIExtraction() {
    List<String> sampleIMEIs = [
      '490154203237518',
      '357805023984925',
      '860548042214187',
      '352099103761089',
      '013554006291117'
    ];

    return sampleIMEIs[DateTime.now().millisecond % sampleIMEIs.length];
  }

  bool _isValidIMEI(String code) {
    if (code.length != 15) return false;
    if (!RegExp(r'^[0-9]{15}$').hasMatch(code)) return false;
    return _isValidLuhn(code);
  }

  bool _isValidLuhn(String number) {
    int sum = 0;
    bool alternate = false;

    for (int i = number.length - 1; i >= 0; i--) {
      int digit = int.parse(number[i]);

      if (alternate) {
        digit *= 2;
        if (digit > 9) {
          digit = (digit % 10) + 1;
        }
      }

      sum += digit;
      alternate = !alternate;
    }

    return (sum % 10 == 0);
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.teal[800]),
      ),
    );
  }

  Widget _buildFieldWithTitle({
    required String title,
    required String hintText,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    bool isRequired = true,
    Widget? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title + (isRequired ? ' *' : ''),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 8),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hintText,
            border: OutlineInputBorder(),
            suffixIcon: suffixIcon,
          ),
          keyboardType: keyboardType,
          validator: validator,
          onChanged: (value) => _saveData(),
        ),
        SizedBox(height: 16),
      ],
    );
  }

  Widget _buildDropdownWithTitle({
    required String title,
    required List<String> items,
    required String? value,
    required Function(String?) onChanged,
    required String? Function(String?) validator,
    bool isRequired = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title + (isRequired ? ' *' : ''),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 8),
        DropdownButtonFormField<String>(
          decoration: InputDecoration(
            hintText: 'Select $title',
            border: OutlineInputBorder(),
          ),
          items: items
              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
              .toList(),
          value: value,
          onChanged: onChanged,
          validator: validator,
        ),
        SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Device Details'),
            SizedBox(height: 20),

            // IMEI Number with 60-40 spacing
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'IMEI Number *',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 6, // 60% width for field
                      child: TextFormField(
                        controller: _imeiCtrl,
                        decoration: InputDecoration(
                          hintText: 'Enter 15-digit IMEI number',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'IMEI number is required';
                          if (v.length != 15) return 'IMEI must be exactly 15 digits';
                          if (!RegExp(r'^[0-9]+$').hasMatch(v)) return 'IMEI must contain only numbers';
                          if (!_isValidLuhn(v)) return 'Invalid IMEI number format';
                          return null;
                        },
                        onChanged: (value) => _saveData(),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      flex: 4, // 40% width for button
                      child: Container(
                        height: 60,
                        child: DropdownButton<String>(
                          isExpanded: true, // Makes button take full available width
                          icon: Icon(Icons.qr_code_scanner, color: Colors.blue, size: 24),
                          hint: Text('Scan', style: TextStyle(fontSize: 14)),
                          items: [
                            DropdownMenuItem(
                              value: 'scan',
                              child: Row(
                                children: [
                                  Icon(Icons.camera_alt, size: 20),
                                  SizedBox(width: 8),
                                  Text('Scan with Camera'),
                                ],
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            switch (value) {
                              case 'scan':
                                _scanWithCamera();
                                break;
                              case 'gallery':
                                _selectFromGallery();
                                break;
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
              ],
            ),

            // SIM Operator (kept as requested)
            _buildDropdownWithTitle(
              title: 'SIM Operator',
              items: _simOperators,
              value: widget.formData.simOperator,
              onChanged: (v) {
                setState(() {
                  widget.formData.simOperator = v;
                  _saveData();
                });
              },
              validator: (v) => v == null ? 'SIM operator is required' : null,
            ),

            // Help Text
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
                      'Use the scanner button to capture IMEI from camera or gallery. Manual entry will be prompted if scanning fails.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue[800],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}