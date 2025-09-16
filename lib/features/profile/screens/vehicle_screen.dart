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


class VehicleScreen extends StatefulWidget {
  const VehicleScreen({super.key});

  @override
  State<VehicleScreen> createState() => _VehicleScreenState();
}

class _VehicleScreenState extends State<VehicleScreen> {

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
                boxShadow: [
                  BoxShadow(
                    color: Colors.black54,
                    offset: Offset(0, 2),
                    blurRadius: 9,
                  ),
                ],
              ),
              child: AppBar(
                title: Text( 'vehicle_info'.tr,style:  textSemiBold.copyWith(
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
                    Dimensions.paddingSizeDefault, 10,
                    Dimensions.paddingSizeDefault,0,
                  ),
                  child: SingleChildScrollView(child: Stack(children: [
                    Column(children: [
                      Container(

                        decoration: BoxDecoration(
                          border: Border.all(color: Theme.of(context).hintColor.withValues(alpha: .25),width: .5),
                          borderRadius: BorderRadius.circular(40),
                        ),
                        child: ClipRRect(borderRadius: BorderRadius.circular(40),
                          child:
                          profileController.profileInfo!.vehicle != null ?
                          ImageWidget(width: 80,height: 80,
                            image:
                            '${Get.find<SplashController>().config!.imageBaseUrl!.vehicleCategory}/''${
                                profileController.profileInfo!.vehicle!.category!.image}',
                          ) :
                          const SizedBox(),
                        ),
                      ),
                      const SizedBox(height : Dimensions.paddingSizeDefault),

                      Text(
                      '${profileController.profileInfo?.vehicle?.brand?.name ?? ''} ${
                          profileController.profileInfo?.vehicle?.model?.name ?? ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textBold.copyWith(
                          color: Theme.of(context).primaryColor, fontSize: Dimensions.fontSizeLarge,
                        ),
                      ),




                      const SizedBox(height: Dimensions.paddingSizeExtraLarge),


                      VehicleDetailsWidget()

                    ]),

                    if(
                    profileController.profileTypeIndex == 0 ||
                        (profileController.profileTypeIndex == 2 && profileController.profileInfo?.vehicle?.brand?.name != null)
                    )
                      Positioned(
                        right: 0,top: 0,
                        child: InkWell(highlightColor: Colors.transparent, hoverColor: Colors.transparent,
                          splashColor: profileController.profileTypeIndex != 1 ? null : Colors.transparent,
                          onTap: (){


                              Get.to(()=> VehicleAddScreen(vehicleInfo:profileController.profileInfo?.vehicle));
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

            ]);
          }),
        ),
      ),
    );
  }

}



