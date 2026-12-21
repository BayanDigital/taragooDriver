
import 'package:ride_sharing_user_app/features/splash/domain/repositories/splash_repository_interface.dart';
import 'package:ride_sharing_user_app/features/splash/domain/services/splash_service_interface.dart';

class SplashService implements SplashServiceInterface {
 final SplashRepositoryInterface splashRepositoryInterface;

 SplashService({
  required this.splashRepositoryInterface,
 });

 @override
 Future getConfigData() async {
  print('SPLASH SERVICE: Calling getConfigData');

  try {
   final response = await splashRepositoryInterface.getConfigData();

   print('SPLASH SERVICE: Request completed');
   print('SPLASH SERVICE: Status Code: ${response.statusCode}');
   print('SPLASH SERVICE: Response Body: ${response.body}');

   return response;
  } catch (e, stackTrace) {
   print('SPLASH SERVICE ERROR: $e');
   print('SPLASH SERVICE STACKTRACE: $stackTrace');
   rethrow;
  }
 }

 @override
 Future<bool> initSharedData() {
  return splashRepositoryInterface.initSharedData();
 }

 @override
 Future<bool> removeSharedData() {
  return splashRepositoryInterface.removeSharedData();
 }

 @override
 bool haveOngoingRides() {
  return splashRepositoryInterface.haveOngoingRides();
 }

 @override
 void saveOngoingRides(bool value) {
  splashRepositoryInterface.saveOngoingRides(value);
 }

 @override
 void addLastReFoundData(Map<String, dynamic>? data) {
  splashRepositoryInterface.addLastReFoundData(data);
 }

 @override
 Map<String, dynamic>? getLastRefundData() {
  return splashRepositoryInterface.getLastRefundData();
 }
}
