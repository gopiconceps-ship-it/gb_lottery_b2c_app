import 'package:flutter/material.dart';
import '../common/widgets/custom_success_snackbar.dart';

void showSuccessSnackbar(BuildContext context, String message) {
  CustomSuccessSnackbar.show(
    context,
    message,
    MessageType.success,
  );
}