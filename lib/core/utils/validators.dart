/// Form validators. Each returns an error message, or null when valid.
class Validators {
  Validators._();

  static String? required(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }

  static String? name(String? value) {
    final error = required(value, field: 'Name');
    if (error != null) return error;
    if (value!.trim().length < 2) return 'Enter a valid name';
    if (!RegExp(r"^[a-zA-Zऀ-ॿ .'-]+$").hasMatch(value.trim())) {
      return 'Name can contain letters only';
    }
    return null;
  }

  /// Indian mobile number: 10 digits starting with 6-9 (optional +91 / 0 prefix).
  static String? mobile(String? value) {
    final error = required(value, field: 'Mobile number');
    if (error != null) return error;
    var digits = value!.replaceAll(RegExp(r'[\s-]'), '');
    if (digits.startsWith('+91')) digits = digits.substring(3);
    if (digits.length == 11 && digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(digits)) {
      return 'Enter a valid 10-digit mobile number';
    }
    return null;
  }

  static String? city(String? value) {
    final error = required(value, field: 'City');
    if (error != null) return error;
    if (value!.trim().length < 2) return 'Enter a valid city';
    return null;
  }

  static String? message(String? value, {int minLength = 10}) {
    final error = required(value, field: 'Message');
    if (error != null) return error;
    if (value!.trim().length < minLength) {
      return 'Please write at least $minLength characters';
    }
    return null;
  }

  static String? optionalEmail(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$').hasMatch(value.trim())) {
      return 'Enter a valid email';
    }
    return null;
  }

  /// 6-digit Indian PIN code (first digit 1-9).
  static String? pincode(String? value) {
    final error = required(value, field: 'PIN code');
    if (error != null) return error;
    if (!RegExp(r'^[1-9]\d{5}$').hasMatch(value!.trim())) {
      return 'Enter a valid 6-digit PIN code';
    }
    return null;
  }

  /// Generic required text with a minimum length.
  static String? minLength(
    String? value,
    int min, {
    String field = 'This field',
  }) {
    final error = required(value, field: field);
    if (error != null) return error;
    if (value!.trim().length < min) {
      return '$field should be at least $min characters';
    }
    return null;
  }

  /// Positive amount (price). Accepts decimals.
  static String? amount(
    String? value, {
    String field = 'Price',
    bool requiredField = true,
  }) {
    if (value == null || value.trim().isEmpty) {
      return requiredField ? '$field is required' : null;
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed <= 0) {
      return 'Enter a valid ${field.toLowerCase()}';
    }
    return null;
  }
}
