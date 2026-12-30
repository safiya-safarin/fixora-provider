import 'dart:math';

class ProviderSignupRequest {
  static const String defaultFallbackPhone = '+447700900000';
  static const String defaultFallbackAddress = 'Address pending update';
  static const double defaultFallbackLatitude = 0.0;
  static const double defaultFallbackLongitude = 0.0;
  static const List<String> defaultFallbackServiceCategories = ['Plumbing'];

  static int _fallbackPhoneSequence = 0;
  static final Random _random = Random();

  final String companyName;
  final String companyEmail;
  final String phone;
  final String password;
  final String confirmPassword;
  final bool termsAccepted;
  final String? address;
  final double? latitude;
  final double? longitude;
  final List<String> serviceCategories;
  late final String _resolvedFallbackPhone = generateFallbackPhone();

  ProviderSignupRequest({
    this.companyName = '',
    required this.companyEmail,
    this.phone = '',
    required this.password,
    String? confirmPassword,
    this.termsAccepted = true,
    this.address,
    this.latitude,
    this.longitude,
    this.serviceCategories = const [],
  }) : confirmPassword = confirmPassword ?? password;

  /// Generates a unique valid-format UK mobile fallback phone (`+447XXXXXXXXX`)
  /// per signup attempt when the 3-field signup screen does not collect one.
  static String generateFallbackPhone() {
    _fallbackPhoneSequence = (_fallbackPhoneSequence + 1) % 1000;
    final micros = DateTime.now().microsecondsSinceEpoch % 10000;
    final rand = _random.nextInt(100);
    final suffix =
        '${micros.toString().padLeft(4, '0')}'
        '${_fallbackPhoneSequence.toString().padLeft(3, '0')}'
        '${rand.toString().padLeft(2, '0')}';
    return '+447$suffix';
  }

  static String deriveCompanyName({
    required String companyName,
    required String email,
  }) {
    final trimmed = companyName.trim();
    if (trimmed.isNotEmpty) return trimmed;
    final prefix = email.trim().split('@').first.trim();
    return prefix.isNotEmpty ? prefix : 'MasonBees Provider';
  }

  Map<String, dynamic> toJson() {
    final normalizedEmail = companyEmail.trim().toLowerCase();
    final resolvedCompanyName = deriveCompanyName(
      companyName: companyName,
      email: normalizedEmail,
    );
    final resolvedPhone = phone.trim().isNotEmpty
        ? phone.trim()
        : _resolvedFallbackPhone;
    final resolvedAddress = (address != null && address!.trim().isNotEmpty)
        ? address!.trim()
        : defaultFallbackAddress;
    final resolvedLatitude = latitude ?? defaultFallbackLatitude;
    final resolvedLongitude = longitude ?? defaultFallbackLongitude;
    final resolvedCategories = serviceCategories.isNotEmpty
        ? serviceCategories
        : defaultFallbackServiceCategories;

    return {
      'companyName': resolvedCompanyName,
      'phone': resolvedPhone,
      'email': normalizedEmail,
      'password': password,
      'confirmPassword': confirmPassword,
      'termsAccepted': termsAccepted,
      'address': resolvedAddress,
      'latitude': resolvedLatitude,
      'longitude': resolvedLongitude,
      'serviceCategories': resolvedCategories,
    };
  }
}
