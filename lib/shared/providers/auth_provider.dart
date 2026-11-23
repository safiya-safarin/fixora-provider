import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../api/api_exception.dart';
import '../../provider/models/provider_signup_request.dart';
import '../../provider/models/provider_login_request.dart';
import '../models/login_response.dart';
import '../models/signup_response.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../repositories/auth_repository.dart';
import '../repositories/notification_repository.dart';
import '../utils/shared_preferences_helper.dart';

class AuthProvider with ChangeNotifier {
  final AuthRepository _authRepository;
  final NotificationRepository _notificationRepository;

  AuthProvider(this._authRepository, this._notificationRepository);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  SignupResponse? _lastSignupResponse;
  SignupResponse? get lastSignupResponse => _lastSignupResponse;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  Future<bool> loginWithGoogle({bool isProvider = false}) async {
    _setLoading(true);
    _setError(null);

    try {
      final userCredential = await _authRepository.googleLogin();
      if (userCredential != null && userCredential.user != null) {
        final user = userCredential.user!;
        await SharedPreferencesHelper.saveGoogleSession(
          uid: user.uid,
          name: user.displayName ?? 'Google User',
          email: user.email ?? '',
          photo: user.photoURL,
        );
        await SharedPreferencesHelper.saveUserRole(
          isProvider ? 'provider' : 'requester',
        );
        if (isProvider) {
          await SharedPreferencesHelper.saveAccountType('Provider');
        }

        await _registerFcmToken();

        _setLoading(false);
        return true;
      } else {
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    await _notificationRepository.unregisterFcmToken();
    await _authRepository.googleLogout();
    await SharedPreferencesHelper.removeToken();
  }

  Future<void> _registerFcmToken() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await _notificationRepository.registerFcmToken(token);
      }
    } catch (e) {
      debugPrint('AuthProvider: Failed to register FCM token after login: $e');
    }
  }

  Future<bool> login(
    String email,
    String password, {
    bool isProvider = true,
    bool isHome = false,
  }) async {
    _setLoading(true);
    _setError(null);
    await SharedPreferencesHelper.removeToken();

    final trimmedEmail = email.trim();
    final normalizedEmail = trimmedEmail.toLowerCase();

    try {
      final request = ProviderLoginRequest(companyEmail: normalizedEmail, password: password);

      LoginResponse response;
      try {
        response = await _authRepository.login(
          request,
          isProvider: isProvider,
        );
      } on ApiException catch (e) {
        // Fallback: If lowercase lookup fails with 401 and user entered mixed-case email,
        // retry with exact trimmed casing to support legacy non-normalized backend records
        if (e.statusCode == 401 && trimmedEmail != normalizedEmail) {
          final fallbackRequest = ProviderLoginRequest(companyEmail: trimmedEmail, password: password);
          response = await _authRepository.login(
            fallbackRequest,
            isProvider: isProvider,
          );
        } else {
          rethrow;
        }
      }

      if (response.success && response.token != null) {
        // Fallback resolution if accountType is still unresolved
        if (!isProvider &&
            (response.accountType == null || response.accountType!.isEmpty)) {
          final verifiedType = await _authRepository.resolveAccountType(
            response.token!,
          );
          if (verifiedType != null) {
            final updatedUser = Map<String, dynamic>.from(response.user ?? {});
            updatedUser['accountType'] = verifiedType;
            if (verifiedType == 'Home') {
              updatedUser['requesterPropertyType'] = 'Domestic';
            } else if (verifiedType == 'Commercial') {
              updatedUser['requesterPropertyType'] = 'Commercial';
            }
            response = response.copyWith(
              accountType: verifiedType,
              requesterPropertyType: verifiedType == 'Home'
                  ? 'Domestic'
                  : (verifiedType == 'Commercial'
                        ? 'Commercial'
                        : response.requesterPropertyType),
              user: updatedUser,
            );
          }
        }

        // Both Domestic and Commercial Requesters use the shared LoginScreen.
        // Account type ('Home' vs 'Commercial') is automatically detected and stored below.

        await SharedPreferencesHelper.saveToken(response.token!);
        if (response.user != null) {
          await SharedPreferencesHelper.saveUserInfo(jsonEncode(response.user));
          final name =
              (response.user!['fullName'] ?? response.user!['companyName'])
                  as String?;
          final userEmail = response.user!['email'] as String?;
          if (name != null && name.isNotEmpty) {
            await SharedPreferencesHelper.saveUserName(name);
          }
          if (userEmail != null && userEmail.isNotEmpty) {
            await SharedPreferencesHelper.saveUserEmail(userEmail);
          }
        }
        await SharedPreferencesHelper.saveUserRole(
          isProvider ? 'provider' : 'requester',
        );
        await SharedPreferencesHelper.saveAccountType(
          isProvider
              ? 'Provider'
              : (response.isHomeAccount ? 'Home' : 'Commercial'),
        );

        await _registerFcmToken();

        _setLoading(false);
        return true;
      } else {
        _setError(
          response.message.isNotEmpty
              ? response.message
              : 'Login failed without a specific reason.',
        );
        _setLoading(false);
        return false;
      }
    } on ApiException catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('An unexpected error occurred during login.');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> signup({
    required String name,
    required String phone,
    required String email,
    required String password,
    String? address,
    double? latitude,
    double? longitude,
    String? category,
    List<String>? categories,
    String? onboardingId,
    bool isProvider = true,
    String? role,
    String? propertyType,
    String? companyName,
    bool? landlordPermissionConfirmed,
    bool? shareDigitalEstimateWithLandlord,
    String? landlordEmail,
  }) async {
    _setLoading(true);
    _setError(null);

    final normalizedEmail = email.trim().toLowerCase();

    try {
      final request = ProviderSignupRequest(
        companyName: name,
        companyEmail: normalizedEmail,
        phone: phone,
        password: password,
        address: address,
        latitude: latitude,
        longitude: longitude,
        serviceCategories: categories ?? [],
      );
      final response = await _authRepository.signup(
        request,
        isProvider: isProvider,
      );

      _lastSignupResponse = response;

      if (response.success) {
        if (response.token != null && response.token!.isNotEmpty) {
          await SharedPreferencesHelper.saveToken(response.token!);
          if (response.company != null) {
            await SharedPreferencesHelper.saveUserInfo(
              jsonEncode(response.company),
            );
          }
          await SharedPreferencesHelper.saveUserRole(
            isProvider ? 'provider' : 'requester',
          );
          await SharedPreferencesHelper.saveAccountType(
            isProvider
                ? 'Provider'
                : ((role == 'Domestic' || role == 'Home')
                    ? 'Home'
                    : 'Commercial'),
          );
        }
        _setLoading(false);
        return true;
      } else {
        _setError(
          response.message.isNotEmpty ? response.message : 'Signup failed.',
        );
        _setLoading(false);
        return false;
      }
    } on ApiException catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('An unexpected error occurred during signup.');
      _setLoading(false);
      return false;
    }
  }

}
