import 'package:flutter/material.dart';

class AppPopup {
  static Future<void> showMessage(
      BuildContext context, {
        required String status,
        required String message,
        VoidCallback? onOk,        // ✅ Add callback
      }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: Text(
          status == "Success" ? "Success" : "Failed",
          style: TextStyle(
            color: status == "Success" ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);  // close popup
              if (onOk != null) onOk(); // ✅ navigate after close
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }



}
