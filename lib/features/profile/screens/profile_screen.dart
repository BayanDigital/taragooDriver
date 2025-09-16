import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/features/dashboard/screens/dashboard_screen.dart';
import 'package:ride_sharing_user_app/features/home/screens/vehicle_add_screen.dart';
import 'package:ride_sharing_user_app/features/profile/widgets/profile_details_widget.dart';
import 'package:ride_sharing_user_app/features/profile/widgets/profile_level_details_widget.dart';
import 'package:ride_sharing_user_app/features/profile/widgets/vehicle_details_widget.dart';
import 'package:ride_sharing_user_app/features/wallet/controllers/wallet_controller.dart';
import 'package:ride_sharing_user_app/localization/localization_controller.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/styles.dart';
import 'package:ride_sharing_user_app/features/profile/controllers/profile_controller.dart';
import 'package:ride_sharing_user_app/features/profile/screens/edit_profile_screen.dart';
import 'package:ride_sharing_user_app/features/profile/widgets/profile_type_button_widget.dart';
import 'package:ride_sharing_user_app/features/splash/controllers/splash_controller.dart';
import 'package:ride_sharing_user_app/common_widgets/app_bar_widget.dart';
import 'package:ride_sharing_user_app/common_widgets/image_widget.dart';


class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  @override
  void initState() {
    Get.find<ProfileController>().getProfileLevelInfo();
    Get.find<ProfileController>().getProfileInfo();
    Get.find<WalletController>().getLoyaltyPointList(1);
    Get.find<ProfileController>().setProfileTypeIndex(0);
    super.initState();
  }


  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (res,val){
          if(Get.find<ProfileController>().profileTypeIndex == 0){
            if(!res){
              if(Navigator.canPop(context)){
                Get.back();
              }else{
                Get.offAll(()=> const DashboardScreen());
              }
            }
          }else{
            Get.find<ProfileController>().moveToPreviousProfileType();
          }
        },
        child: Scaffold(
          appBar:  PreferredSize(
            preferredSize: const Size.fromHeight(kToolbarHeight),
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black54,
                    offset: Offset(0, 2),
                    blurRadius: 9,
                  ),
                ],
              ),
              child: AppBar(
                title: Text( 'profile'.tr,style:  textSemiBold.copyWith(
                  fontSize: Dimensions.fontSizeExtraLarge,
                  color: Theme.of(context).primaryColor,
                ),),
                backgroundColor:  Get.isDarkMode ?
                  Color(0xFF1C1F1F): Colors.white,
                elevation: 0,
                leading: IconButton(
                  icon:  Icon(Icons.arrow_back, color: Theme.of(context).primaryColor),
                  onPressed: () => Get.back(),
                ),
              ),
            ),
          ),

          body: GetBuilder<ProfileController>(builder: (profileController) {
            return Stack(children: [
              Column(children: [


                Expanded(child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Dimensions.paddingSizeDefault, 80,
                    Dimensions.paddingSizeDefault,0,
                  ),
                  child: SingleChildScrollView(child: Stack(children: [
                    Column(children: [
                      Container(

                        decoration: BoxDecoration(
                          border: Border.all(color: Theme.of(context).hintColor.withValues(alpha: .25),width: .5),
                          borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall),
                        ),
                        child: ClipRRect(borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall),
                          child:
                          ImageWidget(width: 80,height: 80,
                            image:
                            '${Get.find<SplashController>().config!.imageBaseUrl!.profileImage}/'
                                '${profileController.profileInfo!.profileImage!}',
                          )
                        ),
                      ),
                      const SizedBox(height : Dimensions.paddingSizeDefault),

                      Text(
                      '${profileController.profileInfo?.firstName ?? ''}  '
                          '${profileController.profileInfo?.lastName ?? ''}' ,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textBold.copyWith(
                          color: Theme.of(context).primaryColor, fontSize: Dimensions.fontSizeLarge,
                        ),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                      profileController.profileTypeIndex != 2 ?
                      Row( mainAxisSize: MainAxisSize.min, children: [
                        Text('${profileController.profileInfo!.avgRatting.toString()} ',),

                        const Icon(Icons.star_rounded, color: Colors.orange,
                          size: Dimensions.iconSizeSmall,
                        ),

                        const SizedBox(width: Dimensions.paddingSizeExtraSmall),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: Dimensions.paddingSizeExtraSmall,
                            horizontal: Dimensions.paddingSizeSmall,
                          ),
                          decoration: BoxDecoration(
                              color: Theme.of(context).primaryColor,
                              borderRadius: BorderRadius.circular(Dimensions.radiusSmall)
                          ),
                          child: Text('${profileController.levelModel?.data?.currentLevel?.name}',style: textRegular.copyWith(color: Theme.of(context).cardColor)),
                        ),
                      ]) :
                      const SizedBox(),

                      const SizedBox(height: Dimensions.paddingSizeExtraLarge),

                      profileController.profileTypeIndex == 0 ?
                      ProfileDetailsWidget() :
                      profileController.profileTypeIndex == 1 ?
                      ProfileLevelDetailsWidget() :
                      const SizedBox(),

                    ]),

                    if(
                    profileController.profileTypeIndex == 0
                    )
                      Positioned(
                        right: 0,top: 0,
                        child: InkWell(highlightColor: Colors.transparent, hoverColor: Colors.transparent,
                          splashColor: profileController.profileTypeIndex != 1 ? null : Colors.transparent,
                          onTap: (){

                              Get.to(()=> ProfileEditScreen(profileInfo: profileController.profileInfo));

                          },
                          child: Container(
                            padding: EdgeInsets.all(Dimensions.paddingSizeSmall),
                            decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                shape: BoxShape.circle
                            ),
                            child: Icon(Icons.edit,size: Dimensions.fontSizeDefault,color: Theme.of(context).primaryColor),
                          ),
                        ),
                      )
                  ])),
                ))
              ]),

              Positioned( top: 20,left: Dimensions.paddingSizeSmall,
                child: SizedBox(height: Get.find<LocalizationController>().isLtr? 45 : 50,
                  width: Get.width-Dimensions.paddingSizeDefault,
                  child: Center(
                    child: ListView.builder(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      scrollDirection: Axis.horizontal,
                      itemCount: profileController.profileType.length,
                      itemBuilder: (context, index){
                        if(!(Get.find<SplashController>().config!.levelStatus! == false && index == 1)){
                          return SizedBox(width: Get.width/2.3, child: ProfileTypeButtonWidget(
                            profileTypeName : profileController.profileType[index], index: index,
                          ));
                        }else{
                          return const SizedBox();
                        }
                      },
                    ),
                  ),
                ),
              ),
            ]);
          }),
        ),
      ),
    );
  }

}



