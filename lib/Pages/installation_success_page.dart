import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';

class CaptureFieldTestPhotosSheet extends StatefulWidget {
  @override
  State<CaptureFieldTestPhotosSheet> createState() =>
      _CaptureFieldTestPhotosSheetState();
}

class _CaptureFieldTestPhotosSheetState
    extends State<CaptureFieldTestPhotosSheet> {

  File? installationPhoto;
  File? dischargePhoto;

  final picker = ImagePicker();


  Future<void> pickPhoto(bool isInstallation) async {


    final source = await showDialog<ImageSource>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Select Source"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, ImageSource.camera),
            child: Text("Camera"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, ImageSource.gallery),
            child: Text("Gallery"),
          ),
        ],
      ),
    );

    if (source == null) {
       return;
    }

    final picked = await picker.pickImage(
      source: source,
      imageQuality: 85,
    );

    if (picked == null) {
       return;
    }


    File file = File(picked.path);



    setState(() {
      if (isInstallation) {
        installationPhoto = file;
       } else {
        dischargePhoto = file;
       }
    });

  }

  @override
  Widget build(BuildContext context) {
    final canContinue =
        installationPhoto != null && dischargePhoto != null;


    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          Text(
            "Capture Field Testing Photos",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          SizedBox(height: 20),

          ListTile(
            leading: Icon(Icons.camera_alt),
            title: Text("Installation Photo"),
            trailing: installationPhoto != null
                ? Icon(Icons.check, color: Colors.green)
                : null,
            onTap: () {
               pickPhoto(true);
            },
          ),

          ListTile(
            leading: Icon(Icons.camera),
            title: Text("Discharge Measurement Photo"),
            trailing: dischargePhoto != null
                ? Icon(Icons.check, color: Colors.green)
                : null,
            onTap: () {
               pickPhoto(false);
            },
          ),

          SizedBox(height: 16),

          ElevatedButton(
            onPressed: canContinue
                ? () {

              Navigator.pop(context, {
                "installation": installationPhoto!,
                "discharge": dischargePhoto!,
              });
            }
                : null,
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, 48),
            ),
            child: Text("Continue"),
          ),
        ],
      ),
    );
  }
}
