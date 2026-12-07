import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Bootstraps Firebase & Google Sign-In safely.
/// If `google-services.json` / FirebaseOptions have not been configured yet,
/// the app reports [isFirebaseReady] == false and falls back cleanly to
/// UID-isolated local multi-user persistence instead of crashing on launch.
class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool _initialized = false;
  static bool _firebaseReady = false;
  static String? _errorMessage;

  static bool get isFirebaseReady => _firebaseReady;
  static String? get statusError => _errorMessage;

  static Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    try {
      await Firebase.initializeApp();
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
      await GoogleSignIn.instance.initialize();
      _firebaseReady = true;
      _errorMessage = null;
    } catch (e) {
      _firebaseReady = false;
      _errorMessage = e.toString();
      debugPrint(
        'StudyPlan Info: Firebase belum dikonfigurasi ($e). '
        'Menjalankan mode penyimpanan lokal multi-user terisolasi per UID.',
      );
    }
  }
}
