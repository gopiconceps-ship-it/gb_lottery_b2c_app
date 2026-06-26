import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:new_version_plus/new_version_plus.dart';
import 'package:gb_lottery/src/common/repos/api_repository.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';

class UpdateService {
  final ApiRepository _apiRepository;

  // Real-time Update Stream
  final _updateController = StreamController<UpdateInfo?>.broadcast();
  Stream<UpdateInfo?> get onUpdateAvailable => _updateController.stream;

  Timer? _pollingTimer;

  UpdateService({ApiRepository? apiRepository})
    : _apiRepository = apiRepository ?? getIt<ApiRepository>() {
    // Start periodic real-time checks (e.g., every 10 minutes in production)
    _startPeriodicChecks();
  }

  static const bool isDummyMode = true;

  /// Start background monitoring for updates
  void _startPeriodicChecks() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(minutes: 5), (_) async {
      final info = await checkForUpdate();
      if (info != null) {
        _updateController.add(info);
      }
    });
  }

  Future<UpdateInfo?> checkForUpdate() async {
    if (isDummyMode) {
      return _getDummyUpdate();
    }
    return _getProductionUpdate();
  }

  Future<UpdateInfo?> _getProductionUpdate() async {
    try {
      final newVersion = NewVersionPlus();
      final status = await newVersion.getVersionStatus();
      if (status != null && status.canUpdate) {
        return UpdateInfo(
          currentVersion: status.localVersion,
          latestVersion: status.storeVersion,
          updateUrl: status.appStoreLink,
          isMandatory: false,
          releaseNotes: status.releaseNotes,
        );
      }
    } catch (e) {
      debugPrint("Real-time Production Check Error: $e");
    }
    return null;
  }

  Future<UpdateInfo?> _getDummyUpdate() async {
    return UpdateInfo(
      currentVersion: "1.0.0",
      latestVersion: "1.40.0",
      updateUrl:
          "https://drive.google.com/file/d/1YbEG5fTmDor3W9vF7ZjfzLieFxHtHI2Y/view?usp=sharing",
      isMandatory: false,
      releaseNotes:
          "🔥 Real-time Showcase Update\n- Live update push implemented!\n- New lottery categories added.",
    );
  }

  void dispose() {
    _pollingTimer?.cancel();
    _updateController.close();
  }

  /// Official Play Store Native Update
  Future<void> performAndroidInAppUpdate() async {
    if (defaultTargetPlatform != TargetPlatform.android || isDummyMode) return;
    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        await InAppUpdate.performImmediateUpdate();
      }
    } catch (e) {
      debugPrint("Android In-App Update Error: $e");
    }
  }
}

class UpdateInfo {
  final String currentVersion;
  final String latestVersion;
  final String updateUrl;
  final bool isMandatory;
  final String? releaseNotes;

  UpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.updateUrl,
    required this.isMandatory,
    this.releaseNotes,
  });
}
