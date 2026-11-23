class ProviderSignupRequest {
  final String companyName;
  final String companyEmail;
  final String phone;
  final String password;
  final String? address;
  final double? latitude;
  final double? longitude;
  final List<String> serviceCategories;

  ProviderSignupRequest({
    required this.companyName,
    required this.companyEmail,
    required this.phone,
    required this.password,
    this.address,
    this.latitude,
    this.longitude,
    required this.serviceCategories,
  });

  Map<String, dynamic> toJson() {
    return {
      'companyName': companyName,
      'email': companyEmail.trim().toLowerCase(),
      'phone': phone,
      'password': password,
      if (address != null) 'address': address,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      'serviceCategories': serviceCategories,
    };
  }
}
