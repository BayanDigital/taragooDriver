import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/features/wallet/controllers/wallet_controller.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/images.dart';
import 'package:ride_sharing_user_app/util/styles.dart';
import 'package:ride_sharing_user_app/features/dashboard/controllers/bottom_menu_controller.dart';
import 'package:ride_sharing_user_app/features/dashboard/domain/models/navigation_model.dart';
import 'package:ride_sharing_user_app/features/home/screens/home_screen.dart';
import 'package:ride_sharing_user_app/features/profile/controllers/profile_controller.dart';
import 'package:ride_sharing_user_app/features/ride/controllers/ride_controller.dart';
import 'package:ride_sharing_user_app/features/trip/screens/trip_screen.dart';
import 'package:ride_sharing_user_app/features/wallet/screens/wallet_screen.dart';

import '../../profile/screens/profile_menu_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final PageStorageBucket bucket = PageStorageBucket();

  @override
  Widget build(BuildContext context) {
    Get.find<RideController>().updateRoute(true);
    final List<NavigationModel> item = [
      NavigationModel(
          name: 'homes'.tr,
          activeIcon: Images.homeActive,
          inactiveIcon: Images.homeOutline,
          screen: const HomeMenu()),
      NavigationModel(
          name: 'trips'.tr,
          activeIcon: Images.tripActive,
          inactiveIcon: Images.trip,
          screen: const TripHistoryMenu()),
      NavigationModel(
          name: 'profile'.tr,
          activeIcon: Images.profileActive,
          inactiveIcon: Images.profileOutline,
          screen: const ProfileMenuScreen()),
      NavigationModel(
          name: 'money'.tr,
          activeIcon: Images.moneyActive,
          inactiveIcon: Images.moneyOutline,
          screen: const WalletScreen()),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (res, val) async {
        if (Get.find<BottomMenuController>().currentTab != 0) {
          if (Get.find<ProfileController>().toggle) {
            Get.find<ProfileController>().toggleDrawer();
            Get.find<BottomMenuController>().setTabIndex(0);
          } else {
            if (Get.find<BottomMenuController>().currentTab == 3) {
              if (Get.find<WalletController>().walletTypeIndex == 0) {
                Get.find<BottomMenuController>().setTabIndex(0);
              } else {
                Get.find<WalletController>().moveToPreviousProfileType();
              }
            } else {
              Get.find<BottomMenuController>().setTabIndex(0);
            }
          }
          return;
        } else {
          if (Get.find<ProfileController>().toggle) {
            Get.find<ProfileController>().toggleDrawer();
          } else {
            Get.find<BottomMenuController>().exitApp();
          }
          return;
        }
      },
      child: GetBuilder<BottomMenuController>(builder: (menuController) {
        return SafeArea(
          top: false,
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            body: Stack(children: [
              PageStorage(
                  bucket: bucket,
                  child: item[menuController.currentTab].screen),
              Positioned(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding:
                      const EdgeInsets.all(Dimensions.paddingSizeDefault),
                      child: Container(
                        height: 65,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: Get.isDarkMode ?
                          Color(0xFF1C1F1F): Colors.white,                          boxShadow: [
                            BoxShadow(
                              offset: const Offset(0, 4),
                              blurRadius: 3,
                              color: Colors.black.withOpacity(0.1),
                            )
                          ],
                        ),
                        child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: generateBottomNavigationItems(
                                menuController, item)),
                      ),
                    ),
                  ))
            ]),
          ),
        );
      }),
    );
  }

  List<Widget> generateBottomNavigationItems(
      BottomMenuController menuController, List<NavigationModel> item) {
    List<Widget> items = [];
    for (int index = 0; index < item.length; index++) {
      items.add(Expanded(
          child: CustomMenuItem(
            isSelected: menuController.currentTab == index,
            name: item[index].name,
            activeIcon: item[index].activeIcon,
            inActiveIcon: item[index].inactiveIcon,
            onTap: () => menuController.setTabIndex(index),
          )));
    }
    return items;
  }
}

class CustomMenuItem extends StatelessWidget {
  final bool isSelected;
  final String name;
  final String activeIcon;
  final String inActiveIcon;
  final VoidCallback onTap;

  const CustomMenuItem({
    super.key,
    required this.isSelected,
    required this.name,
    required this.activeIcon,
    required this.inActiveIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          Container(
            height: 3,
            width: 25,
            decoration: BoxDecoration(
              color: isSelected ? Theme.of(context).primaryColor: Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 6),

          Image.asset(
            isSelected ? activeIcon : inActiveIcon,
            width: Dimensions.menuIconSize,
            height: Dimensions.menuIconSize,
            color: isSelected ?Theme.of(context).primaryColor: Colors.grey,
          ),
          const SizedBox(height: 4),


          Text(
            name.tr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textRegular.copyWith(
              color: isSelected ? Theme.of(context).primaryColor: Colors.grey,
              fontSize: Dimensions.fontSizeSmall,
            ),
          ),
        ],
      ),
    );
  }
}
