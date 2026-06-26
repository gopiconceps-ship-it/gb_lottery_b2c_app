import 'package:flutter/material.dart';
import 'package:gb_lottery/src/app/color_palette.dart';
import 'package:gb_lottery/src/app/text_styles.dart';
import 'package:gb_lottery/src/common/services/network_service.dart';


class NoInternetScreen extends StatefulWidget {
  const NoInternetScreen({super.key});

  @override
  State<NoInternetScreen> createState() => _NoInternetScreenState();
}

class _NoInternetScreenState extends State<NoInternetScreen> {
  bool _isDialogShowing = false;

  @override
  void initState() {
    super.initState();
    // Listen for internet changes
    NetworkService().addListener(_onNetworkChange);
    // Show dialog on first load if no internet
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!NetworkService().isConnected) {
        _showNoInternetDialog();
      }
    });
  }

  @override
  void dispose() {
    NetworkService().removeListener(_onNetworkChange);
    super.dispose();
  }

  void _onNetworkChange() {
    if (!NetworkService().isConnected && !_isDialogShowing) {
      _showNoInternetDialog();
    } else if (NetworkService().isConnected && _isDialogShowing) {
      // Auto close dialog when internet comes back
      if (mounted) Navigator.of(context, rootNavigator: true).pop();
      _isDialogShowing = false;
    }
  }

  Future<void> _showNoInternetDialog() async {
    if (_isDialogShowing || !mounted) return;
    _isDialogShowing = true;

    await showDialog(
      context: context,
      barrierDismissible: false,   // cannot tap outside
      barrierColor: Colors.black54,
      builder: (context) => PopScope(
        canPop: false,              // back button blocked
        child: _NoInternetDialog(
          onRetry: () async {
            final connected = await NetworkService().checkNow();
            if (connected && mounted) {
              Navigator.of(context, rootNavigator: true).pop();
              _isDialogShowing = false;
            }
          },
        ),
      ),
    );

    _isDialogShowing = false;
  }

  @override
  Widget build(BuildContext context) {
    // This widget is invisible — it just manages the dialog
    return const SizedBox.shrink();
  }
}

class _NoInternetDialog extends StatefulWidget {
  final Future<void> Function() onRetry;

  const _NoInternetDialog({required this.onRetry});

  @override
  State<_NoInternetDialog> createState() => _NoInternetDialogState();
}

class _NoInternetDialogState extends State<_NoInternetDialog>
    with SingleTickerProviderStateMixin {
  bool _isRetrying = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.85, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _handleRetry() async {
    setState(() => _isRetrying = true);
    await widget.onRetry();
    if (mounted) setState(() => _isRetrying = false);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: ColorPalette.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Animated wifi off icon
          ScaleTransition(
            scale: _pulseAnimation,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.redAccent.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                size: 40,
                color: Colors.redAccent,
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Title
          Text(
            'No Internet Connection',
            style: TextStyles.dmSans18SemiBold.copyWith(
              color: ColorPalette.whitetext,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 10),

          // Subtitle
          Text(
            'Please turn on your Wi-Fi or mobile data to continue.',
            style: TextStyles.dmSans14.copyWith(
              color: ColorPalette.darktext,
              fontSize: 13,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 8),

          // Status row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.redAccent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Disconnected',
                style: TextStyles.dmSans14.copyWith(
                  color: Colors.redAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Try Again button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: _isRetrying
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.refresh_rounded, size: 18),
              label: Text(
                _isRetrying ? 'Checking...' : 'Try Again',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: _isRetrying ? null : _handleRetry,
            ),
          ),
        ],
      ),
    );
  }
}