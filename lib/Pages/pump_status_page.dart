// lib/Pages/pump_status_page.dart

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import 'package:wattr_ai/Pages/preview_image.dart';
import 'package:wattr_ai/Pages/pump_details.dart';
import '../api/fetch_pump_api.dart';
import '../helpers/checklist_page.dart';
import '../models/pump_info.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img;
import 'dart:io';
import 'dart:ui' as ui;

import '../services/api_service.dart';
import '../services/upload_image_service.dart';
import 'installation_success_page.dart';

import 'dart:math';





class PumpStatusPage extends StatefulWidget {
  final PumpInfo pump;

  const PumpStatusPage({super.key, required this.pump});

  @override
  State<PumpStatusPage> createState() => _PumpStatusPageState();
}

class _PumpStatusPageState extends State<PumpStatusPage> {
  PumpInfo? currentPump;

  bool isOnLoading = false;
  bool isOffLoading = false;
  int timerSeconds = 10;
  bool isRefreshing = false;

  File? capturedImage;
  double? capturedLatitude;
  double? capturedLongitude;
  DateTime? capturedTime;

  bool isChecklistCompleted = false;

  final TextEditingController _pipeDiameterCtrl = TextEditingController();
  final TextEditingController _horizontalLengthCtrl = TextEditingController();

  String _pipeUnit = 'Inch';
  String _lengthUnit = 'Inch';

  final List<String> _units = ['Inch', 'cm', 'mm'];

  late final ApiService _apiService;







  @override
  void initState() {
    super.initState();
    currentPump = widget.pump;
    _apiService = ApiService(baseUrl: PumpApi.baseUrl);

  }




  //========================================
  // TIME AGO HELPER
  //========================================
  String timeAgo(String? timestamp) {
    if (timestamp == null || timestamp.isEmpty) return "N/A";
    try {
      final date = DateTime.parse(timestamp).toLocal();
      final diff = DateTime.now().difference(date);

      if (diff.inSeconds < 60) return "${diff.inSeconds}s ago";
      if (diff.inMinutes < 60) return "${diff.inMinutes}m ago";
      if (diff.inHours < 24) return "${diff.inHours}h ago";
      return "${diff.inDays}d ago";
    } catch (_) {
      return "Invalid";
    }
  }

  //========================================
  // COUNTDOWN + REFRESH LOGIC
  //========================================
  Future<void> startCountdown(bool isOnButton) async {
    setState(() {
      timerSeconds = 10;
      if (isOnButton) {
        isOnLoading = true;
      } else {
        isOffLoading = true;
      }
    });

    for (int i = 10; i > 0; i--) {
      await Future.delayed(Duration(seconds: 1));
      setState(() => timerSeconds = i - 1);
    }

    setState(() {
      isOnLoading = false;
      isOffLoading = false;
       refreshPump();

    });

   // final refreshedPump = await PumpApi.searchPump(currentPump!.imeiNumber);

    // if (refreshedPump != null) {
    //   setState(() => currentPump = refreshedPump);
    // }
  }


