import 'dart:io';
import 'package:flutter/material.dart';

import '../services/upload_image_service.dart';

class ImagePreviewPage extends StatelessWidget {
  final File image;
  final double latitude;
  final double longitude;
  final String timestamp;

  const ImagePreviewPage({
    super.key,
    required this.image,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Image Preview")),
      body: Column(
        children: [
          // IMAGE PREVIEW
          Expanded(child: Image.file(image, fit: BoxFit.contain)),

          // DETAILS
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Latitude: $latitude"),
                Text("Longitude: $longitude"),
                Text("Time: $timestamp"),
              ],
            ),
          ),

          // SUBMIT BUTTON
          Padding(
            padding: EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: () async {


                bool success = await UploadService.uploadPumpPhoto(
                  image: image,
                  id: 1,
                  type: "Installation",
                  baseUrl: "https://phmc.bitbison.in",
                );


                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Uploaded successfully")),
                  );
                  Navigator.pop(context, true);
                } else {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text("Upload failed")));
                }
              },

              child: Text("Submit"),
            ),
          ),
        ],
      ),
    );
  }
}
