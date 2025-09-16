
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:ride_sharing_user_app/features/auth/domain/enums/verification_from_enum.dart';
import 'package:ride_sharing_user_app/helper/display_helper.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/images.dart';
import 'package:ride_sharing_user_app/util/styles.dart';
import 'package:ride_sharing_user_app/features/auth/controllers/auth_controller.dart';
import 'package:ride_sharing_user_app/features/splash/controllers/splash_controller.dart';
import 'package:ride_sharing_user_app/common_widgets/app_bar_widget.dart';
import 'package:ride_sharing_user_app/common_widgets/button_widget.dart';

class VerificationScreen extends StatefulWidget {
  final String countryCode;
  final String number;
  final VerificationForm form;
  final String? session;
  const VerificationScreen({super.key,required this.number, required this.form, this.session, required this.countryCode});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  TextEditingController pinController = TextEditingController();
  Timer? _timer;
  int? _seconds = 0;

  @override
  void initState() {
    super.initState();
    Get.find<AuthController>().clearVerificationCode(isUpdate: false);
    _startTimer();
  }

  void _startTimer() {
    _seconds = Get.find<SplashController>().config!.otpResendTime!;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _seconds = _seconds! - 1;
      if(_seconds == 0) {
        timer.cancel();
        _timer?.cancel();
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    super.dispose();
    _timer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    int minutes = (_seconds! / 60).truncate();
    String minutesStr = (minutes % 60).toString().padLeft(2, '0');
    return SafeArea(
      top: false,
      child: Scaffold(
        appBar: AppBarWidget(title: ''.tr,showBackButton: true, regularAppbar: true,),
        body: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal:Dimensions.paddingSizeLarge),
            child: GetBuilder<AuthController>(builder: (authController) {
              return Column(mainAxisAlignment: MainAxisAlignment.center, children: [


                Text('enter_verification_code'.tr,style: textSemiBold.copyWith(fontSize: 18,fontWeight: FontWeight.w800,color: Theme.of(context).primaryColor)),
                const SizedBox(height: Dimensions.paddingSizeDefault),
                Text('verification_code'.tr,textAlign:TextAlign.center,style: textSemiBold.copyWith(fontSize: 14,fontWeight: FontWeight.w600,color: Theme.of(context).hintColor)),
                const SizedBox(height: Dimensions.paddingSizeExtraLarge),



                SizedBox(
                  width: Get.width - 60,
                  child: PinCodeTextField(
                    length: 6,
                    appContext: context,
                    keyboardType: TextInputType.number,
                    animationType: AnimationType.slide,
                    pinTheme: PinTheme(
                      shape: PinCodeFieldShape.box,
                      fieldHeight: 40,
                      fieldWidth: 40,
                      borderWidth: 1,
                      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                      selectedColor: Theme.of(context).primaryColor.withValues(alpha: 0.2),
                      selectedFillColor: Get.isDarkMode?Colors.grey.withValues(alpha: 0.6):Colors.white,
                      inactiveFillColor: Theme.of(context).cardColor,
                      inactiveColor: Theme.of(context).hintColor,
                      activeColor: Theme.of(context).hintColor,
                      activeFillColor: Theme.of(context).cardColor,
                    ),
                    animationDuration: const Duration(milliseconds: 300),
                    backgroundColor: Colors.transparent,
                    enableActiveFill: true,
                    onChanged: authController.updateVerificationCode,
                    beforeTextPaste: (text) => true,
                    textStyle: textSemiBold.copyWith(),

                    pastedTextStyle: textRegular.copyWith(color: Theme.of(context).textTheme.bodyMedium!.color),
                  ),
                ),

                  if(_seconds! <= 0)
                  Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.center, children: [
                    Text('did_not_receive_the_code'.tr,style: textMedium.copyWith(color: Theme.of(context).textTheme.bodyMedium!.color!.withValues(alpha: .6)),),
                    const SizedBox(height: Dimensions.paddingSizeExtraLarge),

                    TextButton(
              style: ElevatedButton.styleFrom(
              side:  BorderSide(color: Theme.of(context).primaryColor, width: 2),
              shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              ),),
              onPressed: () async {

                      if(Get.find<SplashController>().config?.isFirebaseOtpVerification ?? false){

                        await authController.firebaseOtpSend(countryCode: widget.countryCode, number: widget.number, canRoute: false, from: widget.form);
                        showCustomSnackBar('otp_sent_successfully'.tr, isError: false);

                        _startTimer();

                      }else if(Get.find<SplashController>().config?.isSmsGateway ?? false){
                        authController.sendOtp(countryCode: widget.countryCode, number: widget.number).then((value){
                          if(value.statusCode == 200) {
                            _startTimer();
                          }
                        });
                      }else{
                      showCustomSnackBar('sms_gateway_not_integrate'.tr);
                      }


                      },
                      child:  Padding(
              padding: const EdgeInsets.symmetric(horizontal: 109,vertical:5 ),
              child: Text('resend_it'.tr,style: textBold.copyWith(color: Theme.of(context).primaryColor,fontWeight: FontWeight.bold,fontSize: 16),
              textAlign: TextAlign.end),
              ),)]),

                  if(_seconds! > 0)
                    Text('${'resend_it'.tr} ${'after'.tr} ${_seconds! > 0 ? '$minutesStr:${_seconds! % 60}' : ''} ${'sec'.tr}'),


                  const SizedBox(height: Dimensions.paddingSizeExtraLarge,),
                  !authController.isLoading? authController.verificationCode.length == 6  ?
                  Padding(padding:  const EdgeInsets.only(top: Dimensions.paddingSizeExtraLarge,),
                    child: ButtonWidget(
                        buttonText: 'submit'.tr,
                        radius: 50,
                      onPressed: () {
                        authController.otpVerification(
                          widget.countryCode + widget.number,
                          authController.verificationCode,
                          session: widget.session, from: widget.form,
                        ).then((value){
                          if(value?.statusCode == 200){
                            pinController.clear();
                          }
                        });


                      },
                      // onPressed: ()  => authController.otpVerification(widget.number, authController.verificationCode, from: widget.fromOtpLogin).then((value){
                      //   if(value?.statusCode == 200){
                      //     pinController.clear();
                      //   }
                      // },
                      // ),
                    ),
                  ) : const SizedBox.shrink(): Center(child: SpinKitCircle(color: Theme.of(context).primaryColor, size: 40.0,)),
                  const SizedBox(height: Dimensions.paddingSizeExtraLarge),
                ],);
            }),
          ),
        ),
      ),
    );
  }
}
