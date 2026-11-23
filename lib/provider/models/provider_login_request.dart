class ProviderLoginRequest {
  final String companyEmail;
  final String password;

  ProviderLoginRequest({
    required this.companyEmail,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': companyEmail.trim().toLowerCase(),
      'password': password,
    };
  }
}
