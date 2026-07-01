import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ---------------- SIGNUP: DONOR ----------------
  Future<String> signupDonor({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String bloodGroup,
    DateTime? lastDonationDate,
    String? address,
    LatLng? location,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;

    await _firestore.collection('users').doc(uid).set({
      'name': name,
      'email': email,
      'phone': phone,
      'role': 'donor',
      'address': address,
      'location': location,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await _firestore.collection('donors').doc(uid).set({
      'bloodGroup': bloodGroup,
      'lastDonationDate':
          lastDonationDate != null ? Timestamp.fromDate(lastDonationDate) : null,
      'reliabilityScore': 100.0,
      'totalDonations': 0,
      'acceptedRequests': 0,
      'noShowCount': 0,
      'isAvailable': true,
      'livesImpacted': 0,
      'badgeIds': [],
    });

    return uid;
  }

  // ---------------- SIGNUP: PATIENT ----------------
  Future<String> signupPatient({
    required String name,
    required String email,
    required String phone,
    required String password,
    String? bloodGroup,
    String? medicalCondition,
    String? address,
    LatLng? location,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;

    await _firestore.collection('users').doc(uid).set({
      'name': name,
      'email': email,
      'phone': phone,
      'role': 'patient',
      'address': address,
      'location': location,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await _firestore.collection('patients').doc(uid).set({
      'bloodGroup': bloodGroup,
      'medicalCondition': medicalCondition,
      'activeRequestIds': [],
      'requestHistoryIds': [],
    });

    return uid;
  }

  // ---------------- SIGNUP: HOSPITAL ----------------
  Future<String> signupHospital({
    required String hospitalName,
    required String email,
    required String phone,
    required String password,
    required String registrationNumber,
    String? address,
    LatLng? location,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;

    await _firestore.collection('users').doc(uid).set({
      'name': hospitalName,
      'email': email,
      'phone': phone,
      'role': 'hospital',
      'address': address,
      'location': location,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await _firestore.collection('hospitals').doc(uid).set({
      'hospitalName': hospitalName,
      'registrationNumber': registrationNumber,
      'isVerifiedByAdmin': false,
      'activeRequestIds': [],
      'linkedDonorIds': [],
    });

    return uid;
  }


  Future<Map<String, dynamic>> login(
    String email,
    String password,
    String selectedRole,
  ) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;

    final userDoc = await _firestore.collection('users').doc(uid).get();

    if (!userDoc.exists) {
      throw Exception("User data not found");
    }

    final userData = userDoc.data()!;
    final actualRole = userData['role'];

    if (actualRole != selectedRole.toLowerCase()) {
      await _auth.signOut();
      throw Exception("Selected role does not match your account");
    }

    DocumentSnapshot roleDoc;
    switch (actualRole) {
      case 'donor':
        roleDoc = await _firestore.collection('donors').doc(uid).get();
        break;
      case 'patient':
        roleDoc = await _firestore.collection('patients').doc(uid).get();
        break;
      case 'hospital':
        roleDoc = await _firestore.collection('hospitals').doc(uid).get();
        break;
      default:
        throw Exception("Unknown role");
    }

    return {
      ...userData,
      ...(roleDoc.data() as Map<String, dynamic>? ?? {}),
      'uid': uid,
    };
  }

  // ---------------- LOGOUT ----------------
  Future<void> logout() async {
    await _auth.signOut();
  }

  User? get currentUser => _auth.currentUser;
}