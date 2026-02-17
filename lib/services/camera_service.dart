import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class IMEIScannerScreen extends StatefulWidget {
  @override
  State<IMEIScannerScreen> createState() => _IMEIScannerScreenState();
}

class _IMEIScannerScreenState extends State<IMEIScannerScreen> {
  bool alreadyScanned = false;
  final MobileScannerController controller = MobileScannerController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Scan IMEI"),
        centerTitle: true,
      ),
      body: MobileScanner(
        controller: controller,
        onDetect: (capture) {
          if (alreadyScanned) return;
          alreadyScanned = true;

          final barcode = capture.barcodes.first;
          final String? value = barcode.rawValue;

          if (value != null && value.isNotEmpty) {
            controller.stop();   // Stop camera
            Navigator.pop(context, value);   // Return scanned result
          }
        },
      ),
    );
  }
}
