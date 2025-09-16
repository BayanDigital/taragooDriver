import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/styles.dart';
import 'package:ride_sharing_user_app/features/profile/controllers/profile_controller.dart';
import 'package:ride_sharing_user_app/features/splash/controllers/splash_controller.dart';
import 'package:ride_sharing_user_app/common_widgets/image_widget.dart';

class ProfileLevelWidgetWidget extends StatelessWidget {
  const ProfileLevelWidgetWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(builder: (profileController) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          Dimensions.paddingSizeDefault, 40,
          Dimensions.paddingSizeDefault, Dimensions.paddingSizeDefault,
        ),
        child: Column(children:  [
          SizedBox(child: ClipRRect(
            borderRadius: BorderRadius.circular(40),
            child: ImageWidget(
              width: 80,height: 80,
              image: '${Get.find<SplashController>().config!.imageBaseUrl!.profileImage}/${profileController.profileInfo?.profileImage??""}',
            ),
          )),
          const SizedBox(width: Dimensions.paddingSizeExtraLarge),

            Padding(
              padding: const EdgeInsets.only(bottom: 8.0,top: 10),
              child: Text(
                '${profileController.profileInfo?.firstName}  ${profileController.profileInfo?.lastName}',
                style: textBold.copyWith( fontSize: Dimensions.fontSizeDefault),
                maxLines: 1,overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),

            if(Get.find<SplashController>().config!.levelStatus!)
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius: BorderRadius.circular(Dimensions.paddingSizeExtraSmall),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5.0, horizontal: Dimensions.paddingSizeExtraLarge),
                  child: Text(
                    (profileController.profileInfo != null && profileController.profileInfo!.level != null) ?
                    '${profileController.profileInfo?.level?.name}':
                    '',
                    style: textRegular.copyWith(color: Colors.white,fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ]),


      );
    });
  }
}
