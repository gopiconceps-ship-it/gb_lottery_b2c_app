import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/login/bloc/login_bloc.dart';
import 'package:gb_lottery/src/otp/view/otp_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with WidgetsBindingObserver {
  bool isCertified = true;

  final TextEditingController phoneController = TextEditingController();
  final String iconPhone = "assets/images/auth/icon_phone.png";

  // ── Permission dialog state (copied from LoginPage) ─────────────────────
  bool _isDialogShowing = false;
  bool _wentToSettings = false;
  bool _checked = false;

  late List<Permission> _requiredPermissions;

  final Map<Permission, String> _permissionNames = {
    Permission.notification: 'Notification',
    Permission.locationWhenInUse: 'Location',
    Permission.phone: 'Phone',
    Permission.photos: 'Photos / Media',
    Permission.storage: 'Storage (Photos & Files)',
  };

  final Map<Permission, IconData> _permissionIcons = {
    Permission.notification: Icons.notifications_outlined,
    Permission.locationWhenInUse: Icons.location_on_outlined,
    Permission.phone: Icons.phone_outlined,
    Permission.photos: Icons.photo_outlined,
    Permission.storage: Icons.folder_outlined,
  };

  @override
  void initState() {
    super.initState();

    phoneController.text = "";
    isCertified = true;

    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_checked) return;
      _checked = true;
      await _initPermissions();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed && _wentToSettings) {
      _wentToSettings = false;
      // ✅ 600ms → 200ms, enough for Android to update permission state
      await Future.delayed(const Duration(milliseconds: 200));
      if (!mounted) return;
      await _checkAndShowSettingsDialog();
    }
  }

  // ── SDK-aware permission list ───────────────────────────────────────────

  Future<void> _buildPermissionList() async {
    final permissions = <Permission>[
      Permission.notification,
      Permission.locationWhenInUse,
      Permission.phone,
    ];

    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      final sdkInt = androidInfo.version.sdkInt;

      if (sdkInt >= 33) {
        // ✅ Only photos — videos/audio removed (unused, was causing
        // unnecessary prompts on devices/SDKs that don't need them)
        permissions.add(Permission.photos);
      } else {
        permissions.add(Permission.storage);
      }
    } else if (Platform.isIOS) {
      permissions.add(Permission.photos);
    }

    _requiredPermissions = permissions;
  }

  // ── Two-phase permission flow ───────────────────────────────────────────

  Future<void> _initPermissions() async {
    if (kIsWeb) return;

    // ✅ Always build the list first — needed by didChangeAppLifecycleState
    // even when we skip the request below (prevents LateInitializationError)
    await _buildPermissionList();

    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('permissions_granted') == true) {
      return; // ✅ skip request — already granted in a previous session
    }

    final toRequest = <Permission>[];
    for (final p in _requiredPermissions) {
      final status = await p.status;
      if (status.isDenied) toRequest.add(p);
    }

    if (toRequest.isNotEmpty) {
      await toRequest.request();
      await Future.delayed(const Duration(milliseconds: 400));
    }

    // ✅ Cache result so future cold starts skip this entirely
    final statuses =
        await Future.wait(_requiredPermissions.map((p) => p.status));
    if (statuses.every((s) => s.isGranted)) {
      await prefs.setBool('permissions_granted', true);
    }

    if (mounted) await _checkAndShowSettingsDialog();
  }

  Future<void> _checkAndShowSettingsDialog() async {
    if (_isDialogShowing || !mounted) return;

    // ✅ Parallel instead of sequential — much faster
    final statuses =
        await Future.wait(_requiredPermissions.map((p) => p.status));

    final denied = <Permission>[
      for (int i = 0; i < _requiredPermissions.length; i++)
        if (!statuses[i].isGranted) _requiredPermissions[i],
    ];

    if (denied.isEmpty) {
      // ✅ All granted (e.g. user enabled in Settings) — update cache
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('permissions_granted', true);
      return;
    }
    if (!mounted) return;
    await _showSettingsDialog(denied);
  }

  // ── Settings dialog ──────────────────────────────────────────────────────

  Future<void> _showSettingsDialog(List<Permission> deniedList) async {
    if (_isDialogShowing || !mounted) return;
    _isDialogShowing = true;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: theme.context.of(context).cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              const Icon(Icons.lock_outline, color: Colors.redAccent, size: 20),
              const SizedBox(width: 8),
              Text(
                'Permissions Required',
                style: GoogleFonts.dmSans(
                  color: theme.context.of(context).textTheme.bodyLarge?.color,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'These permissions are required to use the app.\n'
                'Please enable them in Settings.',
                style: GoogleFonts.dmSans(
                  color: theme.context.of(context).textTheme.bodyLarge?.color,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 14),
              ...deniedList.map(
                (p) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(
                        _permissionIcons[p] ?? Icons.cancel_outlined,
                        color: Colors.redAccent,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _permissionNames[p] ?? p.toString(),
                          style: GoogleFonts.dmSans(
                            color: theme.context.of(context).textTheme.bodyLarge?.color,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.settings_outlined, size: 16),
                label: Text(
                  'Open Settings',
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.context.of(context).primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  _wentToSettings = true;
                  _isDialogShowing = false;
                  Navigator.pop(ctx);
                  openAppSettings();
                },
              ),
            ),
          ],
        ),
      ),
    );

    _isDialogShowing = false;
  }

  // ── Existing methods (unchanged) ────────────────────────────────────────

  void _onRegisterPressed(BuildContext context) {
    String pattern = r'^(?:[+0]91)?[0-9]{10}$';
    RegExp regExp = RegExp(pattern);
    String value = phoneController.text.trim();

    if (value.isEmpty) {
      _showError(context, "Please enter your mobile number");
    } else if (!regExp.hasMatch(value.replaceAll(' ', ''))) {
      _showError(context, "Please enter a valid 10-digit number");
    } else if (!isCertified) {
      _showError(context, "You must certify that you are 18+ years old");
    } else {
      context.read<LoginBloc>().add(SubmitLogin(phoneNumber: value));
    }
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: theme.context.of(context).colorScheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<LoginBloc>(),
      child: BlocListener<LoginBloc, LoginState>(
        listener: (context, state) {
          if (state.status == LoginStatus.success) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    OtpScreen(mobile: state.mobile!, otp: state.otp),
              ),
            );
          } else if (state.status == LoginStatus.failure) {
            _showError(context, state.message);
          }
        },
        child: BlocBuilder<LoginBloc, LoginState>(
          builder: (context, state) {
            final isLoading = state.status == LoginStatus.loading;
            return Scaffold(
              backgroundColor: theme.context
                  .of(context)
                  .scaffoldBackgroundColor,
              body: Stack(
                children: [
                  SafeArea(
                    child: SingleChildScrollView(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.18,
                                ),
                                Image.asset(
                                  iconPhone,
                                  width: 110,
                                  height: 110,
                                  color: theme.context.of(context).primaryColor,
                                  colorBlendMode: BlendMode.srcIn,
                                ),
                                SizedBox(height: 32),
                                Text(
                                  "Just Verify & Play",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontFamily: GoogleFonts.inter().fontFamily,
                                    fontWeight: FontWeight.w700,
                                    height: 1.97,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                SizedBox(height: 12),
                                SizedBox(
                                  width: 293,
                                  child: Text(
                                    "Lorem Ipsum has been the industry's standard dummy text ever since the 1500s",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontFamily:
                                          GoogleFonts.inter().fontFamily,
                                      fontWeight: FontWeight.w500,
                                      height: 1.43,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 48),
                                _buildRefinedTextField(context),
                                SizedBox(height: 10, width: 14),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    "You will receive an OTP for Verification",
                                    style: TextStyle(
                                      color: theme.context
                                          .of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.color,
                                      fontSize: 14,
                                      fontFamily:
                                          GoogleFonts.inter().fontFamily,
                                      fontWeight: FontWeight.w400,
                                      height: 1.37,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 32),
                                Row(
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        setState(() {
                                          isCertified = !isCertified;
                                        });
                                      },
                                      child: Container(
                                        height: 20,
                                        width: 20,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: theme.context
                                                .of(context)
                                                .dividerColor,
                                            width: 1.5,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: isCertified
                                            ? const Icon(
                                                Icons.check,
                                                size: 16,
                                                color: Colors.white,
                                              )
                                            : null,
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      "I certify that I am 18 years old",
                                      style: TextStyle(
                                        color: theme.context
                                            .of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.color,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 13),
                                _buildGradientButton(context, isLoading),
                                SizedBox(height: 40),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (isLoading)
                    Container(
                      color: Colors.black.withValues(alpha: 0.6),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: theme.context.of(context).primaryColor,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildRefinedTextField(BuildContext context) {
    return SizedBox(
      child: Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.dark(
            primary: theme.context.of(context).primaryColor,
          ),
        ),
        child: TextField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          style: TextStyle(
            color: theme.context.of(context).textTheme.bodyLarge?.color,
            fontSize: 16,
            height: 1.43,
          ),
          decoration: InputDecoration(
            labelText: "Mobile Number",
            labelStyle: TextStyle(
              color: theme.context.of(context).textTheme.bodyLarge?.color,
              height: 1.43,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 20,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                 color: theme.context.of(context).focusColor,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: theme.context.of(context).primaryColor,
                width: 1.5,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGradientButton(BuildContext context, bool isLoading) {
    return SizedBox(
      child: GestureDetector(
        onTap: isLoading ? null : () => _onRegisterPressed(context),
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                theme.context.of(context).primaryColor,
                theme.context.of(context).primaryColor.withOpacity(0.8),
              ],
            ),
            borderRadius: BorderRadius.circular(9.58),
          ),
          alignment: Alignment.center,
          child: Text(
            "Register",
            textAlign: TextAlign.center,
            style: GoogleFonts.roboto(
              color: Colors.white,
              fontSize: 16.77,
              fontWeight: FontWeight.w600,
              height: 1.43,
            ),
          ),
        ),
      ),
    );
  }
}