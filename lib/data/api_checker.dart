
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/features/auth/screens/sign_in_screen.dart';
import 'package:ride_sharing_user_app/features/splash/controllers/splash_controller.dart';
import 'package:ride_sharing_user_app/helper/display_helper.dart';

import 'error_response.dart';

class ApiChecker {
  static void checkApi(Response response) {
    if (response.statusCode == 401) {
      if (Get.isRegistered<SplashController>()) {
        Get.find<SplashController>().removeSharedData();
      }

      if (Get.key.currentState?.overlay != null) {
        Get.offAll(() => const SignInScreen());
      } else {
        Get.offAll(() => const SignInScreen());
      }

    } else if (response.statusCode == 403) {
      final body = response.body;

      if (body is Map<String, dynamic>) {
        final errorResponse = ErrorResponse.fromJson(body);

        if (errorResponse.errors != null &&
            errorResponse.errors!.isNotEmpty) {
          showCustomSnackBar(
            errorResponse.errors![0].message ?? 'حدث خطأ',
          );
        } else {
          showCustomSnackBar(
            body['message']?.toString() ??
                'غير مسموح بتنفيذ هذا الطلب',
          );
        }
      } else {
        showCustomSnackBar(
          'غير مسموح بتنفيذ هذا الطلب',
        );
      }

    } else {
      showCustomSnackBar(
        response.statusText ?? 'حدث خطأ أثناء الاتصال بالخادم',
      );
    }
  }
}
