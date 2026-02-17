// lib/models/pump_info.dart
class PumpInfo {


  final double pumpLatitude;
  final double pumpLongitude;
  final String? make;
  final int clientFId;
  final String imeiNumber;
  final String simNumber;
  final int deviceId;
  final int pumpFId;
  final String lastCommunicationAt;
  final String lastOperationAt;
  final bool pumpStatus;
  final double voltageR;
  final double voltageY;
  final double voltageB;
  final double currentR;
  final double currentY;
  final double currentB;
  final String lastEventTime;
  final int motorRunningMode;
  final String lastCommandResponse;
  final bool electricityAvailable;
  final bool temperatureEnable;
  final double temperature;
  final double latitude;
  final double longitude;
  final String? discharge;
  final String apn;
  final double horsePower;
  final double powerFactor;
  final int? deviceTypeFId;
  final int deviceFamilyTypeFId;
  final double? acVR;
  final double? acVY;
  final double? acVB;
  final double? acIR;
  final double? acIY;
  final double? acIB;
  final int batteryPercentage;
  final int signalStrengthPercentage;
  final bool dryRunFault;
  final bool overloadFault;
  final bool overVoltageFault;
  final bool underVoltageFault;
  final bool reversePhaseFault;
  final bool phaseDownFault;
  final bool overHeatFault;
  final String eventTriggeredBy;
  final String pumpName;
  final int unknownStatusDuration;
  final int onlineNowDuration;
  final int inactivePumpDuration;
  final String addedAt;
  final int villageFId;
  final String villageName;
  final int districtFId;
  final String districtName;
  final int stateFId;
  final String stateName;
  final String operatorName;
  final String operatorMobileNumber;
   String? firmwareVersion;
   String? hardwareVersion;
  final String? lastPumpOnFailedAt;
  final int rowNum;
  final String statusToShow;
  final String actualPumpStatus;
  final String electricityHealth;
   String? lastConfigDate;

  final int inActivePumpDuration;


  // Add these:
  bool? singlePhase;
  bool? twoButton;




  PumpInfo({
    required this.pumpLatitude,
    required this.pumpLongitude,
    required this.make,
    required this.clientFId,
    required this.imeiNumber,
    required this.simNumber,
    required this.deviceId,
    required this.pumpFId,
    required this.lastCommunicationAt,
    required this.lastOperationAt,
    required this.pumpStatus,
    required this.voltageR,
    required this.voltageY,
    required this.voltageB,
    required this.currentR,
    required this.currentY,
    required this.currentB,
    required this.lastEventTime,
    required this.motorRunningMode,
    required this.lastCommandResponse,
    required this.electricityAvailable,
    required this.temperatureEnable,
    required this.temperature,
    required this.latitude,
    required this.longitude,
    required this.discharge,
    required this.apn,
    required this.horsePower,
    required this.powerFactor,
    required this.deviceTypeFId,
    required this.deviceFamilyTypeFId,
    required this.acVR,
    required this.acVY,
    required this.acVB,
    required this.acIR,
    required this.acIY,
    required this.acIB,
    required this.batteryPercentage,
    required this.signalStrengthPercentage,
    required this.dryRunFault,
    required this.overloadFault,
    required this.overVoltageFault,
    required this.underVoltageFault,
    required this.reversePhaseFault,
    required this.phaseDownFault,
    required this.overHeatFault,
    required this.eventTriggeredBy,
    required this.pumpName,
    required this.unknownStatusDuration,
    required this.onlineNowDuration,
    required this.inactivePumpDuration,
    required this.addedAt,
    required this.villageFId,
    required this.villageName,
    required this.districtFId,
    required this.districtName,
    required this.stateFId,
    required this.stateName,
    required this.operatorName,
    required this.operatorMobileNumber,
    required this.firmwareVersion,
    required this.hardwareVersion,
    required this.lastPumpOnFailedAt,
    required this.rowNum,
    required this.statusToShow,
    required this.actualPumpStatus,
    required this.electricityHealth,
    required this.lastConfigDate,
    this.singlePhase,
    this.twoButton,
    required this.inActivePumpDuration

  });

