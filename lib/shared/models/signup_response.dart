class SignupResponse {
  final bool success;
  final String message;
  final String? token;
  final Map<String, dynamic>? company;
  final String? requesterPropertyType;

  SignupResponse({
    required this.success,
    required this.message,
    this.token,
    this.company,
    this.requesterPropertyType,
  });

  factory SignupResponse.fromJson(Map<String, dynamic> json) {
    String? pickToken(Map<String, dynamic>? map) {
      if (map == null) return null;
      final candidate = map['token'] ?? map['accessToken'];
      if (candidate is String && candidate.trim().isNotEmpty) {
        return candidate.trim();
      }
      return null;
    }

    final dataMap = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : null;
    final accountMap = json['account'] is Map<String, dynamic>
        ? json['account'] as Map<String, dynamic>
        : (dataMap?['account'] is Map<String, dynamic>
            ? dataMap!['account'] as Map<String, dynamic>
            : null);
    final companyData = json['company'] is Map<String, dynamic>
        ? json['company'] as Map<String, dynamic>
        : (json['provider'] is Map<String, dynamic>
            ? json['provider'] as Map<String, dynamic>
            : (dataMap?['company'] is Map<String, dynamic>
                ? dataMap!['company'] as Map<String, dynamic>
                : (dataMap?['provider'] is Map<String, dynamic>
                    ? dataMap!['provider'] as Map<String, dynamic>
                    : dataMap)));

    final resolvedToken = pickToken(json) ??
        pickToken(dataMap) ??
        pickToken(accountMap) ??
        pickToken(companyData);

    final propertyType = companyData?['requesterPropertyType'] as String? ??
        json['requesterPropertyType'] as String?;

    return SignupResponse(
      success: json['success'] == true ||
          json['status'] == 201 ||
          json['status'] == 200 ||
          resolvedToken != null,
      message: (json['message'] as String?) ?? 'Signup successful',
      token: resolvedToken,
      company: companyData,
      requesterPropertyType: propertyType,
    );
  }
}
