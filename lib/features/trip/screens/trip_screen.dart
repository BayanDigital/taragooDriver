
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/localization/localization_controller.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/features/profile/controllers/profile_controller.dart';
import 'package:ride_sharing_user_app/features/profile/screens/profile_menu_screen.dart';
import 'package:ride_sharing_user_app/features/trip/controllers/trip_controller.dart';
import 'package:ride_sharing_user_app/features/trip/widgets/trip_overview_widget.dart';
import 'package:ride_sharing_user_app/features/trip/widgets/trips_widget.dart';
import 'package:ride_sharing_user_app/common_widgets/app_bar_widget.dart';
import 'package:ride_sharing_user_app/common_widgets/zoom_drawer_context_widget.dart';
import 'package:ride_sharing_user_app/common_widgets/type_button_widget.dart';

import '../../../util/styles.dart';
import '../../notification/screens/notification_screen.dart';

class TripHistoryMenu extends GetView<ProfileController> {
  const TripHistoryMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(
      builder: (_) => TripHistoryScreen(),
    );
  }
}


class TripHistoryScreen extends StatefulWidget {
  const TripHistoryScreen({super.key});

  @override
  State<TripHistoryScreen> createState() => _TripHistoryScreenState();
}

class _TripHistoryScreenState extends State<TripHistoryScreen> {
  ScrollController scrollController = ScrollController();

  @override
  void initState() {
    Get.find<TripController>().getTripList(1, '', '', "ride_request", 'today', 'all');
    Get.find<TripController>().getTripOverView(Get.find<TripController>().selectedOverview);
    super.initState();
  }


  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        body: GetBuilder<TripController>(builder: (tripController) {
          return Stack(children: [
            Column(children: [
              Container(
                width: double.infinity,
                height: 80,
                decoration:  BoxDecoration(
                  color: Get.isDarkMode ?
                  Color(0xFF1C1F1F): Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black54,

                      offset: Offset(0, 1),
                      blurRadius: 9,
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 30.0,right: 20,left: 20),
                  child: Row(
                    children: [
                      Text( 'trip_history'.tr,style:  textSemiBold.copyWith(
                        fontSize: Dimensions.fontSizeExtraLarge,
                        color: Theme.of(context).primaryColor,
                      ),),
                      Spacer(),
                      IconButton(onPressed:(){Get.to(() => const NotificationScreen());}, icon: Icon(Icons.notifications_active_outlined,color: Theme.of(context).primaryColor,))
                    ],
                  ),
                ),

              ),



              const SizedBox(height: 80),

              tripController.activityTypeIndex == 0 ?
              TripsWidget(tripController: tripController, scrollController: scrollController) :
              TripOverviewWidget(tripController: tripController)
            ]),

            Positioned(
              top: 90,left: Dimensions.paddingSizeSmall,
              child: SizedBox(
                height: Get.find<LocalizationController>().isLtr ? 45 : 50,
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  scrollDirection: Axis.horizontal,
                  itemCount: tripController.activityTypeList.length,
                  itemBuilder: (context, index){
                    return SizedBox(width: Get.width/2.1,
                      child: TypeButtonWidget(
                        index: index,
                        name: tripController.activityTypeList[index],
                        selectedIndex: tripController.activityTypeIndex,
                        onTap: ()=> tripController.setActivityTypeIndex(index),
                      ),
                    );
                  },
                ),
              ),
            ),
          ]);
        }),
      ),
    );
  }
}
