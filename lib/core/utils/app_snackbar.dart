import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class AppSnackbar {
  AppSnackbar._();

  static void show({
    BuildContext? context,
    required String title,
    required String message,
    bool isError = false,
  }) {
    final targetContext = context ?? Get.context;
    if (targetContext == null) return;
    final messenger = ScaffoldMessenger.maybeOf(targetContext);
    if (messenger == null) return;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? Colors.red.shade700 : Colors.grey.shade900,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              if (message.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  message,
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ],
          ),
        ),
      );
  }
}
