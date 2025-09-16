import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/features/auth/screens/otp_log_in_screen.dart';
import 'package:ride_sharing_user_app/features/auth/screens/sign_up_screen.dart';
import 'package:ride_sharing_user_app/features/html/domain/html_enum_types.dart';
import 'package:ride_sharing_user_app/helper/display_helper.dart';
import 'package:ride_sharing_user_app/util/app_constants.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/images.dart';
import 'package:ride_sharing_user_app/util/styles.dart';
import 'package:ride_sharing_user_app/features/auth/controllers/auth_controller.dart';
import 'package:ride_sharing_user_app/features/dashboard/controllers/bottom_menu_controller.dart';
import 'package:ride_sharing_user_app/features/auth/screens/forgot_password_screen.dart';
import 'package:ride_sharing_user_app/features/html/screens/policy_viewer_screen.dart';
import 'package:ride_sharing_user_app/features/location/controllers/location_controller.dart';
import 'package:ride_sharing_user_app/features/profile/controllers/profile_controller.dart';
import 'package:ride_sharing_user_app/features/ride/controllers/ride_controller.dart';
import 'package:ride_sharing_user_app/features/splash/controllers/splash_controller.dart';
import 'package:ride_sharing_user_app/common_widgets/button_widget.dart';
import 'package:ride_sharing_user_app/common_widgets/text_field_widget.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {

  TextEditingController passwordController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  FocusNode phoneNode = FocusNode();
  FocusNode passwordNode = FocusNode();

  @override
  void initState() {
    if(Get.find<AuthController>().getUserNumber().isNotEmpty){
      phoneController.text = Get.find<AuthController>().getUserNumber();
    }
    passwordController.text = Get.find<AuthController>().getUserPassword();
    if(passwordController.text != ''){
      Get.find<AuthController>().setRememberMe();
    }

    Get.find<AuthController>().countryDialCode = '+966';

    super.initState();
  }



  @override
  Widget build(BuildContext context) {
    return PopScope(canPop: false,
      onPopInvokedWithResult: (res, val) async {
        Get.find<BottomMenuController>().exitApp();
        return;
      },
      child: SafeArea(
        top: false,
        child: Scaffold(
          body: GetBuilder<AuthController>(builder: (authController){
            return GetBuilder<ProfileController>(builder: (profileController) {
              return GetBuilder<RideController>(builder: (rideController) {
                return GetBuilder<LocationController>(builder: (locationController) {
                  return Center(child: SingleChildScrollView(
                    child: Padding(padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const SizedBox(height: Dimensions.paddingSizeSignUp),

                        const SizedBox(height: Dimensions.paddingSizeLarge),

                        Center(
                          child: Text('${'welcome_to'.tr} ',textAlign: TextAlign.center,
                            style: textBold.copyWith(color: Theme.of(context).primaryColor,fontSize: Dimensions.fontSizeOverLarge,fontWeight: FontWeight.w800),
                          ),
                        ),
                        SizedBox(height:Dimensions.paddingSizeSmall),

                        Center(
                          child: Text(
                            'log_in_message'.tr,textAlign: TextAlign.center,
                            style: textMedium.copyWith(color: Color(0xFF4D4D4D),fontSize: Dimensions.fontSizeLarge),
                            maxLines: 2,
                          ),
                        ),
                        SizedBox(height:Dimensions.paddingSizeExtraLarge),
                        TextFieldWidget(
                          hintText: 'phone'.tr,
                          inputType: TextInputType.number,
                          countryDialCode: authController.countryDialCode,
                          controller: phoneController,
                          focusNode: phoneNode,
                          autoFocus: phoneController.text.isEmpty,
                          onCountryChanged: (CountryCode countryCode){
                            authController.countryDialCode = countryCode.dialCode!;
                            authController.setCountryCode(countryCode.dialCode!);
                            FocusScope.of(context).requestFocus(phoneNode);
                          },
                        ),
                        const SizedBox(height: Dimensions.paddingSizeDefault),

                        TextFieldWidget(

                          hintText: 'password'.tr,
                          inputType: TextInputType.text,
                          prefixIcon: Images.lock,
                          inputAction: TextInputAction.done,
                          focusNode: passwordNode,
                          prefixHeight: 70,
                          isPassword: true,
                          controller: passwordController,
                        ),

                        Row(children: [
                          Padding(
                            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                            child: InkWell(
                              onTap: () => authController.toggleRememberMe(),
                              child: Row(children: [
                                SizedBox(width: 20.0, child: Checkbox(
                                  checkColor: Theme.of(context).primaryColor,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                  activeColor: Theme.of(context).primaryColor.withValues(alpha: .125),
                                  value: authController.isActiveRememberMe,
                                  onChanged: (bool? isChecked) => authController.toggleRememberMe(),
                                )),
                                const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                                Text(
                                  'remember'.tr,
                                  style: textRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
                                ),
                              ]),
                            ),
                          ),

                          const Spacer(),

                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () => Get.to(()=>const ForgotPasswordScreen()),
                              child: Text(
                                'forgot_password'.tr,

                                style: textRegular.copyWith(
                                  decoration: TextDecoration.underline,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: Color(0xFF9C9A9A),
                                ),
                              ),
                            ),
                          ),
                        ]),

                        (authController.isLoading || authController.updateFcm ||
                            profileController.isLoading || rideController.isLoading ||
                            locationController.lastLocationLoading) ?
                        Center(child: SpinKitCircle(color: Theme.of(context).primaryColor, size: 40.0)) :
                        ButtonWidget(
                          buttonText: 'log_in'.tr,
                          onPressed: (){
                            String phone = phoneController.text;
                            String password = passwordController.text;
                            if(phone.isEmpty){
                              showCustomSnackBar('phone_is_required'.tr);
                              FocusScope.of(context).requestFocus(phoneNode);
                            }else if(!GetUtils.isPhoneNumber(authController.countryDialCode + phone)){
                              showCustomSnackBar('phone_number_is_not_valid'.tr);
                              FocusScope.of(context).requestFocus(phoneNode);
                            }else if(password.isEmpty){
                              showCustomSnackBar('password_is_required'.tr);
                              FocusScope.of(context).requestFocus(passwordNode);
                            }else if(password.length<8){
                              showCustomSnackBar('minimum_password_length_is_8'.tr);
                              FocusScope.of(context).requestFocus(passwordNode);
                            }else{
                              authController.login(authController.countryDialCode,phone, password);
                            }
                          }, radius: 10,
                        ),

                          Row(children: [
                            const Expanded(child: Divider(thickness: .125)),

                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall,vertical: 8),
                              child: Text('or'.tr ,style: textRegular.copyWith(color: Theme.of(context).hintColor)),
                            ),

                            const Expanded(child: Divider(thickness: .125)),
                          ]),
                        ButtonWidget(
                          showBorder: true,
                          borderWidth: 1,
                          transparent: true,
                          buttonText: 'otp_login'.tr,
                          onPressed: () => Get.to(() => const OtpLoginScreen(fromSignIn: true)),
                          radius: 10,
                        ),
                        const SizedBox(height: Dimensions.paddingSizeDefault),

                        (Get.find<SplashController>().config!.selfRegistration != null &&
                            Get.find<SplashController>().config!.selfRegistration!) ?
                        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text(
                            '${'do_not_have_an_account'.tr} ',
                            style: textRegular.copyWith(
                              fontSize: 14,
                              color: Theme.of(context).hintColor,
                            ),
                          ),

                          TextButton(
                            onPressed: () =>  Get.to(()=> const SignUpScreen()),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero, minimumSize: const Size(50,30),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              'sign_up'.tr,
                              style: textRegular.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                decoration: TextDecoration.underline,
                                color: Theme.of(context).primaryColor,
                                decorationColor: Theme.of(context).primaryColor,
                              ),
                            ),
                          ),
                        ]) :
                        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text("${'to_create_account'.tr} "),

                          InkWell(
                            onTap: ()=>
                                Get.find<SplashController>().sendMailOrCall(
                                  "tel:${Get.find<SplashController>().config?.businessContactPhone}",
                                  false,
                                ),
                            child: Text(
                              "${'contact_support'.tr} ",
                              style: textRegular.copyWith(
                                color: Theme.of(context).primaryColor,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ]),
                        SizedBox(height: MediaQuery.of(context).size.height*0.1),


                      ]),
                    ),
                  ));
                });
              });
            });
          }),
        ),
      ),
    );
  }
}
