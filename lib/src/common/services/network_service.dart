import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

class NetworkService extends ChangeNotifier {
  NetworkService._internal();
  static final NetworkService _instance = NetworkService._internal();
  factory NetworkService() => _instance;

  bool _isConnected = true;
  bool get isConnected => _isConnected;

  StreamSubscription? _subscription;

  // ✅ Call once in main.dart
  Future<void> initialize() async {
    // Check immediately on start
    _isConnected = await _checkActualInternet();

    // Listen for changes
    _subscription = Connectivity().onConnectivityChanged.listen(
      (List<ConnectivityResult> results) async {
        final hasInternet = await _checkActualInternet();
        if (_isConnected != hasInternet) {
          _isConnected = hasInternet;
          notifyListeners(); // ← triggers UI update everywhere
        }
      },
    );
  }

  // ✅ Actually ping a server — connectivity_plus only checks WiFi/data ON,
  // not actual internet access (e.g. connected to WiFi but no internet)
  Future<bool> _checkActualInternet() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 5));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<bool> checkNow() async {
    _isConnected = await _checkActualInternet();
    notifyListeners();
    return _isConnected;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}