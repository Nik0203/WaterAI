// lib/Pages/pump_details.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import '../api/fetch_pump_api.dart';
import '../models/pump_info.dart';

class PumpDetailsPage extends StatefulWidget {
  final PumpInfo pump;
  const PumpDetailsPage({super.key, required this.pump});

  @override
  State<PumpDetailsPage> createState() => _PumpDetailsPageState();
}

class _PumpDetailsPageState extends State<PumpDetailsPage> {
  bool isLoading = true;
  Map<String, dynamic>? configData;

  // Voltage controllers (user input - left empty)
  final TextEditingController voltR = TextEditingController();
  final TextEditingController voltY = TextEditingController();
  final TextEditingController voltB = TextEditingController();

  // Current controllers (user input - left empty)
  final TextEditingController currR = TextEditingController();
  final TextEditingController currY = TextEditingController();
  final TextEditingController currB = TextEditingController();

  // Protection controllers (prefilled with fetched values and editable)
  final TextEditingController underV = TextEditingController(); // Vmin
  final TextEditingController overV = TextEditingController(); // Vmax
  final TextEditingController dryRun = TextEditingController(); // Imin
  final TextEditingController overCurrent = TextEditingController(); // Imax
  final TextEditingController maxTemp = TextEditingController(); // maxTemp
  final TextEditingController curImb = TextEditingController(); // CurrentImbalancePercent
  final TextEditingController autoDur = TextEditingController(); // AutoDuration
  final TextEditingController autoDelay = TextEditingController(); // AutoDelay

  // Gain controllers (protection fields) - prefilled (editable)
  final TextEditingController gainVR = TextEditingController();
  final TextEditingController gainVY = TextEditingController();
  final TextEditingController gainVB = TextEditingController();

  final TextEditingController gainIR = TextEditingController();
  final TextEditingController gainIY = TextEditingController();
  final TextEditingController gainIB = TextEditingController();

  final TextEditingController phasedownCtrl = TextEditingController();

  // Toggle states (local)
  bool mechFault = false;
  bool underVEnable = false;
  bool overVEnable = false;
  bool dryRunEnable = false;
  bool overloadEnable = false;
  bool tempEnable = false;
  bool reversePhaseEnable = false;
  bool phaseDownEnable = false;
  Color softOrange = Color(0xFFFF9800).withOpacity(0.6); // 60% opacity


  // Dropdown / toggle selection states
  String? buttonTypeSelected;
  String? modeSelected;

  // fetched values for voltage/current display
  String fetchedVGR = "-", fetchedVGY = "-", fetchedVGB = "-";
  String fetchedIGR = "-", fetchedIGY = "-", fetchedIGB = "-";

  // helpers
  int fwVersion = 0;
  String phaseCommand = "SetPhaseDownEnable"; // safe default

  // countdown state: command -> seconds left
  final Map<String, int> _countdowns = {};
  // timers: command -> Timer
  final Map<String, Timer> _timers = {};

