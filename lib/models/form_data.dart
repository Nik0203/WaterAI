class FormData {
  // General Information
  String installDate = '';
  String state = '';
  String district = '';
  String block = '';
  String village = '';
  String farmerName = '';
  String fatherName = '';
  String mobile = '';
  String address = '';
  String gps = '';
  String? caste;
  String landArea = '';
  String? landType;
  String landSize = '';
  String? landWith;
  String numPumpHouses = '';
  String demoFeeder = '';
  String feederName = '';
  String? landUnit;

  String password;          // NEW FIELD
  String landAreaSquareGaj; // NEW FIELD

  bool? existingAutomationPanel;
  bool? existingCapacitorAvailable;

  String feederId;          // NEW FIELD (from GetFeeders API)
  double latitude = 0.0;
  double longitude = 0.0;
  double landAreaSqGaj = 0.0;
  // Device details
  String imei = '';
  String deviceName = '';
  String simMsisdn = '';
  String firmware = '';
  String? simOperator;
  String? deviceStatus;

  // Pump details
  String? pumpType;
  String pumpHp = '';
  String yearInstalled = '';
  String? existingAutomation;

  String? buttonType = '2 Button';

  // Add these new fields for Electrical Details
  String? earthing; // Add this field
  String? newCapSize = ''; // Add this field



  int? capacitorSize;

  int? year;



  // Electrical details
  String? motorPhase;
  String? starterType;
  String? powerSource;
  String rVoltage = '';
  String yVoltage = '';
  String bVoltage = '';
  String rCurrent = '';
  String yCurrent = '';
  String bCurrent = '';
  String oldPf = '';
  String? existingCapacitor;
  String capSize = '';
  String newPf = '';
  String pfImprovement = '';

  // Agricultural details
  String primaryCrops = '';
  String seasonalYield = '';
  String? irrigationType;
  String remarks = '';
  String? waterSource;



  // Discharge Measurement (Before Capacitor)
  String dischargeToolBefore = 'L Stick'; // L Stick or UFM
  String dischargeBefore = '';
  String unitsBefore = 'Inches';
  String horizontalDistanceBefore = '';
  String verticalDistanceBefore = '';
  String pipeDiameterBefore = '';
  String partialDistanceBefore = '';
  List<String> lStickPhotosBefore = [];

  // Discharge Measurement (After Capacitor)
  String dischargeToolAfter = 'L Stick'; // L Stick or UFM
  String dischargeAfter = '';
  String unitsAfter = 'Inches';
  String horizontalDistanceAfter = '';
  String verticalDistanceAfter = '';
  String pipeDiameterAfter = '';
  String partialDistanceAfter = '';
  List<String> lStickPhotosAfter = [];

  // UFM Measurements
  String ufmOD = '';
  String ufmID = '';
  String ufmWT = '';
  List<String> ufmPhotos = [];

  // Flow Meter
  String? flowMeterAvailable;
  List<String> flowMeterPhotos = [];

  // App Login Details
  String farmerMobile = '';
  String tempPassword = '';

  // Installation Work Done
  String? deviceMounted;
  String? wiringConnected;
  String? antennaMounted;
  String? simInserted;
  String? appLoginTested;
  String? faultProtectionTested;
  String? trainingGiven;
  List<String> installationPhotos = [];

  // Farmer Confirmation
  String farmerSignature = '';
  String farmerFeedback = '';

  // Technician Details
  String technicianName = '';
  String technicianContact = '';
  String teamNumber = '';
  String supervisorName = '';
  String technicianSignature = '';



  // Technician name
  String supportiveTechnicianName = "";

  int? deviceId;

  String? coTechnician1;
  String? coTechnician2;



  // Checklist boolean values
  bool simActivated = false;
  bool antennaConnected = false;
  bool wiringCorrect = false;
  bool theftSensor = false;
  bool relayWorking = false;
  bool batteryOn = false;
  bool pfCheck = false;
  bool dischargeVerified = false;
  bool remoteWorking = false;
  bool geoPhotosCaptured = false;
  bool reportingSubmitted = false;

  String? totalFarmerPumps;


  // Constructor
  FormData({
    this.password = '',
    this.gps = '',

    this.landArea = '',
    this.landUnit = '',
    this.landAreaSquareGaj = '',
    this.feederId = '',
  });

  Map<String, dynamic> toJson() {
    return {
      // General Information
      'installDate': installDate,
      'state': state,
      'district': district,
      'block': block,
      'village': village,
      'farmerName': farmerName,
      'fatherName': fatherName,
      'mobile': mobile,
      'address': address,
      'gps': gps,
      'caste': caste,
      'landArea': landArea,
      'landType': landType,
      'landSize': landSize,
      'landWith': landWith,
      'numPumpHouses': numPumpHouses,
      'demoFeeder': demoFeeder,
      'feederName': feederName,
      'landUnit': landUnit,

      // Device details
      'imei': imei,
      'deviceName': deviceName,
      'simMsisdn': simMsisdn,
      'firmware': firmware,
      'simOperator': simOperator,
      'deviceStatus': deviceStatus,

      // Pump details
      'pumpType': pumpType,
      'pumpHp': pumpHp,
      'yearInstalled': yearInstalled,

      // Electrical details
      'motorPhase': motorPhase,
      'starterType': starterType,
      'powerSource': powerSource,
      'rVoltage': rVoltage,
      'yVoltage': yVoltage,
      'bVoltage': bVoltage,
      'rCurrent': rCurrent,
      'yCurrent': yCurrent,
      'bCurrent': bCurrent,
      'oldPf': oldPf,
      'existingCapacitor': existingCapacitor,
      'capSize': capSize,
      'newPf': newPf,
      'pfImprovement': pfImprovement,
      'earthing': earthing,
      'newCapSize': newCapSize,

      // Agricultural details
      'primaryCrops': primaryCrops,
      'seasonalYield': seasonalYield,
      'irrigationType': irrigationType,
      'remarks': remarks,
      'waterSource': waterSource,


      // Discharge Measurement
      'dischargeToolBefore': dischargeToolBefore,
      'dischargeBefore': dischargeBefore,
      'unitsBefore': unitsBefore,
      'horizontalDistanceBefore': horizontalDistanceBefore,
      'verticalDistanceBefore': verticalDistanceBefore,
      'pipeDiameterBefore': pipeDiameterBefore,
      'partialDistanceBefore': partialDistanceBefore,
      'lStickPhotosBefore': lStickPhotosBefore,

      'dischargeToolAfter': dischargeToolAfter,
      'dischargeAfter': dischargeAfter,
      'unitsAfter': unitsAfter,
      'horizontalDistanceAfter': horizontalDistanceAfter,
      'verticalDistanceAfter': verticalDistanceAfter,
      'pipeDiameterAfter': pipeDiameterAfter,
      'partialDistanceAfter': partialDistanceAfter,
      'lStickPhotosAfter': lStickPhotosAfter,

      'ufmOD': ufmOD,
      'ufmID': ufmID,
      'ufmWT': ufmWT,
      'ufmPhotos': ufmPhotos,

      'flowMeterAvailable': flowMeterAvailable,
      'flowMeterPhotos': flowMeterPhotos,

      // App Login
      'farmerMobile': farmerMobile,
      'tempPassword': tempPassword,

      // Installation Work
      'deviceMounted': deviceMounted,
      'wiringConnected': wiringConnected,
      'antennaMounted': antennaMounted,
      'simInserted': simInserted,
      'appLoginTested': appLoginTested,
      'faultProtectionTested': faultProtectionTested,
      'trainingGiven': trainingGiven,
      'installationPhotos': installationPhotos,

      // Farmer Confirmation
      'farmerSignature': farmerSignature,
      'farmerFeedback': farmerFeedback,

      // Technician Details
      'technicianName': technicianName,
      'technicianContact': technicianContact,
      'teamNumber': teamNumber,
      'supervisorName': supervisorName,
      'technicianSignature': technicianSignature,

      'coTechnician1': coTechnician1,
      'coTechnician2': coTechnician2,

      'totalFarmerPumps': totalFarmerPumps,


    };
  }

  static FormData fromJson(Map<String, dynamic> json) {
    final data = FormData();

    // General Information
    data.installDate = json['installDate'] ?? '';
    data.state = json['state'] ?? 'Punjab';
    data.district = json['district'] ?? '';
    data.block = json['block'] ?? '';
    data.village = json['village'] ?? '';
    data.farmerName = json['farmerName'] ?? '';
    data.fatherName = json['fatherName'] ?? '';
    data.mobile = json['mobile'] ?? '';
    data.address = json['address'] ?? '';
    data.gps = json['gps'] ?? '';
    data.caste = json['caste'];
    data.landArea = json['landArea'] ?? '';
    data.landType = json['landType'];
    data.landSize = json['landSize'] ?? '';
    data.landWith = json['landWith'];
    data.numPumpHouses = json['numPumpHouses'] ?? '';
    data.demoFeeder = json['demoFeeder'] ?? '';
    data.feederName = json['feederName'] ?? '';
    data.landUnit = json['landUnit'];


    // Device details
    data.imei = json['imei'] ?? '';
    data.deviceName = json['deviceName'] ?? '';
    data.simMsisdn = json['simMsisdn'] ?? '';
    data.firmware = json['firmware'] ?? '';
    data.simOperator = json['simOperator'];
    data.deviceStatus = json['deviceStatus'];

    // Pump details
    data.pumpType = json['pumpType'];
    data.pumpHp = json['pumpHp'] ?? '';
    data.yearInstalled = json['yearInstalled'] ?? '';

    // Electrical details
    data.motorPhase = json['motorPhase'];
    data.starterType = json['starterType'];
    data.powerSource = json['powerSource'];
    data.rVoltage = json['rVoltage'] ?? '';
    data.yVoltage = json['yVoltage'] ?? '';
    data.bVoltage = json['bVoltage'] ?? '';
    data.rCurrent = json['rCurrent'] ?? '';
    data.yCurrent = json['yCurrent'] ?? '';
    data.bCurrent = json['bCurrent'] ?? '';
    data.oldPf = json['oldPf'] ?? '';
    data.existingCapacitor = json['existingCapacitor'];
    data.capSize = json['capSize'] ?? '';
    data.newPf = json['newPf'] ?? '';
    data.pfImprovement = json['pfImprovement'] ?? '';

    data.earthing = json['earthing'];
    data.newCapSize = json['newCapSize'] ?? '';

    // Agricultural details
    data.primaryCrops = json['primaryCrops'] ?? '';
    data.seasonalYield = json['seasonalYield'] ?? '';
    data.irrigationType = json['irrigationType'];
    data.remarks = json['remarks'] ?? '';
    data.waterSource = json['waterSource'];


    // Discharge Measurement
    data.dischargeToolBefore = json['dischargeToolBefore'] ?? 'L Stick';
    data.dischargeBefore = json['dischargeBefore'] ?? '';
    data.unitsBefore = json['unitsBefore'] ?? 'Inches';
    data.horizontalDistanceBefore = json['horizontalDistanceBefore'] ?? '';
    data.verticalDistanceBefore = json['verticalDistanceBefore'] ?? '';
    data.pipeDiameterBefore = json['pipeDiameterBefore'] ?? '';
    data.partialDistanceBefore = json['partialDistanceBefore'] ?? '';
    data.lStickPhotosBefore = List<String>.from(json['lStickPhotosBefore'] ?? []);

    data.dischargeToolAfter = json['dischargeToolAfter'] ?? 'L Stick';
    data.dischargeAfter = json['dischargeAfter'] ?? '';
    data.unitsAfter = json['unitsAfter'] ?? 'Inches';
    data.horizontalDistanceAfter = json['horizontalDistanceAfter'] ?? '';
    data.verticalDistanceAfter = json['verticalDistanceAfter'] ?? '';
    data.pipeDiameterAfter = json['pipeDiameterAfter'] ?? '';
    data.partialDistanceAfter = json['partialDistanceAfter'] ?? '';
    data.lStickPhotosAfter = List<String>.from(json['lStickPhotosAfter'] ?? []);

    data.ufmOD = json['ufmOD'] ?? '';
    data.ufmID = json['ufmID'] ?? '';
    data.ufmWT = json['ufmWT'] ?? '';
    data.ufmPhotos = List<String>.from(json['ufmPhotos'] ?? []);

    data.flowMeterAvailable = json['flowMeterAvailable'];
    data.flowMeterPhotos = List<String>.from(json['flowMeterPhotos'] ?? []);

    // App Login
    data.farmerMobile = json['farmerMobile'] ?? '';
    data.tempPassword = json['tempPassword'] ?? '';

    // Installation Work
    data.deviceMounted = json['deviceMounted'];
    data.wiringConnected = json['wiringConnected'];
    data.antennaMounted = json['antennaMounted'];
    data.simInserted = json['simInserted'];
    data.appLoginTested = json['appLoginTested'];
    data.faultProtectionTested = json['faultProtectionTested'];
    data.trainingGiven = json['trainingGiven'];
    data.installationPhotos = List<String>.from(json['installationPhotos'] ?? []);

    // Farmer Confirmation
    data.farmerSignature = json['farmerSignature'] ?? '';
    data.farmerFeedback = json['farmerFeedback'] ?? '';

    // Technician Details
    data.technicianName = json['technicianName'] ?? '';
    data.technicianContact = json['technicianContact'] ?? '';
    data.teamNumber = json['teamNumber'] ?? '';
    data.supervisorName = json['supervisorName'] ?? '';
    data.technicianSignature = json['technicianSignature'] ?? '';

    data.coTechnician1 = json['coTechnician1'];
    data.coTechnician2 = json['coTechnician2'];

    data.totalFarmerPumps = json['totalFarmerPumps'];



    return data;


  }
}