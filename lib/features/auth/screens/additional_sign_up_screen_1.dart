import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:ride_sharing_user_app/common_widgets/button_widget.dart';
import 'package:ride_sharing_user_app/common_widgets/text_field_widget.dart';
import 'package:ride_sharing_user_app/features/auth/controllers/auth_controller.dart';
import 'package:ride_sharing_user_app/features/auth/screens/additional_sign_up_screen_2.dart';
import 'package:ride_sharing_user_app/features/auth/widgets/signup_appbar_widget.dart';
import 'package:ride_sharing_user_app/features/auth/widgets/text_field_title_widget.dart';
import 'package:ride_sharing_user_app/features/splash/controllers/splash_controller.dart';
import 'package:ride_sharing_user_app/helper/display_helper.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/images.dart';
import 'package:ride_sharing_user_app/util/styles.dart';

class AdditionalSignUpScreen1 extends StatelessWidget {
  const AdditionalSignUpScreen1({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
          child: GetBuilder<AuthController>(builder: (authController){
            return Column(children: [
              const SignUpAppbarWidget(title: 'signup_as_a_driver', progressText: '2_of_3',enableBackButton: true),

              Expanded(child: SingleChildScrollView(
                  child: Column(children: [
                    const SizedBox(height: 70),

                    Text('provide_basic_info'.tr,style: textBold.copyWith(color: Theme.of(context).primaryColor,fontSize: 18)),

                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Center(
                        child: Text('enter_your_information'.tr, textAlign:TextAlign.center,style: textRegular.copyWith(
                          color: Theme.of(context).hintColor,fontSize: Dimensions.fontSizeDefault,
                        )),
                      ),
                    ),
                    const SizedBox(height: 50),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                        TextFieldWidget(
                          hintText: 'first_name'.tr,
                          capitalization: TextCapitalization.words,
                          inputType: TextInputType.name,
                          prefixIcon: Icons.person_3_outlined,
                          controller: authController.fNameController,
                          focusNode: authController.fNameNode,
                          nextFocus: authController.lNameNode,
                          inputAction: TextInputAction.next,
                          autoFocus: authController.fNameController.text.isEmpty,
                        ),
                        const SizedBox(width: Dimensions.paddingSizeDefault),

                        const SizedBox(height: Dimensions.paddingSizeExtraLarge),

                        TextFieldWidget(
                          hintText: 'last_name'.tr,
                          capitalization: TextCapitalization.words,
                          inputType: TextInputType.name,
                          prefixIcon:Icons.person,
                          controller: authController.lNameController,
                          focusNode: authController.lNameNode,
                          nextFocus: authController.phoneNode,
                          inputAction: TextInputAction.next,
                        ),

                        const SizedBox(height: Dimensions.paddingSizeExtraLarge),

                        TextFieldWidget(
                          hintText: 'phone'.tr,
                          inputType: TextInputType.number,
                          countryDialCode: authController.countryDialCode,
                          controller: authController.phoneController,
                          focusNode: authController.phoneNode,
                          nextFocus: authController.passwordNode,
                          inputAction: TextInputAction.next,
                          onCountryChanged: (CountryCode countryCode){
                            authController.countryDialCode = countryCode.dialCode!;
                            authController.setCountryCode(countryCode.dialCode!);
                            FocusScope.of(context).requestFocus(authController.phoneNode);
                          },
                        ),

                        const SizedBox(height: Dimensions.paddingSizeExtraLarge),

                        TextFieldWidget(
                          hintText: 'password_hint'.tr,
                          inputType: TextInputType.text,
                          prefixIcon: Icons.lock,
                          isPassword: true,
                          controller: authController.passwordController,
                          focusNode: authController.passwordNode,
                          nextFocus: authController.confirmPasswordNode,
                          inputAction: TextInputAction.next,
                        ),

                        const SizedBox(height: Dimensions.paddingSizeExtraLarge),

                        TextFieldWidget(
                          hintText: 'enter_confirm_password'.tr,
                          inputType: TextInputType.text,
                          prefixIcon: Icons.lock,
                          controller: authController.confirmPasswordController,
                          focusNode: authController.confirmPasswordNode,
                          nextFocus: authController.referralNode,
                          inputAction: TextInputAction.next,
                          isPassword: true,
                        ),

                        if(Get.find<SplashController>().config?.referralEarningStatus ?? false)...[

                          TextFieldWidget(
                            hintText: 'referral_code'.tr,
                            capitalization: TextCapitalization.words,
                            inputType: TextInputType.text,
                            prefixIcon: Icons.qr_code_scanner_rounded,
                            controller: authController.referralCodeController,
                            focusNode: authController.referralNode,
                            inputAction: TextInputAction.done,
                          ),
                        ],

                      ]),
                    ),
                    const SizedBox(height: Dimensions.paddingSizeExtraLarge),

                    ButtonWidget(

                      margin: EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),

                      buttonText: 'next'.tr,
                      onPressed: (){
                        debugPrint('NEXT BUTTON PRESSED');
                        String fName = authController.fNameController.text;
                        String lName = authController.lNameController.text;
                        String phone = authController.phoneController.text.trim();
                        String password = authController.passwordController.text;
                        String confirmPassword = authController.confirmPasswordController.text;

                        if(fName.isEmpty){
                          showCustomSnackBar('first_name_is_required'.tr);
                          FocusScope.of(context).requestFocus(authController.fNameNode);
                        }else if(lName.isEmpty){
                          showCustomSnackBar('last_name_is_required'.tr);
                          FocusScope.of(context).requestFocus(authController.lNameNode);
                        }else if(phone.isEmpty){
                          showCustomSnackBar('phone_is_required'.tr);
                          FocusScope.of(context).requestFocus(authController.phoneNode);
                        }else if(!PhoneNumber.parse(authController.countryDialCode + phone).isValid(type: PhoneNumberType.mobile)){
                          showCustomSnackBar('phone_number_is_not_valid'.tr);
                          FocusScope.of(context).requestFocus(authController.phoneNode);
                        }else if(password.isEmpty){
                          showCustomSnackBar('password_is_required'.tr);
                          FocusScope.of(context).requestFocus(authController.passwordNode);
                        }else if(password.length<8){
                          showCustomSnackBar('minimum_password_length_is_8'.tr);
                          FocusScope.of(context).requestFocus(authController.passwordNode);
                        }else if(confirmPassword.isEmpty){
                          showCustomSnackBar('confirm_password_is_required'.tr);
                          FocusScope.of(context).requestFocus(authController.confirmPasswordNode);
                        }else if(password != confirmPassword){
                          showCustomSnackBar('password_is_mismatch'.tr);
                          FocusScope.of(context).requestFocus(authController.confirmPasswordNode);
                        }else {
                          debugPrint('ALL VALIDATIONS PASSED');
                          debugPrint('BEFORE NAVIGATION');

                          Get.to(() => const AdditionalSignUpScreen2())?.then((value) {
                            debugPrint('SCREEN 2 CLOSED');
                          });

                          debugPrint('AFTER NAVIGATION');
                        }

                        },
                    ),
                    const SizedBox(height: Dimensions.paddingSizeLarge),
                  ])
              ))

            ]);
          })
      ),
    );
  }
}