  factory PumpInfo.fromJson(Map<String, dynamic> json) {
    return PumpInfo(
      pumpLatitude: (json["PumpLatitude"] ?? 0).toDouble(),
      pumpLongitude: (json["PumpLongitude"] ?? 0).toDouble(),
      make: json["Make"],
      clientFId: json["ClientFId"] ?? 0,

      // FIXED KEYS
      imeiNumber: json["ImeiNumber"]?.toString() ?? "",
      simNumber: json["SimNumber"]?.toString() ?? "",

      deviceId: json["DeviceId"] ?? 0,
      pumpFId: json["PumpFId"] ?? 0,
      lastCommunicationAt: json["LastCommunicationAt"] ?? "",
      lastOperationAt: json["LastOperationAt"] ?? "",
      pumpStatus: json["PumpStatus"] ?? false,

      // FIXED KEYS (Capital V)
      voltageR: (json["VoltageR"] ?? 0).toDouble(),
      voltageY: (json["VoltageY"] ?? 0).toDouble(),
      voltageB: (json["VoltageB"] ?? 0).toDouble(),

      currentR: (json["CurrentR"] ?? 0).toDouble(),
      currentY: (json["CurrentY"] ?? 0).toDouble(),
      currentB: (json["CurrentB"] ?? 0).toDouble(),

      lastEventTime: json["LastEventTime"] ?? "",
      motorRunningMode: json["MotorRunningMode"] ?? 0,

      // FIXED KEY
      lastCommandResponse: json["LastCommandResponse"]?.toString() ?? "",

      electricityAvailable: json["ElectricityAvailable"] ?? false,
      temperatureEnable: json["TemperatureEnable"] ?? false,
      temperature: (json["Temperature"] ?? 0).toDouble(),
      latitude: (json["Latitude"] ?? 0).toDouble(),
      longitude: (json["Longitude"] ?? 0).toDouble(),

      discharge: json["Discharge"]?.toString(),
      apn: json["Apn"]?.toString() ?? "",

      horsePower: (json["HorsePower"] ?? 0).toDouble(),
      powerFactor: (json["PowerFactor"] ?? 0).toDouble(),
      deviceTypeFId: json["DeviceTypeFId"],
      deviceFamilyTypeFId: json["DeviceFamilyTypeFId"] ?? 0,

      acVR: (json["AC_VR"] as num?)?.toDouble(),
      acVY: (json["AC_VY"] as num?)?.toDouble(),
      acVB: (json["AC_VB"] as num?)?.toDouble(),
      acIR: (json["AC_IR"] as num?)?.toDouble(),
      acIY: (json["AC_IY"] as num?)?.toDouble(),
      acIB: (json["AC_IB"] as num?)?.toDouble(),

      batteryPercentage: json["BatteryPercentage"] ?? 0,
      signalStrengthPercentage: json["SignalStrengthPercentage"] ?? 0,

      dryRunFault: json["DryRunFault"] ?? false,
      overloadFault: json["OverloadFault"] ?? false,
      overVoltageFault: json["OverVoltageFault"] ?? false,
      underVoltageFault: json["UnderVoltageFault"] ?? false,
      reversePhaseFault: json["ReversePhaseFault"] ?? false,
      phaseDownFault: json["PhaseDownFault"] ?? false,
      overHeatFault: json["OverHeatFault"] ?? false,

      // FIXED KEY
      eventTriggeredBy: json["EventTriggeredBy"]?.toString() ?? "",

      // FIXED KEY (API uses Pump)
      pumpName: json["Pump"]?.toString() ?? "",

      // FIXED INT HANDLING
      unknownStatusDuration: (json["UknownStatusDuration"] is int)
          ? json["UknownStatusDuration"]
          : int.tryParse(json["UknownStatusDuration"]?.toString() ?? "0") ?? 0,

      onlineNowDuration: (json["OnLineNowDuration"] is int)
          ? json["OnLineNowDuration"]
          : int.tryParse(json["OnLineNowDuration"]?.toString() ?? "0") ?? 0,

      inactivePumpDuration: (json["InActivePumpDuration"] is int)
          ? json["InActivePumpDuration"]
          : int.tryParse(json["InActivePumpDuration"]?.toString() ?? "0") ?? 0,

      addedAt: json["AddedAt"]?.toString() ?? "",

      villageFId: json["VillageFId"] ?? 0,
      villageName: json["VillageName"]?.toString() ?? "",

      districtFId: json["DistrictFId"] ?? 0,
      districtName: json["DistrictName"]?.toString() ?? "",

      stateFId: json["StateFId"] ?? 0,
      stateName: json["StateName"]?.toString() ?? "",

      operatorName: json["OperatorName"]?.toString() ?? "",
      operatorMobileNumber: json["OperatorMobileNumber"]?.toString() ?? "",

      firmwareVersion: json["FirmwareVersion"]?.toString(),
      hardwareVersion: json["HardwareVersion"]?.toString(),
      lastConfigDate: json["LastConfigDate"]?.toString(),

      lastPumpOnFailedAt: json["LastPumpOnFailedAt"],
      rowNum: json["RowNum"] ?? 0,
      statusToShow: json["StatusToShow"]?.toString() ?? "",
      actualPumpStatus: json["ActualPumpStatus"]?.toString() ?? "",
      electricityHealth: json["ElectricityHealth"]?.toString() ?? "",

      singlePhase: json["SinglePhase"],
      twoButton: json["TwoButton"],

      inActivePumpDuration: json["InActivePumpDuration"] ?? 0,

    );
  }
}

extension PumpComputed on PumpInfo {
  String get pumpStatusText {
    if (actualPumpStatus.isNotEmpty) return actualPumpStatus;
    return pumpStatus ? "ON" : "OFF";
  }

  String get healthStatus {
    if (!electricityAvailable) return "No Electricity";

    if (dryRunFault ||
        overloadFault ||
        overVoltageFault ||
        underVoltageFault ||
        reversePhaseFault ||
        phaseDownFault ||
        overHeatFault) {
      return "UnHealthy";
    }

    return "Healthy";
  }

  String get faultText {
    List<String> faults = [];
    if (dryRunFault) faults.add("Dry Run");
    if (overloadFault) faults.add("Overload");
    if (overVoltageFault) faults.add("OverVoltage");
    if (underVoltageFault) faults.add("UnderVoltage");
    if (reversePhaseFault) faults.add("Reverse Phase");
    if (phaseDownFault) faults.add("Phase Down");
    if (overHeatFault) faults.add("OverHeat");

    return faults.isEmpty ? "None" : faults.join(", ");
  }
}

