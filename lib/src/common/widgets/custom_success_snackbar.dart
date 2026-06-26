import 'package:flutter/material.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
enum MessageType {
  success,
  error,
  warning;

  Color getColor(BuildContext context) {
    switch (this) {
      case MessageType.error:
        return theme.context.of(context).colorScheme.error;
      case MessageType.success:
        return theme.context.of(context).colorScheme.tertiary;
      case MessageType.warning:
        return Colors.orange;
    }
  }

  IconData get icon {
    switch (this) {
      case MessageType.error:
        return Icons.error_outline;
      case MessageType.success:
        return Icons.check_circle_outline;
      case MessageType.warning:
        return Icons.warning_amber_rounded;
    }
  }
}
class CustomSuccessSnackbar extends StatelessWidget {
  final String message;
  final MessageType type;

  const CustomSuccessSnackbar({
    super.key,
    required this.message,
    required this.type,
  });

  static void show(BuildContext context, String message, MessageType type) {
    // Immediate reset so the new message pops up smoothly
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        content: CustomSuccessSnackbar(message: message, type: type),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      height: 56,
      decoration: BoxDecoration(
        color: type.getColor(context), // Logic handled by Enum
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1927245D),
            blurRadius: 6,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(type.icon, color: Colors.white, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          IconButton(
            onPressed: () => ScaffoldMessenger.of(context).hideCurrentSnackBar(),
            icon: const Icon(Icons.close, color: Colors.white, size: 20),
          ),
        ],
      ),
    );
  }
}
