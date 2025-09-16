import 'package:flutter/material.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/localization/localization_controller.dart';
import 'package:ride_sharing_user_app/theme/theme_controller.dart';
import 'package:ride_sharing_user_app/util/app_constants.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/images.dart';
import 'package:ride_sharing_user_app/util/styles.dart';
import 'package:ride_sharing_user_app/common_widgets/app_bar_widget.dart';

import '../../../common_widgets/button_widget.dart';
import '../../auth/screens/reset_password_screen.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {

  @override
  void initState() {
    Get.find<LocalizationController>().setSelectIndex;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    String languageName = '';
    AppConstants.languages.any((element){
      if(element.languageCode == Get.find<LocalizationController>().locale.languageCode ){
        languageName = element.languageName;
        return true;
      }
      return false;
    });

    return SafeArea(
      top: false,
      child: Scaffold(

          body: Column(
            children: [
              AppBarWidget(title: 'setting'.tr, showBackButton: true),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeDefault,
                    vertical: Dimensions.paddingSize,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Dimensions.paddingSize),
                    border: Border.all(
                      color: Theme.of(context).primaryColor,
                      width: .5,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(children: [
                        Image.asset(
                          Images.languageIcon,
                          scale: 2,
                          color: Theme.of(context).primaryColor,
                        ),
                        const SizedBox(width: Dimensions.paddingSizeLarge),
                        Text(
                          'language'.tr,
                          style: textRegular.copyWith(
                            fontSize: Dimensions.fontSizeDefault,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).hintColor,
                          ),
                        ),
                      ]),

                      InkWell(
                        onTap: () {
                          showModalBottomSheet(
                            isDismissible: false,
                            enableDrag: false,
                            backgroundColor: Theme.of(context).cardColor,
                            context: context,
                            builder: (context) {
                              return const LanguageSelectBottomSheet();
                            },
                          );
                        },
                        child: Row(
                          children: [
                            Text(
                              languageName,
                              style: textRegular.copyWith(
                                fontSize: Dimensions.fontSizeLarge,
                              ),
                            ),
                            const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                            Icon(
                              Icons.arrow_forward_ios_outlined,
                              size: Dimensions.fontSizeLarge,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: Dimensions.paddingSizeExtraLarge),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Dimensions.paddingSizeDefault),
                    border: Border.all(
                      color: Theme.of(context).primaryColor,
                      width: .5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: ListTile(
                          title: Text(
                            'theme'.tr,
                            style: textRegular.copyWith(
                              fontSize: Dimensions.fontSizeDefault,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).hintColor,
                            ),
                          ),
                          leading: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Image.asset(
                              Images.theme,
                              width: 20,
                            ),
                          ),
                        ),
                      ),

                      GetBuilder<ThemeController>(builder: (themeController) {
                        return Padding(
                          padding: const EdgeInsets.only(left: 12.0),
                          child: FlutterSwitch(
                            value: themeController.darkTheme,
                            onToggle: (value) {
                              themeController.changeThemeSetting(value);
                            },
                            width: 60,
                            height: 30,
                            activeIcon: Image.asset(
                              Images.theme,
                              color: Theme.of(context).primaryColor,
                            ),
                            activeToggleColor: Theme.of(context).primaryColor.withValues(alpha: 0.25),
                            inactiveToggleColor: Theme.of(context).primaryColor,
                            inactiveIcon: Image.asset(Images.theme),
                            inactiveColor: Colors.grey.withValues(alpha: 0.25),
                            activeColor: Theme.of(context).primaryColor.withValues(alpha: 0.25),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeExtraLarge),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: ListTile(
                  onTap: () => Get.to(() =>  const  ResetPasswordScreen(
                    phoneNumber: '',fromChangePassword: true,
                  )),
                  title: Text('change_password'.tr,style:TextStyle(fontWeight: FontWeight.w800,fontSize: 18,decoration: TextDecoration.underline)),
                  leading: Image.asset(Images.lock, width: 20, height: 20, color: Theme.of(context).primaryColor),
                ),
              ),


            ],
          ),
        ),

    );
  }
}


class LanguageSelectBottomSheet extends StatelessWidget {
  const LanguageSelectBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LocalizationController>(builder: (localizationController){
      return PopScope(onPopInvokedWithResult: (didPop, val){
        Get.find<LocalizationController>().setSelectIndex;
      },
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Container(width: double.infinity,padding: const EdgeInsets.all(Dimensions.paddingSizeExtraLarge),
              child: Column(children: [

                const SizedBox(height: Dimensions.paddingSizeExtraSmall,),
                Text('select_language'.tr,style: textBold.copyWith(fontSize: Dimensions.fontSizeLarge),),

                const SizedBox(height: Dimensions.paddingSizeSmall,),
                Text('choose_your_language_to_processed'.tr,style: textRegular.copyWith(fontSize: Dimensions.fontSizeSmall),),

                const SizedBox(height: Dimensions.paddingSizeLarge),
                ListView.builder(itemCount: AppConstants.languages.length, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index){
                    return InkWell(onTap: (){
                      localizationController.setSelectIndex(index);
                    },
                      child: Container(
                        decoration: BoxDecoration(
                            color: localizationController.selectIndex == index ? Theme.of(context).primaryColor.withValues(alpha:0.05) : null,
                            borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                            border: localizationController.selectIndex == index ? Border.all(width: 0.5,color: Theme.of(context).primaryColor) : null
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(children: [
                            Image.asset(AppConstants.languages[index].imageUrl,height: 26,width: 26,),

                            const SizedBox(width:Dimensions.paddingSizeExtraSmall ,),
                            Text('${AppConstants.languages[index].countryCode} (${AppConstants.languages[index].languageName})',style: textSemiBold.copyWith(fontSize: Dimensions.fontSizeDefault),),
                          ]),
                        ),
                      ),
                    );
                  },),

                const SizedBox(height: Dimensions.paddingSizeDefault,),
                ButtonWidget(buttonText: 'save_change'.tr,backgroundColor: Theme.of(context).primaryColor, onPressed: (){
                  localizationController.setLanguage(Locale(AppConstants.languages[localizationController.selectIndex].languageCode, AppConstants.languages[localizationController.selectIndex].countryCode));
                  Get.back();
                },)
              ]),
            ),
          ),
        ),
      );
    });
  }
}
