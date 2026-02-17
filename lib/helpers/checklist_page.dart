import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../api/fetch_pump_api.dart';
import '../models/pump_info.dart';

class ChecklistSheet extends StatefulWidget {
  final List<dynamic> formData;
  final int pumpId;

  final ScrollController? scrollController;

  const ChecklistSheet({
    super.key,
    required this.formData,
    required this.pumpId,
    this.scrollController,
  });


  @override
  State<ChecklistSheet> createState() => _ChecklistSheetState();
}

class _ChecklistSheetState extends State<ChecklistSheet> {
  late List<bool> selected;
  bool isSubmitting = false; // ✅ ADD THIS


  @override
  void initState() {
    super.initState();
    selected = List<bool>.filled(widget.formData.length, false);
  }




  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: ListView(
        controller: widget.scrollController,
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Container(
              height: 5,
              width: 40,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),

          Text(
            "Tick to confirm completion",
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 16),

          ...List.generate(widget.formData.length, (i) {
            final item = widget.formData[i];
            return Row(
              children: [
                Checkbox(
                  value: selected[i],
                  onChanged: (v) => setState(() => selected[i] = v ?? false),
                ),
                Expanded(child: Text(item["Item"], style: const TextStyle(fontSize: 14))),
              ],
            );
          }),

          const SizedBox(height: 20),

          ElevatedButton(


            onPressed: isSubmitting ? null : () async {

              final ids = <int>[];

              for (int i = 0; i < selected.length; i++) {
                if (selected[i]) ids.add(widget.formData[i]["Id"]);
              }

              if (ids.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Please select at least one item")),
                );
                return;
              }

              setState(() => isSubmitting = true); // 🔄 START LOADER

              try {
                final checklistOk = await PumpApi.submitFinalChecklist(
                  pumpId: widget.pumpId,
                  checklistIds: ids,
                );

                if (!checklistOk) {
                  throw Exception("Checklist submission failed");
                }

                final fieldTestOk = await PumpApi.updateFieldTestStatus(
                  pumpId: widget.pumpId,
                );

                if (!fieldTestOk) {
                  throw Exception("Field test status update failed");
                }

                Navigator.pop(context, true); // ✅ SUCCESS

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Installation & Field Testing completed successfully!"),
                  ),
                );

              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(e.toString())),
                );
              } finally {
                if (mounted) {
                  setState(() => isSubmitting = false); // 🔄 STOP LOADER
                }
              }
            },



            // onPressed: () async {
            //   final ids = <int>[];
            //
            //   for (int i = 0; i < selected.length; i++) {
            //     if (selected[i]) ids.add(widget.formData[i]["Id"]);
            //   }
            //
            //   if (ids.isEmpty) {
            //     ScaffoldMessenger.of(context).showSnackBar(
            //       SnackBar(content: Text("Please select at least one item")),
            //     );
            //     return;
            //   }
            //
            //   // ---------------- SUBMIT CHECKLIST ----------------
            //   final checklistOk = await PumpApi.submitFinalChecklist(
            //     pumpId: widget.pumpId,
            //     checklistIds: ids,
            //   );
            //
            //   if (!checklistOk) {
            //     ScaffoldMessenger.of(context).showSnackBar(
            //       SnackBar(content: Text("Checklist submission failed")),
            //     );
            //     return;
            //   }
            //
            //   // ---------------- UPDATE FIELD TEST STATUS ----------------
            //   final fieldTestOk = await PumpApi.updateFieldTestStatus(
            //     pumpId: widget.pumpId,
            //   );
            //
            //   if (!fieldTestOk) {
            //     ScaffoldMessenger.of(context).showSnackBar(
            //       SnackBar(content: Text("Field test status update failed")),
            //     );
            //     return;
            //   }
            //
            //   // ---------------- SUCCESS ----------------
            //   Navigator.pop(context, true);
            //
            //   ScaffoldMessenger.of(context).showSnackBar(
            //     SnackBar(content: Text("Installation & Field Testing completed successfully!")),
            //   );
            // },

            // onPressed: () async {
            //   final ids = <int>[];
            //
            //   for (int i = 0; i < selected.length; i++) {
            //     if (selected[i]) ids.add(widget.formData[i]["Id"]);
            //   }
            //
            //   if (ids.isEmpty) {
            //     ScaffoldMessenger.of(context).showSnackBar(
            //       SnackBar(content: Text("Please select at least one item")),
            //     );
            //     return;
            //   }
            //
            //   final ok = await PumpApi.submitFinalChecklist(
            //     pumpId: widget.pumpId,
            //     checklistIds: ids,
            //   );
            //
            //   if (ok) {
            //     Navigator.pop(context, true);   // <-- send success back
            //     ScaffoldMessenger.of(context)
            //         .showSnackBar(SnackBar(content: Text("Checklist submitted successfully!")));
            //   }
            //
            //   else {
            //     ScaffoldMessenger.of(context)
            //         .showSnackBar(SnackBar(content: Text("Submission failed")));
            //   }
            // },
            //child: const Text("Submit Checklist"),

            child: isSubmitting
                ? const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Colors.white,
              ),
            )
                : const Text("Submit Checklist"),

            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              minimumSize: Size(double.infinity, 50),
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
