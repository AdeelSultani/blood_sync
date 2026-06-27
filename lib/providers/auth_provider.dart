import 'package:blood_sync/firebase_services/auth_services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService services = AuthService();

  bool loading = false;

  // ================= LOGIN =================

  Future<void> login(String email, String password, String role) async {
    loading = true;
    notifyListeners();

    try {
      await services.login(email, password, role);
    } catch (e) {
      rethrow;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // ================= SIGNUP DONOR =================

  Future<void> signupDonor({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String bloodGroup,
    DateTime? lastDonationDate,
    String? address,
    GeoPoint? location,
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

  // ================= SIGNUP PATIENT =================

  Future<void> signupPatient({
    required String name,
    required String email,
    required String phone,
    required String password,
    String? bloodGroup,
    String? medicalCondition,
    String? address,
    GeoPoint? location,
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

  // ================= SIGNUP HOSPITAL =================

  Future<void> signupHospital({
    required String hospitalName,
    required String email,
    required String phone,
    required String password,
    required String registrationNumber,
    String? address,
    GeoPoint? location,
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

  // ================= LOGOUT =================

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

  // ================= CURRENT USER =================

  get currentUser => services.currentUser;
}