  final List<TextInputFormatter> intOnlyFormatter = [
    FilteringTextInputFormatter.digitsOnly,
  ];


  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  // ---------------- Shimmer helper ----------------
  Widget shimmerBox({double height = 80}) {
    return Shimmer.fromColors(
      baseColor: Colors.blueAccent.shade200,
      highlightColor: Colors.orange.shade100,
      child: Container(
        height: height,
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Future<void> _loadConfig() async {
    setState(() => isLoading = true);

    final cfg = await PumpApi.getDeviceConfig(widget.pump.deviceId ?? 0);

    if (cfg == null || cfg["Data"] == null || cfg["Data"].isEmpty) {
      configData = {};
      setState(() => isLoading = false);
      return;
    }

    configData = Map<String, dynamic>.from(cfg["Data"][0]);
    configData = Map<String, dynamic>.from(cfg["Data"][0]);

    fwVersion = int.tryParse((configData!["FirmwareVersion"] ?? "0").toString()) ?? 0;
    phaseCommand = fwVersion > 19 ? "SetPhaseImbEnable" : "SetPhaseDownEnable";

    // Voltage / Current fetched values
    // Voltage gains (display only)
    fetchedVGR = _intOnlyDisplay(configData!["VGR"]);
    fetchedVGY = _intOnlyDisplay(configData!["VGY"]);
    fetchedVGB = _intOnlyDisplay(configData!["VGB"]);

// Current gains (display only)
    fetchedIGR = _intOnlyDisplay(configData!["IGR"]);
    fetchedIGY = _intOnlyDisplay(configData!["IGY"]);
    fetchedIGB = _intOnlyDisplay(configData!["IGB"]);


    // Protection textfields
   // underV.text = (configData!["Vmin"] ?? "").toString();

    underV.text       = _intOnlyDisplay(configData!["Vmin"]);
    overV.text        = _intOnlyDisplay(configData!["Vmax"]);
    dryRun.text       = _intOnlyDisplay(configData!["Imin"]);
    overCurrent.text  = _intOnlyDisplay(configData!["Imax"]);
    maxTemp.text      = _intOnlyDisplay(configData!["maxTemp"]);
    curImb.text       = _intOnlyDisplay(configData!["CurrentImbalancePercent"]);
    autoDur.text      = _intOnlyDisplay(configData!["AutoDuration"]);
    autoDelay.text    = _intOnlyDisplay(configData!["AutoDelay"]);
    phasedownCtrl.text = _intOnlyDisplay(configData!["PhasedownVoltage"]);

    autoDelay.text = (configData!["AutoDelay"] ?? "").toString();

    // Gains
    gainVR.text = (configData!["VGR"] ?? "").toString();
    gainVY.text = (configData!["VGY"] ?? "").toString();
    gainVB.text = (configData!["VGB"] ?? "").toString();

    gainIR.text = (configData!["IGR"] ?? "").toString();
    gainIY.text = (configData!["IGY"] ?? "").toString();
    gainIB.text = (configData!["IGB"] ?? "").toString();

    // Toggles
    mechFault = configData!["MechanicalFaultEnable"] == true;
    underVEnable = configData!["UnderVoltageEnable"] == true;
    overVEnable = configData!["OverVoltageEnable"] == true;
    dryRunEnable = configData!["DryRunEnable"] == true;
    overloadEnable = configData!["OverloadEnable"] == true;
    tempEnable = configData!["TemperatureEnable"] == true;
    reversePhaseEnable = configData!["ReversePhaseEnable"] == true;
    phaseDownEnable = configData!["PhasedownEnable"] == true;

    // ---- SAFE DROPDOWN FIXES ----
    String? rawBType = configData!["BType"]?.toString().trim();
    buttonTypeSelected = (rawBType == "2" || rawBType == "3") ? rawBType : null;

    // String? rawMode = configData!["Mode"]?.toString().trim();
    // modeSelected = (rawMode == "Auto" || rawMode == "Manual") ? rawMode : null;

    final rawMode = configData!["Mode"];

    if (rawMode == true || rawMode == "True" || rawMode == "true" || rawMode == 1 || rawMode == "1") {
      modeSelected = "Auto";
    } else if (rawMode == false || rawMode == "False" || rawMode == "false" || rawMode == 0 || rawMode == "0") {
      modeSelected = "Manual";
    } else if (rawMode == "Auto" || rawMode == "Manual") {
      modeSelected = rawMode.toString();
    } else {
      modeSelected = null;
    }


 //   phasedownCtrl.text = (configData!["PhasedownVoltage"] ?? "").toString();

    // Clear user input fields
    voltR.clear();
    voltY.clear();
    voltB.clear();
    currR.clear();
    currY.clear();
    currB.clear();

    setState(() => isLoading = false);
  }

  // ---------------- validation helpers ----------------
  bool _isValidInt(String v, int maxDigits, {int? min, int? max}) {
    if (!RegExp(r'^\d+$').hasMatch(v)) return false;
    if (v.length > maxDigits) return false;
    final n = int.tryParse(v);
    if (n == null) return false;
    if (min != null && n < min) return false;
    if (max != null && n > max) return false;
    return true;
  }

  bool _isValidFloatWithMaxBeforeDecimal(String v, int maxBeforeDecimal) {
    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(v)) return false;
    final parts = v.split('.');
    if (parts[0].length > maxBeforeDecimal) return false;
    return true;
  }

  // ---------------- countdown helpers ----------------
  void _startCountdownForCommand(String command) {
    // cancel if already running
    _timers[command]?.cancel();

    setState(() => _countdowns[command] = 3);

    _timers[command] = Timer.periodic(const Duration(seconds: 1), (t) {
      final left = (_countdowns[command] ?? 0) - 1;
      if (left <= 0) {
        t.cancel();
        _timers.remove(command);
        _countdowns.remove(command);
        // after countdown finished, show shimmer by calling _loadConfig which sets isLoading
        _loadConfig();
      } else {
        setState(() => _countdowns[command] = left);
      }
    });
  }

  Future<void> _sendCommandWithCountdown(String command, String value) async {
    // Call send HTTP immediately so device sees command; show message
    _showSnack("Command sent successfully — please wait…");
    final ok = await PumpApi.sendFieldCommand(pumpId: widget.pump.pumpFId, command: command, value: value);
    if (!ok) {
      _showError("Send failed for $command");
      return;
    }
    // start UI countdown regardless; _startCountdownForCommand will call _loadConfig when done
    _startCountdownForCommand(command);
  }

  Future<void> _sendToggleWithCountdown(String command, bool state) async {
    final val = state ? "True" : "False";
    _showSnack("Sent $command = $val — refreshing in 3s");
    final ok = await PumpApi.sendFieldCommand(pumpId: widget.pump.pumpFId, command: command, value: val);
    if (!ok) {
      _showError("Send failed for $command");
      return;
    }
    _startCountdownForCommand(command);
  }

  Future<void> _sendCommand(String command, String value) async {
    // kept for backward compatibility in places that call _sendCommand directly
    await _sendCommandWithCountdown(command, value);
  }

  void _showError(String s) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s), backgroundColor: Colors.red));
  }

  void _showSnack(String s) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  }


  String _intOnlyDisplay(dynamic value) {
    if (value == null) return "-";

    final s = value.toString().trim();
    if (s.isEmpty) return "-";

    final d = double.tryParse(s);
    if (d == null) return "-";

    return d.toInt().toString(); // 🔥 removes decimal always
  }


  int _parseIntOrError(String v) {
    final n = int.tryParse(v);
    if (n == null) throw Exception("Invalid integer");
    return n;
  }

  String _scaledVoltage(String input) {
    // Voltage × 100
    final v = _parseIntOrError(input);
    return (v * 100).toString();
  }

  String _scaledCurrent(String input) {
    // Current × 1000
    final i = _parseIntOrError(input);
    return (i * 1000).toString();
  }


  // ---------------- compact row builder ----------------
  // label | optional toggle | textbox (prefilled) | SEND
  Widget _compactProtectionRow({
    required String label,
    required TextEditingController controller,
    required String command,
    required int maxDigits,
    bool withToggle = false,
    required ValueChanged<bool>? onToggleChanged,
    bool? toggleValue,
    int? min,
    int? max,
    bool isFloat = false,
    int maxDigitsBeforeDecimal = 3,
  }) {
    final int? secondsLeft = _countdowns[command];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔥 TITLE ABOVE ROW
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),

          // 🔥 ROW → [Toggle] [TextField] [Send Button]
          Row(
            children: [
              // TOGGLE
              if (withToggle)
                Switch(
                  value: toggleValue ?? false,
                  onChanged: (v) async {
                    if (onToggleChanged != null) onToggleChanged(v);
                    setState(() {});
                  },
                ),

              // TEXTFIELD
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  inputFormatters: intOnlyFormatter,

                  decoration: const InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // SEND BUTTON
              ElevatedButton(
                onPressed: (secondsLeft != null && secondsLeft > 0)
                    ? null
                    : () async {
                  final val = controller.text.trim();
                  if (val.isEmpty) {
                    _showError("Enter value");
                    return;
                  }

                  if (isFloat) {
                    if (!_isValidFloatWithMaxBeforeDecimal(
                        val, maxDigitsBeforeDecimal)) {
                      _showError("Invalid float");
                      return;
                    }
                  } else {
                    if (!_isValidInt(val, maxDigits, min: min, max: max)) {
                      _showError("Invalid number");
                      return;
                    }
                  }

                  await _sendCommandWithCountdown(command, val);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: softOrange,//Colors.orange,
                ),
                child: (secondsLeft != null && secondsLeft > 0)
                    ? Text("${secondsLeft}s")
                    : const Icon(Icons.send, color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }


  // ---------------- voltage/current per-phase field (small) ----------------
  // Input is empty, fetched value is shown below input
  Widget _phaseSmallField({
    required String phase,
    required TextEditingController controller,
    required String command,
    required String fetchedValue,
    required bool isFloat,
  }) {
    final int? secondsLeft = _countdowns[command];

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          SizedBox(
            width: 70,
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              inputFormatters: intOnlyFormatter,

              decoration: InputDecoration(labelText: phase, isDense: true, border: OutlineInputBorder()),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: secondsLeft != null && secondsLeft > 0
                ? null
                : () async {
              final val = controller.text.trim();
              if (val.isEmpty) {
                _showError("Enter value");
                return;
              }

              if (isFloat) {
                if (!_isValidFloatWithMaxBeforeDecimal(val, 3)) {
                  _showError("Invalid float (max 3 digits before decimal)");
                  return;
                }
              } else {
                if (!_isValidInt(val, 3)) {
                  _showError("Integer 0-999 allowed (max 3 digits)");
                  return;
                }
              }

              final scaledValue = _scaledCurrent(val);
              await _sendCommandWithCountdown(command, scaledValue);
            },
            style: ElevatedButton.styleFrom(backgroundColor: softOrange, shape: const CircleBorder()),
            child: secondsLeft != null && secondsLeft > 0 ? Text("${secondsLeft}s") : const Icon(Icons.send, color: Colors.white),
          ),
        ]),
        const SizedBox(height: 6),
        Text("Current Gain: $fetchedValue", style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ]),
    );
  }

  Widget _phaseVoltageSmallField({
    required String phase,
    required TextEditingController controller,
    required String command,
    required String fetchedValue,
    required bool isFloat,
  }) {
    final int? secondsLeft = _countdowns[command];

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          SizedBox(
            width: 70,
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              inputFormatters: intOnlyFormatter,

              decoration: InputDecoration(labelText: phase, isDense: true, border: OutlineInputBorder()),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: secondsLeft != null && secondsLeft > 0
                ? null
                : () async {
              final val = controller.text.trim();
              if (val.isEmpty) {
                _showError("Enter value");
                return;
              }

              if (isFloat) {
                if (!_isValidFloatWithMaxBeforeDecimal(val, 3)) {
                  _showError("Invalid float (max 3 digits before decimal)");
                  return;
                }
              } else {
                if (!_isValidInt(val, 3)) {
                  _showError("Integer 0-999 allowed (max 3 digits)");
                  return;
                }
              }

              final scaledValue = _scaledVoltage(val);


              await _sendCommandWithCountdown(command, scaledValue);
            },
            style: ElevatedButton.styleFrom(backgroundColor: softOrange, shape: const CircleBorder()),
            child: secondsLeft != null && secondsLeft > 0 ? Text("${secondsLeft}s") : const Icon(Icons.send, color: Colors.white),
          ),
        ]),
        const SizedBox(height: 6),
        Text("Voltage Gain: $fetchedValue", style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ]),
    );
  }




  String formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return "-";
    try {
      final dt = DateTime.parse(raw).toLocal();
      return DateFormat("dd/MM/yy hh:mm:ss a").format(dt);
    } catch (e) {
      return raw;
    }
  }

  Future<void> refreshConfig() async {
    await _loadConfig();   // reload config data
  }




  // ---------------- build ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pump Configuration"),
        backgroundColor: Colors.orange.shade600,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: softOrange,//Colors.orange,
          onRefresh: refreshConfig,
          child: isLoading
              ? const Center(
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: Colors.orange,
            ),
          )

              : SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Info
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                    Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // NAME
                      Text(
                        "Name: ${widget.pump.pumpName}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),

                      // IMEI (copyable)
                      InkWell(
                        onTap: () {
                          Clipboard.setData(
                              ClipboardData(text: widget.pump.imeiNumber ?? "")
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("IMEI copied!"))
                          );
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "IMEI: ${widget.pump.imeiNumber}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.copy, size: 16, color: Colors.grey),
                          ],
                        ),
                      ),
                    ],
                  ),



              SizedBox(height: 10),
          
                      // 🔥 ROW 2 → FW Version | HW Version
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "FW Version: ${configData?["FirmwareVersion"] ?? "-"}",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            "HW Version: ${configData?["HardwareVersion"] ?? "-"}",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
          
                      SizedBox(height: 10),
          
                      // 🔥 ROW 3 → Updated time
                      Text(
                        "Last Configuration: ${formatDate(configData?["LastUpdatedAt"])}",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
          
          
              const SizedBox(height: 12),
          
              // Protections: compact rows (label | toggle? | textfield | send)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Protections", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),

                      _compactProtectionRow(
                        label: fwVersion > 19
                            ? "Phase Imbalance (PhasedownVoltage)"
                            : "Phase Down (PhasedownVoltage)",
                        controller: phasedownCtrl,
                        command: phaseCommand,
                        maxDigits: 3,
                        withToggle: true,
                        toggleValue: phaseDownEnable,
                        // onToggleChanged: (v) => phaseDownEnable = v,

                        onToggleChanged: (v) async {
                          phaseDownEnable = v;
                          await _sendToggleWithCountdown(phaseCommand, v);
                        },

                      ),
                      _compactProtectionRow(
                        label: "Mechanical Fault (%)",
                        controller: curImb,
                        command: "SetCurrentImbPer",
                        maxDigits: 2,
                        min: 0,
                        max: 99,
                        withToggle: true,
                        toggleValue: mechFault,
                       // onToggleChanged: (v) => mechFault = v,
                        onToggleChanged: (v) async {
                          mechFault = v;
                          await _sendToggleWithCountdown("SetMechFailEnable", v);
                        },
          
                      ),
                      _compactProtectionRow(
                        label: "Under Voltage (Vmin)",
                        controller: underV,
                        command: "SetUnderVoltageLimit",
                        maxDigits: 3,
                        withToggle: true,
                        toggleValue: underVEnable,
                       // onToggleChanged: (v) => underVEnable = v,
                        onToggleChanged: (v) async {
                          underVEnable = v;
                          await _sendToggleWithCountdown("SetUnderVoltageEnable", v);
                        },
          
                      ),
                      _compactProtectionRow(
                        label: "Over Voltage (Vmax)",
                        controller: overV,
                        command: "SetOverVoltageLimit",
                        maxDigits: 3,
                        withToggle: true,
                        toggleValue: overVEnable,
                    //    onToggleChanged: (v) => overVEnable = v,
          
                        onToggleChanged: (v) async {
                          overVEnable = v;
                          await _sendToggleWithCountdown("SetOverVoltageEnable", v);
                        },
          
                      ),
                      _compactProtectionRow(
                        label: "Dry Run (Imin)",
                        controller: dryRun,
                        command: "SetDryRunLimit",
                        maxDigits: 3,
                        withToggle: true,
                        toggleValue: dryRunEnable,
                     //   onToggleChanged: (v) => dryRunEnable = v,
                        onToggleChanged: (v) async {
                          dryRunEnable = v;
                          await _sendToggleWithCountdown("SetDryRunEnable", v);
                        },
          
                      ),
                      _compactProtectionRow(
                        label: "Overload (Imax)",
                        controller: overCurrent,
                        command: "SetOverCurrentLimit",
                        maxDigits: 3,
                        withToggle: true,
                        toggleValue: overloadEnable,
                      //  onToggleChanged: (v) => overloadEnable = v,
                        onToggleChanged: (v) async {
                          tempEnable = v;
                          await _sendToggleWithCountdown("SetTempEnable", v);
                        },
          
                      ),
                      _compactProtectionRow(
                        label: "Over Heat (maxTemp)",
                        controller: maxTemp,
                        command: "SetMaxTemp",
                        maxDigits: 3,
                        withToggle: true,
                        toggleValue: tempEnable,
                    //    onToggleChanged: (v) => tempEnable = v,
          
                        onToggleChanged: (v) async {
                          tempEnable = v;
                          await _sendToggleWithCountdown("SetTempEnable", v);
                        },
          
                      ),

                      // 🔥 REVERSE PHASE — INSIDE PROTECTIONS
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Reverse Phase",
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Switch(
                                  value: reversePhaseEnable,
                                  onChanged: (_countdowns["SetReversePhaseEnable"] != null &&
                                      _countdowns["SetReversePhaseEnable"]! > 0)
                                      ? null
                                      : (v) async {
                                    setState(() {
                                      reversePhaseEnable = v;
                                    });
                                    await _sendToggleWithCountdown(
                                      "SetReversePhaseEnable",
                                      v,
                                    );
                                  },
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  reversePhaseEnable ? "Enabled" : "Disabled",
                                  style: const TextStyle(fontSize: 15),
                                ),
                                const Spacer(),
                                if (_countdowns["SetReversePhaseEnable"] != null &&
                                    _countdowns["SetReversePhaseEnable"]! > 0)
                                  Text(
                                    "${_countdowns["SetReversePhaseEnable"]}s",
                                    style: TextStyle(color: softOrange),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),




                    ],
                  ),
                ),
              ),
          
          
          
              const SizedBox(height: 12),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // const Text(
                      //   "Mode & Reverse Phase",
                      //   style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      // ),

                      const SizedBox(height: 20),

                      // -------------------- MODE --------------------
                      const Text("Mode", style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 10),

                      ToggleButtons(
                        isSelected: [
                          modeSelected == "Auto",
                          modeSelected == "Manual",
                        ],
                        onPressed: (_countdowns["SetMode"] != null &&
                            _countdowns["SetMode"]! > 0)
                            ? null
                            : (index) async {
                          setState(() {
                            modeSelected = index == 0 ? "Auto" : "Manual";
                          });
                        //  await _sendCommandWithCountdown("SetMode", modeSelected!);

                          final boolVal = modeSelected == "Auto" ? "Auto" : "Manual";
                          await _sendCommandWithCountdown("SetMode", boolVal);

                        },
                        borderRadius: BorderRadius.circular(10),
                        fillColor: softOrange,
                        selectedColor: Colors.white,
                        color: Colors.black87,
                        constraints:
                        const BoxConstraints(minHeight: 40, minWidth: 120),
                        children: [
                          Builder(builder: (_) {
                            final sec = _countdowns["SetMode"];
                            final sel = modeSelected == "Auto";
                            final label = (sel && sec != null && sec > 0)
                                ? "${sec}s"
                                : "Auto";
                            return Text(label);
                          }),
                          Builder(builder: (_) {
                            final sec = _countdowns["SetMode"];
                            final sel = modeSelected == "Manual";
                            final label = (sel && sec != null && sec > 0)
                                ? "${sec}s"
                                : "Manual";
                            return Text(label);
                          }),
                        ],
                      ),

                      const SizedBox(height: 30),


                      // SizedBox(height: 12),
                      // Text(
                      //   "Current: ReversePhase=${configData?["ReversePhaseEnable"] ?? "-"}",
                      //   style: const TextStyle(color: Colors.grey),
                      // ),
                      //
                      //
                      // const SizedBox(height: 12),
                      //
                      // Text(
                      //   "Current: Mode=${configData?["Mode"] ?? "-"}  •  ReversePhase=${configData?["ReversePhaseEnable"] ?? "-"}",
                      //   style: const TextStyle(color: Colors.grey),
                      // ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 30),

