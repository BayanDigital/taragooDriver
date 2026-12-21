
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/helper/responsive_helper.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/images.dart';
import 'package:ride_sharing_user_app/util/styles.dart';

void customPrint(String message) {
  if (kDebugMode) {
    print(message);
  }
}

void showCustomSnackBar(
    String message, {
      bool isError = true,
      int seconds = 3,
      String? subMessage,
    }) {
  // Get Flutter context
  final context = Get.context;

  if (context == null || !context.mounted) {
    debugPrint('Snackbar skipped: Context is not ready.');
    return;
  }

  // Use Flutter ScaffoldMessenger instead of GetX Snackbar
  final messenger = ScaffoldMessenger.maybeOf(context);

  if (messenger == null) {
    debugPrint('Snackbar skipped: ScaffoldMessenger is not ready.');
    return;
  }

  final theme = Theme.of(context);
  final isDark = Get.isDarkMode;

  // Remove previous messages safely
  messenger.clearSnackBars();

  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      duration: Duration(seconds: seconds),

      margin: const EdgeInsets.all(
        Dimensions.paddingSizeSmall,
      ).copyWith(
        right: ResponsiveHelper.isDesktop
            ? context.width * 0.7
            : Dimensions.paddingSizeSmall,
      ),

      backgroundColor: isDark
          ? Colors.white
          : theme.textTheme.titleMedium?.color ?? Colors.black,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          Dimensions.paddingSizeSmall,
        ),
      ),

      content: Row(
        children: [
          Image.asset(
            isError
                ? Images.errorMessageIcon
                : Images.successMessageIcon,
            height: 20,
            width: 20,
          ),

          const SizedBox(
            width: Dimensions.paddingSize,
          ),

          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: textMedium.copyWith(
                    color: isDark
                        ? theme.textTheme.bodySmall?.color
                        : Colors.white,
                  ),
                ),

                if (subMessage != null)
                  Text(
                    subMessage,
                    style: textMedium.copyWith(
                      color: isDark
                          ? theme.textTheme.bodySmall?.color
                          ?.withValues(alpha: 0.75)
                          : Colors.white.withValues(alpha: 0.75),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
