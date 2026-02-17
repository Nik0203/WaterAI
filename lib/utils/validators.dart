class FieldValidators {
  static String? validateMobile(String? v) {
    if (v == null || v.isEmpty) return "Required";
    if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(v)) return "Enter valid 10-digit number";
    return null;
  }

  static String? validateIMEI(String? v) {
    if (v == null || v.isEmpty) return "Required";
    if (!RegExp(r'^[0-9]{15}$').hasMatch(v)) return "IMEI must be 15 digits";
    return null;
  }
}