// -------------------- BUTTON TYPE --------------------
              const Text("Button Type",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              SizedBox(height: 10),

              ToggleButtons(
                isSelected: [
                  buttonTypeSelected == "2",
                  buttonTypeSelected == "3",
                ],
                onPressed: (_countdowns["SetButtonType"] != null &&
                    _countdowns["SetButtonType"]! > 0)
                    ? null
                    : (index) async {
                  setState(() {
                    buttonTypeSelected = index == 0 ? "2" : "3";
                  });

                  await _sendCommandWithCountdown(
                      "SetButtonType", buttonTypeSelected!);
                },
                borderRadius: BorderRadius.circular(10),
                fillColor: softOrange,

                selectedColor: Colors.white,
                color: Colors.black87,
                constraints: const BoxConstraints(minHeight: 40, minWidth: 120),
                children: [
                  Builder(builder: (_) {
                    final sec = _countdowns["SetButtonType"];
                    final sel = buttonTypeSelected == "2";
                    final label =
                    (sel && sec != null && sec > 0) ? "${sec}s" : "2 Button";
                    return Text(label);
                  }),
                  Builder(builder: (_) {
                    final sec = _countdowns["SetButtonType"];
                    final sel = buttonTypeSelected == "3";
                    final label =
                    (sel && sec != null && sec > 0) ? "${sec}s" : "3 Button";
                    return Text(label);
                  }),
                ],
              ),

              const SizedBox(height: 12),
          
              // Voltage & Current two column block (small fields, fetched value shown below each)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    const Text("Voltage & Current Gains", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      // Voltage column
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text("Voltage (V)", style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          _phaseVoltageSmallField(phase: "R", controller: voltR, command: "SetGainVR", fetchedValue: fetchedVGR, isFloat: false),
                          _phaseVoltageSmallField(phase: "Y", controller: voltY, command: "SetGainVY", fetchedValue: fetchedVGY, isFloat: false),
                          _phaseVoltageSmallField(phase: "B", controller: voltB, command: "SetGainVB", fetchedValue: fetchedVGB, isFloat: false),
                        ]),
                      ),
                      const SizedBox(width: 12),
                      // Current column
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text("Current (A)", style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          _phaseSmallField(phase: "R", controller: currR, command: "SetGainIR", fetchedValue: fetchedIGR, isFloat: true),
                          _phaseSmallField(phase: "Y", controller: currY, command: "SetGainIY", fetchedValue: fetchedIGY, isFloat: true),
                          _phaseSmallField(phase: "B", controller: currB, command: "SetGainIB", fetchedValue: fetchedIGB, isFloat: true),
                        ]),
                      ),
                    ]),
                  ]),
                ),
              ),
          
              const SizedBox(height: 24),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))), Text(value)]),
    );
  }

  @override
  void dispose() {
    // dispose controllers
    voltR.dispose();
    voltY.dispose();
    voltB.dispose();
    currR.dispose();
    currY.dispose();
    currB.dispose();

    underV.dispose();
    overV.dispose();
    dryRun.dispose();
    overCurrent.dispose();
    maxTemp.dispose();
    curImb.dispose();
    autoDur.dispose();
    autoDelay.dispose();

    gainVR.dispose();
    gainVY.dispose();
    gainVB.dispose();
    gainIR.dispose();
    gainIY.dispose();
    gainIB.dispose();

    phasedownCtrl.dispose();

    // cancel timers
    for (final t in _timers.values) {
      t.cancel();
    }
    _timers.clear();
    _countdowns.clear();

    super.dispose();
  }
}
