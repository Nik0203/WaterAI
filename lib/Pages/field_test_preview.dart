import 'dart:io';

import 'package:flutter/material.dart';

class FieldTestPreviewPage extends StatelessWidget {
  final File installationImage;
  final File dischargeImage;
  final double latitude;
  final double longitude;
  final String timestamp;

  const FieldTestPreviewPage({
    super.key,
    required this.installationImage,
    required this.dischargeImage,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Field Test Preview")),
      body: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: _imageCard("Installation Photo", installationImage),
                ),
                Expanded(
                  child: _imageCard("Discharge Photo", dischargeImage),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Latitude: $latitude"),
                Text("Longitude: $longitude"),
                Text("Time: $timestamp"),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 48),
              ),
              onPressed: () {
                Navigator.pop(context, true); // continue checklist
              },
              child: Text("Confirm & Continue"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageCard(String title, File image) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(image, fit: BoxFit.cover),
            ),
          ),
        ],
      ),
    );
  }
}