  Widget shimmerBox({double height = 80}) {
    return Shimmer.fromColors(
      baseColor: Colors.blueAccent.shade200,
      highlightColor: Colors.orange.shade100,
      child: Container(
        height: height,
        margin: EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }



  void _showSuccessAcknowledgement() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        Future.delayed(Duration(seconds: 2), () {
          Navigator.pop(context); // close dialog
          Navigator.pop(context); // return to pump page
        });

        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle,
                    color: Colors.green, size: 80),
                SizedBox(height: 16),
                Text(
                  "Pump Installation & Field Testing\nCompleted Successfully",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  double _toCm(double value, String unit) {
    switch (unit) {
      case 'Inch':
        return value * 2.54;
      case 'mm':
        return value / 10;
      case 'cm':
      default:
        return value;
    }
  }

  double _calculateDischarge({
    required double diameterCm,
    required double lengthCm,
  }) {
    const double yCm = 22.86; // 9 inches constant
    return 0.0174 * diameterCm * diameterCm * lengthCm / sqrt(yCm);
  }



  void _showWaterDischargePopup() {
    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24), // ⬅️ wider popup

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 500, // ⬅️ controls popup width (tablet friendly)
              ),

          child: Padding(
            padding: const EdgeInsets.all(24), // ⬅️ more inner space

             child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _inputRow(
                  controller: _pipeDiameterCtrl,
                  hint: "Enter Pipe Diameter",
                  unitValue: _pipeUnit,
                  onUnitChanged: (v) {
                    setState(() => _pipeUnit = v);
                  },
                ),
                const SizedBox(height: 16),
                _inputRow(
                  controller: _horizontalLengthCtrl,
                  hint: "Enter Horizontal Length",
                  unitValue: _lengthUnit,
                  onUnitChanged: (v) {
                    setState(() => _lengthUnit = v);
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () async {
                      final d = double.tryParse(_pipeDiameterCtrl.text);
                      final x = double.tryParse(_horizontalLengthCtrl.text);

                      if (d == null || x == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Enter valid numeric values')),
                        );
                        return;
                      }

                      final diameterCm = _toCm(d, _pipeUnit);
                      final lengthCm = _toCm(x, _lengthUnit);

                      final discharge = _calculateDischarge(
                        diameterCm: diameterCm,
                        lengthCm: lengthCm,
                      );


                      Navigator.pop(context);

                      final success = await _apiService.updateDischarge(
                        pumpId: currentPump!.pumpFId,
                        discharge: discharge,
                        wefDate: DateFormat('dd/MM/yyyy').format(DateTime.now()),
                      );

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            success
                                ? 'Water discharge updated successfully'
                                : 'Failed to update discharge',
                          ),
                          backgroundColor: success ? Colors.green : Colors.red,
                        ),
                      );
                    },



                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade300,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      "Enter",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ));
      },
    );
  }



  void _showUploadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, // ⛔ block touch
      builder: (_) => const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  void _hideUploadingDialog() {
    if (Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }




  Future<void> refreshPump() async {
    setState(() => isRefreshing = true);

    final refreshed = await PumpApi.searchPump(currentPump!.imeiNumber);

    if (refreshed != null) {
      setState(() => currentPump = refreshed);
    }

    await Future.delayed(Duration(milliseconds: 300)); // Smooth UX
    setState(() => isRefreshing = false);
  }


  String formatLastEventTime(String? raw) {
    if (raw == null || raw.isEmpty) return "N/A";
    try {
      final dt = DateTime.parse(raw).toLocal();
      return DateFormat("dd/MM/yyyy HH:mm:ss").format(dt);
    } catch (_) {
      // fallback: just replace T if parsing fails
      return raw.replaceAll("T", " ");
    }
  }

  Future<File> compressImage(File file) async {
    final bytes = await file.readAsBytes();
    final image = img.decodeImage(bytes)!;

    final resized = img.copyResize(
      image,
      width: 1280, // enough for proof photos
    );

    final dir = await getTemporaryDirectory();
    final compressedFile =
    File('${dir.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg');

    await compressedFile.writeAsBytes(
      img.encodeJpg(resized, quality: 70),
    );

    return compressedFile;
  }



  //========================================
  // REUSABLE WIDGETS
  //========================================

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black54,
            ),
          ),
          SizedBox(width: 6),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _deviceSummaryCard(PumpInfo pump) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _infoRow("Pump Name:", pump.pumpName),
          _infoRow("IMEI:", pump.imeiNumber),
          _infoRow("SIM:", pump.simNumber),
          SizedBox(height: 6),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.battery_full,
                    color: pump.batteryPercentage > 20
                        ? Colors.green
                        : Colors.red,
                  ),
                  SizedBox(width: 6),
                  Text(
                    "Battery: ${pump.batteryPercentage}%",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),

              Row(
                children: [
                  Icon(
                    Icons.network_cell,
                    color: pump.signalStrengthPercentage > 60
                        ? Colors.green
                        : Colors.orange,
                  ),
                  SizedBox(width: 6),
                  Text(
                    "Signal Strength: ${pump.signalStrengthPercentage}%",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child, EdgeInsets? padding}) {
    return Container(
      padding: padding ?? EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: child,
    );
  }


  Widget _tripleCard({
    required String title,
    required double r,
    required double y,
    required double b,
    required IconData icon,
    required Color color,
  }) {
    Widget item(String lbl, double val, Color c) {
      return Column(
        children: [
          Text(
            lbl,
            style: TextStyle(
              color: c,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          SizedBox(height: 4),
          Text(
            val == 0 ? "-" : val.toStringAsFixed(1),
            style: TextStyle(color: c, fontWeight: FontWeight.w700),
          ),
        ],
      );
    }

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              item("R", r, Colors.red),
              item("Y", y, Colors.orange),
              item("B", b, Colors.blue),
            ],
          ),
        ],
      ),
    );
  }

  Widget _smallBadge(String text, Color bg) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _controlButton(String text, Color color, VoidCallback onTap) {
    return SizedBox(
      height: 50,
      width: 150,
      child: ElevatedButton(
        onPressed: (text.contains("ON") ? isOnLoading : isOffLoading)
            ? null
            : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: (text.contains("ON") ? isOnLoading : isOffLoading)
            ? Text(
                "Wait ${timerSeconds}s",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              )
            : Text(
                text,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  Widget _settingsButton(VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(Icons.settings, color: Colors.white),
        label: Text(
          "Pump Settings",
          style: TextStyle(
            color: Colors.black, // ✅ same as Field Test Done
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.teal, // ✅ SAME as Field Test Done
          padding: EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }


  Widget _actionButton({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white),
        label: Text(
          title,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 16
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blueAccent,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }




  Widget _inputRow({
    required TextEditingController controller,
    required String hint,
    required String unitValue,
    required ValueChanged<String> onUnitChanged,
  }) {
    final bool isDiameter = hint.toLowerCase().contains("diameter");

    final String symbol = isDiameter ? "⌀" : "↔";
    final Color symbolColor =
    isDiameter ? Colors.blueAccent : Colors.orangeAccent;

    return Row(
      children: [
        // 🔹 WIDER TEXT FIELD
        Expanded(
          flex: 5, // ⬅️ increased width
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              prefixIcon: Center(
                widthFactor: 1,
                child: Text(
                  symbol,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: symbolColor,
                  ),
                ),
              ),
              hintText: hint,
              filled: true,
              fillColor: Colors.grey.shade200,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),

        const SizedBox(width: 12),

        // 🔹 SLIMMER UNIT DROPDOWN
        Expanded(
          flex: 2, // ⬅️ reduced width
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(14),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: unitValue,
                isExpanded: true,
                items: _units
                    .map(
                      (u) => DropdownMenuItem(
                    value: u,
                    child: Text(u),
                  ),
                )
                    .toList(),
                onChanged: (v) => onUnitChanged(v!),
              ),
            ),
          ),
        ),
      ],
    );
  }


  Widget _fieldTestButtons(PumpInfo pump) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 48,
            child: ElevatedButton(

              onPressed: isChecklistCompleted ? null : () async {

                final result = await showModalBottomSheet<Map<String, File>>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => CaptureFieldTestPhotosSheet(),
                );

                if (result == null) return;

                final File installationPhoto = result["installation"]!;
                final File dischargePhoto = result["discharge"]!;

                _showUploadingDialog();

                try {
                  final installOk = await UploadService.uploadPumpPhoto(
                    image: installationPhoto,
                    id: pump.pumpFId,
                    type: "Installation",
                    baseUrl: "https://phmc.bitbison.in",
                  );

                  final dischargeOk = await UploadService.uploadPumpPhoto(
                    image: dischargePhoto,
                    id: pump.pumpFId,
                    type: "Discharge",
                    baseUrl: "https://phmc.bitbison.in",
                  );

                  _hideUploadingDialog();

                  if (!installOk || !dischargeOk) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Photo upload failed"),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  // ✅ SUCCESS MESSAGE (VISIBLE)
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Photos uploaded successfully"),
                      duration: Duration(seconds: 1),
                    ),
                  );

                  await Future.delayed(const Duration(milliseconds: 800));

                  // ✅ FETCH CHECKLIST
                  final checklist = await PumpApi.fetchInstallationChecklist();
                  if (checklist == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Unable to load checklist")),
                    );
                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChecklistSheet(
                        formData: checklist,
                        pumpId: pump.pumpFId,
                      ),
                    ),
                  ).then((result) {
                    if (result == true) {
                      _showSuccessAcknowledgement();
                    }
                  });

                } catch (e) {
                  _hideUploadingDialog();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Upload error: $e"),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },




              style: ElevatedButton.styleFrom(
                backgroundColor:
                isChecklistCompleted ? Colors.grey : Colors.green,
              ),
              child: Text(
                "Field Test Done",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: isChecklistCompleted ? null : () {},
              style: ElevatedButton.styleFrom(
                backgroundColor:
                isChecklistCompleted ? Colors.grey : Colors.orange,
              ),
              child: Text(
                "Field Test Pending",
                style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ],
    );
  }

  bool isPumpOffline(PumpInfo pump) {
    if (pump.lastCommunicationAt == null || pump.lastCommunicationAt!.isEmpty) {
      return true;
    }

    final lastTime = DateTime.parse(pump.lastCommunicationAt!).toLocal();
    final diff = DateTime.now().difference(lastTime).inMinutes;

    return diff > pump.inActivePumpDuration;
  }

  Widget _combinedStatusCard(PumpInfo pump) {
    final bool isOffline = isPumpOffline(pump);

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [


          Row(
            children: [
              Icon(Icons.timer, color: Colors.indigo),
              SizedBox(width: 8),
              Text(
                "Last Communication:",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Spacer(),
              Text(
                timeAgo(pump.lastCommunicationAt),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                ),
              ),
            ],
          ),

          SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.power,
                color: pump.electricityAvailable ? Colors.green : Colors.red,
              ),
              SizedBox(width: 8),
              Text(
                "Electricity:",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Spacer(),
              Text(
                pump.electricityAvailable ? "Available" : "Not Available",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: pump.electricityAvailable ? Colors.green : Colors.red,
                ),
              ),
            ],
          ),

          SizedBox(height: 10),

          Row(
            children: [
              Icon(Icons.speed, color: Colors.purple),
              SizedBox(width: 8),
              Text(
                "Power Factor:",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Spacer(),
              Text(
                pump.powerFactor.toStringAsFixed(2),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.purple,
                ),
              ),
            ],
          ),

          SizedBox(height: 10),


          Row(
            children: [
              Icon(Icons.health_and_safety, color: Colors.teal),
              SizedBox(width: 8),
              Text("Health:", style: TextStyle(fontWeight: FontWeight.w600)),
              Spacer(),

              if(pump.electricityHealth != 'Healthy')...[
                Text(
                  pump.electricityHealth,

                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ]
              else
                Text(
                  pump.electricityHealth,

                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),


            ],
          ),

          SizedBox(height: 10),

          Row(
            children: [
              Icon(
                Icons.wifi_tethering,
                color: isOffline ? Colors.red : Colors.green,
              ),
              SizedBox(width: 8),
              Text("Status:", style: TextStyle(fontWeight: FontWeight.w600)),
              Spacer(),
              Text(
                isOffline ? "Offline" : "Online",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isOffline ? Colors.red : Colors.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }




  Future<File> _stampDetailsOnImage(File imageFile, String stampText) async {
    final bytes = await imageFile.readAsBytes();

    // Decode image
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final uiImage = frame.image;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // Draw original image
    canvas.drawImage(uiImage, Offset.zero, Paint());

    // Background rectangle (bottom-left)
    final rectPaint = Paint()
      ..color = Color.fromARGB(180, 0, 0, 0);

    canvas.drawRect(
      Rect.fromLTWH(10, 10, 420, 140),
      rectPaint,
    );

    // Text painter
    final textStyle = ui.TextStyle(
      color: Color.fromARGB(255, 255, 255, 0),
      fontSize: 22,
    );

    final paragraphStyle = ui.ParagraphStyle(
      textAlign: TextAlign.left,
      maxLines: 5,
    );

    int y = 20;
     for (String line in stampText.split("\n")) {
      final builder = ui.ParagraphBuilder(paragraphStyle)
        ..pushStyle(textStyle)
        ..addText(line);

      final paragraph = builder.build();
      paragraph.layout(ui.ParagraphConstraints(width: 400));

      canvas.drawParagraph(paragraph, Offset(20, y.toDouble()));
      y += 30;
    }


    final picture = recorder.endRecording();
    final finalImage = await picture.toImage(uiImage.width, uiImage.height);

    final pngBytes = await finalImage.toByteData(format: ui.ImageByteFormat.png);

    final dir = await getTemporaryDirectory();
    final output = File("${dir.path}/stamped_${DateTime.now().millisecondsSinceEpoch}.png");

    await output.writeAsBytes(pngBytes!.buffer.asUint8List());

    return output;
  }



  Future<bool> _ensureLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Location permission permanently denied. Enable it from Settings.",
          ),
        ),
      );
      return false;
    }

    if (permission == LocationPermission.denied) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Location permission denied"),
        ),
      );
      return false;
    }

    return true; // ✅ granted
  }



  Future<Position?> _safeGetLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
    } catch (e) {
      return null;
    }
  }


  Future<void> _captureImageWithDetails() async {
    try {

      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (pickedFile == null) return;

      // 📍 Location
      Position? position = await _safeGetLocation();
      double lat = position?.latitude ?? 0;
      double lon = position?.longitude ?? 0;

      DateTime now = DateTime.now();
      String formattedDate =
      DateFormat("dd/MM/yyyy HH:mm:ss").format(now);

      String stampText = position != null
          ? "Lat: $lat\nLon: $lon\n$formattedDate"
          : "Location: Not Available\n$formattedDate";

      File stampedImage = await _stampDetailsOnImage(
        File(pickedFile.path),
        stampText,
      );


      bool success = await UploadService.uploadPumpPhoto(
        image: stampedImage,
        id: currentPump!.pumpFId, // use real pump id
        type: "Installation",
        baseUrl: "https://phmc.bitbison.in",
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Photo uploaded successfully"),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Photo upload failed"),
            backgroundColor: Colors.red,
          ),
        );
      }

    } catch (e, st) {
      print(st);
    }
  }





  //========================================
  // MAIN BUILD
  //========================================
  @override
  Widget build(BuildContext context) {
    if (currentPump == null) return Center(child: CircularProgressIndicator());

    final pump = currentPump!;
    final statusLower = pump.statusToShow.toString().toLowerCase();
    final bool isOffline = isPumpOffline(pump);

    Color statusColor = Colors.orange;
    if (statusLower.contains("off")) statusColor = Colors.redAccent;
    if (statusLower.contains("on")) statusColor = Colors.green;
    if (statusLower.contains("offline")) statusColor = Colors.amber[800]!;

    return Scaffold(
      backgroundColor: Color(0xffF6F7F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          "Pump Status",
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        leading: BackButton(color: Colors.black87),

        actions: [
          IconButton(
            icon: Icon(Icons.camera_alt, color: Colors.black87),
           // onPressed: _captureImageWithDetails,

            onPressed: () async {

              // Ask location permission FIRST
              await _ensureLocationPermission();

              // Then open camera regardless (your choice)
              await _captureImageWithDetails();
            },

          ),
        ],

      ),

      // BODY
      body: RefreshIndicator(
        onRefresh: refreshPump,
        color: Colors.blue,
        child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(16),
          child: isRefreshing
              ? Column(
            children: [
              shimmerBox(height: 120),
              shimmerBox(height: 140),
              shimmerBox(height: 120),
              shimmerBox(height: 150),
              shimmerBox(height: 80),
              shimmerBox(height: 70),
            ],
          )
              :  Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // DEVICE SUMMARY
              _sectionTitle("Device Summary"),
              _deviceSummaryCard(pump),
        
              SizedBox(height: 20),
        
              // STATUS OVERVIEW
              _sectionTitle("Status Overview"),
              _combinedStatusCard(pump),
        
              SizedBox(height: 20),
        
              _sectionTitle("Readings"),
        
              Row(
                children: [
                  Expanded(
                    child: _tripleCard(
                      title: "Voltage (V)",
                      icon: Icons.bolt,
                      r: pump.voltageR,
                      y: pump.voltageY,
                      b: pump.voltageB,
                      color: Colors.orange,
                    ),
                  ),
        
                  SizedBox(width: 12),
        
                  Expanded(
                    child: _tripleCard(
                      title: "Current (A)",
                      icon: Icons.flash_on,
                      r: pump.currentR,
                      y: pump.currentY,
                      b: pump.currentB,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),



              SizedBox(height: 25),
        
              Center(
                child: Column(
                  children: [
                    _smallBadge(
                      pump.statusToShow ?? "N/A",
                      isOffline ? Colors.red : statusColor,
                    ),

                    SizedBox(height: 10),

                    if (pump.lastEventTime != null &&
                        pump.lastEventTime!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.access_time, size: 16, color: Colors.grey[700]),
                          const SizedBox(width: 6),
                          Text(
                            "Last Event: ${formatLastEventTime(pump.lastEventTime)}",
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],

                    SizedBox(height: 16),
        
                    if (!isOffline) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                            _controlButton("Turn ON", Colors.green, () async {
                          bool ok = await PumpApi.sendPumpCommand(
                            pumpId: pump.pumpFId,
                            value: "On",
                          );

                          if (ok) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Command sent successfully!"),
                                backgroundColor: Colors.green,
                              ),
                            );
                            startCountdown(true);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Failed to send command"),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }),
                          SizedBox(width: 12),
                          _controlButton("Turn OFF", Colors.redAccent, () async {
                            bool ok = await PumpApi.sendPumpCommand(
                              pumpId: pump.pumpFId,
                              value: "Off",
                            );

                            if (ok) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Command sent successfully!"),
                                  backgroundColor: Colors.green,
                                ),
                              );
                              startCountdown(false);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Failed to send command"),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }),

                        ],
                      ),
                    ]
                    // else ...[
                    //   Text(
                    //     "Device Offline",
                    //     style: TextStyle(
                    //       fontWeight: FontWeight.bold,
                    //       fontSize: 16,
                    //       color: Colors.red,
                    //     ),
                    //   ),
                    // ],
                  ],
                ),
              ),
        
              SizedBox(height: 24),
        
              // ACTIONS
              _sectionTitle("Actions"),
              _settingsButton(() {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => PumpDetailsPage(pump: pump)),
                );
              }),
              const SizedBox(height: 12),

              _actionButton(
                title: "Water Discharge",
                icon: Icons.water_drop,
                onTap: _showWaterDischargePopup,
              ),
        
              SizedBox(height: 14),
              _fieldTestButtons(pump),
        
              SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
