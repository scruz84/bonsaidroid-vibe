import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';

/// The only place in the app that talks to Firebase. Everything here is
/// off by default and stays off until [setCollectionEnabled] is explicitly
/// told to turn it on — which only ever happens after the user has agreed
/// to it, either via the first-run consent prompt or the Settings toggle
/// (see AppViewModel.hasSeenTelemetryPrompt/isTelemetryEnabled). No code
/// path in this app may enable Crashlytics/Performance/Analytics collection
/// any other way.
class TelemetryService {
  TelemetryService._();
  static final TelemetryService instance = TelemetryService._();

  bool _firebaseReady = false;

  /// Initializes the Firebase SDK itself, without enabling any data
  /// collection. Safe to call even without a real Firebase project
  /// configured (see firebase_options.dart) — failures are swallowed so a
  /// missing/placeholder config never breaks the rest of the app, it just
  /// means telemetry silently stays unavailable.
  Future<void> initialize() async {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      _firebaseReady = true;
    } catch (error, stack) {
      _firebaseReady = false;
      debugPrint('TelemetryService: Firebase init failed, telemetry stays off: $error\n$stack');
    }
  }

  /// Turns Crashlytics/Performance/Analytics collection on or off. Called
  /// once at startup (reflecting the user's already-recorded choice) and
  /// again every time the Settings toggle changes.
  Future<void> setCollectionEnabled(bool enabled) async {
    if (!_firebaseReady) return;
    try {
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(enabled);
      await FirebasePerformance.instance.setPerformanceCollectionEnabled(enabled);
      await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(enabled);
    } catch (error) {
      debugPrint('TelemetryService: failed to set collection enabled=$enabled: $error');
    }
  }

  /// Wires Crashlytics to catch Flutter framework errors and uncaught async
  /// errors. Safe to call unconditionally at startup regardless of consent
  /// state — Crashlytics' own collection flag (see [setCollectionEnabled])
  /// is what actually gates whether anything gets recorded or sent.
  void attachErrorHandlers() {
    if (!_firebaseReady) return;
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  /// The only sanctioned entry point for the rest of the app to log an
  /// Analytics event — callers never touch `FirebaseAnalytics` directly
  /// (see the consent rules above). Safe to call unconditionally: it's a
  /// no-op both when Firebase never initialized and when the user hasn't
  /// consented, since [setCollectionEnabled] already controls whether
  /// Analytics actually records/sends anything.
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    if (!_firebaseReady) return;
    try {
      await FirebaseAnalytics.instance.logEvent(name: name, parameters: parameters);
    } catch (error) {
      debugPrint('TelemetryService: failed to log event $name: $error');
    }
  }
}
