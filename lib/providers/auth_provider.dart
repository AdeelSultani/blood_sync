import 'package:blood_sync/firebase_services/auth_services.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService services = AuthService();
  
  bool loading = false;
    Map<String, dynamic>? _userData;

  Map<String, dynamic>? get userData => _userData;

 Future<void> login(
    String email,
    String password,
    String role,
  ) async {

    loading = true;
    notifyListeners();

    try {

      final data = await services.login(
        email,
        password,
        role,
      );

    
      _userData = data;

      notifyListeners();

    } catch (e) {

      rethrow;

    } finally {

      loading = false;
      notifyListeners();

    }
  }




  Future<void> signupDonor({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String bloodGroup,
    DateTime? lastDonationDate,
    String? address,
    LatLng? location,
  }) async {
    loading = true;
    notifyListeners();

    try {
      await services.signupDonor(
        name: name,
        email: email,
        phone: phone,
        password: password,
        bloodGroup: bloodGroup,
        lastDonationDate: lastDonationDate,
        address: address,
        location: location,
      );
    } catch (e) {
      rethrow;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> signupPatient({
    required String name,
    required String email,
    required String phone,
    required String password,
    String? bloodGroup,
    String? medicalCondition,
    String? address,
    LatLng? location,
  }) async {
    loading = true;
    notifyListeners();

    try {
      await services.signupPatient(
        name: name,
        email: email,
        phone: phone,
        password: password,
        bloodGroup: bloodGroup,
        medicalCondition: medicalCondition,
        address: address,
        location: location,
      );
    } catch (e) {
      rethrow;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> signupHospital({
    required String hospitalName,
    required String email,
    required String phone,
    required String password,
    required String registrationNumber,
    String? address,
    LatLng? location,
  }) async {
    loading = true;
    notifyListeners();

    try {
      await services.signupHospital(
        hospitalName: hospitalName,
        email: email,
        phone: phone,
        password: password,
        registrationNumber: registrationNumber,
        address: address,
        location: location,
      );
    } catch (e) {
      rethrow;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    loading = true;
    notifyListeners();

    try {
      await services.logout();
    } catch (e) {
      rethrow;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  get currentUser => services.currentUser;
}
