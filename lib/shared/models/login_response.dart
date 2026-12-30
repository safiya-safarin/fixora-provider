class LoginResponse {
  final bool success;
  final String message;
  final String? token;
  final Map<String, dynamic>? user;
  final String? accountType;
  final String? requesterPropertyType;

  LoginResponse({
    required this.success,
    required this.message,
    this.token,
    this.user,
    this.accountType,
    this.requesterPropertyType,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    String? pickToken(Map<String, dynamic>? map) {
      if (map == null) return null;
      final candidate = map['token'] ?? map['accessToken'];
      if (candidate is String && candidate.trim().isNotEmpty) {
        return candidate.trim();
      }
      return null;
    }

    final Map<String, dynamic>? dataMap = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : null;
    final Map<String, dynamic>? accountMap =
        json['account'] is Map<String, dynamic>
            ? json['account'] as Map<String, dynamic>
            : (dataMap?['account'] is Map<String, dynamic>
                ? dataMap!['account'] as Map<String, dynamic>
                : null);
    final Map<String, dynamic>? userMap = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : (dataMap?['user'] is Map<String, dynamic>
            ? dataMap!['user'] as Map<String, dynamic>
            : null);
    final Map<String, dynamic>? companyMap =
        json['company'] is Map<String, dynamic>
            ? json['company'] as Map<String, dynamic>
            : (dataMap?['company'] is Map<String, dynamic>
                ? dataMap!['company'] as Map<String, dynamic>
                : null);
    final Map<String, dynamic>? providerMap =
        json['provider'] is Map<String, dynamic>
            ? json['provider'] as Map<String, dynamic>
            : (dataMap?['provider'] is Map<String, dynamic>
                ? dataMap!['provider'] as Map<String, dynamic>
                : null);

    final Map<String, dynamic>? userData =
        accountMap ?? userMap ?? companyMap ?? providerMap ?? dataMap;

    final String? resolvedToken = pickToken(json) ??
        pickToken(dataMap) ??
        pickToken(accountMap) ??
        pickToken(userMap) ??
        pickToken(companyMap) ??
        pickToken(providerMap);

    final String? resolvedAccountType = (userData?['accountType'] ??
        userData?['type'] ??
        json['accountType'] ??
        json['type'] ??
        dataMap?['accountType']) as String?;

    final String? resolvedPropertyType = (userData?['requesterPropertyType'] ??
        userData?['propertyType'] ??
        json['requesterPropertyType'] ??
        json['propertyType']) as String?;

    return LoginResponse(
      success: json['success'] == true ||
          json['status'] == 200 ||
          resolvedToken != null,
      message: (json['message'] as String?) ?? '',
      token: resolvedToken,
      user: userData,
      accountType: resolvedAccountType,
      requesterPropertyType: resolvedPropertyType,
    );
  }

  LoginResponse copyWith({
    bool? success,
    String? message,
    String? token,
    Map<String, dynamic>? user,
    String? accountType,
    String? requesterPropertyType,
  }) {
    return LoginResponse(
      success: success ?? this.success,
      message: message ?? this.message,
      token: token ?? this.token,
      user: user ?? this.user,
      accountType: accountType ?? this.accountType,
      requesterPropertyType:
          requesterPropertyType ?? this.requesterPropertyType,
    );
  }

  /// Returns true if this account is a Home / Domestic account
  bool get isHomeAccount {
    final a = accountType?.trim().toLowerCase();
    final p = requesterPropertyType?.trim().toLowerCase();
    return a == 'home' || a == 'domestic' || p == 'home' || p == 'domestic';
  }

  /// Returns true if this account is a Commercial / Business account
  bool get isCommercialAccount {
    if (isHomeAccount) return false;
    final a = accountType?.trim().toLowerCase();
    final p = requesterPropertyType?.trim().toLowerCase();
    if (a == 'commercial' ||
        a == 'business' ||
        a == 'company' ||
        p == 'commercial' ||
        p == 'business') {
      return true;
    }
    // Only infer from businessCategory or explicit commercial indicators
    if (user != null &&
        user!['businessCategory'] != null &&
        user!['businessCategory'].toString().trim().isNotEmpty) {
      return true;
    }
    // If accountType is explicitly not home/domestic
    if (a != null &&
        a.isNotEmpty &&
        a != 'home' &&
        a != 'domestic' &&
        a != 'servicerequester') {
      return true;
    }
    return false;
  }
}
