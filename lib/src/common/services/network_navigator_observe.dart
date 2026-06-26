import 'package:flutter/material.dart';
import 'package:gb_lottery/src/app/color_palette.dart';
import 'package:gb_lottery/src/app/text_styles.dart';
import 'package:gb_lottery/src/common/services/network_service.dart';

class NetworkNavigatorObserver extends NavigatorObserver {
  bool _isDialogShowing = false;
  BuildContext? _activeContext;

  NetworkNavigatorObserver() {
    // ✅ Listen to NetworkService changes continuously
    NetworkService().addListener(_onConnectivityChanged);
  }

  void _onConnectivityChanged() {
    if (!NetworkService().isConnected) {
      // Internet lost — show dialog
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkAndShowDialog(_activeContext);
      });
    } else {
      // Internet restored — auto-dismiss dialog
      if (_isDialogShowing && _activeContext != null) {
        onInternetRestored(_activeContext!);
      }
    }
  }

  @override
  void didPush(Route route, Route? previousRoute) {
    super.didPush(route, previousRoute);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _activeContext = route.navigator?.context;
      _checkAndShowDialog(_activeContext);
    });
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _activeContext = newRoute?.navigator?.context;
    });
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    super.didPop(route, previousRoute);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _activeContext = previousRoute?.navigator?.context;
    });
  }

  void _checkAndShowDialog(BuildContext? context) {
    if (context == null || _isDialogShowing) return;
    if (!NetworkService().isConnected) {
      _showDialog(context);
    }
  }

  Future<void> _showDialog(BuildContext context) async {
    if (_isDialogShowing || !context.mounted) return;
    _isDialogShowing = true;

    await showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (ctx) => PopScope(
        canPop: false,
        child: NoInternetDialogWidget(
          onRetry: () async {
            final connected = await NetworkService().checkNow();
            if (connected && ctx.mounted) {
              Navigator.of(ctx, rootNavigator: true).pop();
              _isDialogShowing = false;
            }
          },
        ),
      ),
    );

    _isDialogShowing = false;
  }

  void onInternetRestored(BuildContext context) {
    if (_isDialogShowing && context.mounted) {
      Navigator.of(context, rootNavigator: true).pop();
      _isDialogShowing = false;
    }
  }

  /// ✅ Call this when the app is disposed to avoid memory leaks
  void dispose() {
    NetworkService().removeListener(_onConnectivityChanged);
  }
}

// ─── Dialog Widget ────────────────────────────────────────────────────────────

class NoInternetDialogWidget extends StatefulWidget {
  final Future<void> Function() onRetry;
  const NoInternetDialogWidget({super.key, required this.onRetry});

  @override
  State<NoInternetDialogWidget> createState() => _NoInternetDialogWidgetState();
}

class _NoInternetDialogWidgetState extends State<NoInternetDialogWidget>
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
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