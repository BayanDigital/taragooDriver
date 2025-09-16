import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ride_sharing_user_app/common_widgets/app_bar_widget.dart';
import 'package:ride_sharing_user_app/features/location/controllers/location_controller.dart';
import 'package:ride_sharing_user_app/features/map/controllers/map_controller.dart';
import 'package:ride_sharing_user_app/features/map/widgets/custom_icon_card_widget.dart';
import 'package:ride_sharing_user_app/features/out_of_zone/controllers/out_of_zone_controller.dart';
import 'package:ride_sharing_user_app/theme/theme_controller.dart';
import 'package:ride_sharing_user_app/util/app_constants.dart';
import 'package:ride_sharing_user_app/util/images.dart';
import 'package:ride_sharing_user_app/features/home/screens/ride_list_screen.dart';
import 'package:ride_sharing_user_app/features/home/widgets/home_bottom_sheet_widget.dart';
import 'package:ride_sharing_user_app/features/home/widgets/home_referral_view_widget.dart';
import 'package:ride_sharing_user_app/features/home/widgets/refund_alert_bottomsheet.dart';
import 'package:ride_sharing_user_app/features/notification/screens/notification_screen.dart';
import 'package:ride_sharing_user_app/features/notification/widgets/notification_shimmer_widget.dart';
import 'package:ride_sharing_user_app/features/out_of_zone/controllers/out_of_zone_controller.dart';
import 'package:ride_sharing_user_app/features/out_of_zone/screens/out_of_zone_map_screen.dart';
import 'package:ride_sharing_user_app/features/profile/controllers/profile_controller.dart';
import 'package:ride_sharing_user_app/features/profile/screens/profile_screen.dart';
import 'package:ride_sharing_user_app/features/splash/controllers/splash_controller.dart';
import 'package:ride_sharing_user_app/helper/home_screen_helper.dart';
import 'package:ride_sharing_user_app/localization/localization_controller.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/images.dart';
import 'package:ride_sharing_user_app/features/home/widgets/add_vehicle_design_widget.dart';
import 'package:ride_sharing_user_app/features/home/widgets/my_activity_list_view_widget.dart';
import 'package:ride_sharing_user_app/features/home/screens/parcel_list_screen.dart';
import 'package:ride_sharing_user_app/features/home/widgets/ongoing_ride_card_widget.dart';
import 'package:ride_sharing_user_app/features/home/widgets/profile_info_card_widget.dart';
import 'package:ride_sharing_user_app/features/home/widgets/vehicle_pending_widget.dart';
import 'package:ride_sharing_user_app/features/profile/screens/profile_menu_screen.dart';
import 'package:ride_sharing_user_app/features/ride/controllers/ride_controller.dart';
import 'package:ride_sharing_user_app/common_widgets/app_bar_widget.dart';
import 'package:ride_sharing_user_app/common_widgets/sliver_delegate.dart';
import 'package:ride_sharing_user_app/common_widgets/zoom_drawer_context_widget.dart';
import 'package:ride_sharing_user_app/util/styles.dart';

import '../../../theme/theme_controller.dart';
import '../../../util/app_constants.dart';
import '../../location/controllers/location_controller.dart';
import '../../safety_setup/screens/safety_setup_screen.dart';


class HomeMenu extends GetView<ProfileController> {
  const HomeMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(
      builder: (_) =>  HomeScreen()
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  JustTheController rideShareToolTip = JustTheController();
  JustTheController parcelDeliveryToolTip = JustTheController();
  final ScrollController _scrollController = ScrollController();
  bool _isShowRideIcon = true;
  GoogleMapController? _mapController;
  Timer? _timer ;
  Set<Polygon> _polygons = {};
  Set<Polyline> _polyLine = {};
  List<LatLng> polygonLatLongs = [];
  Set<Marker> _markers = {};
  ByteData? byteData;
  Position? location;


  Future _loadData() async {
    polygonLatLongs = [];
    AssetBundle assetBundle = DefaultAssetBundle.of(context);

    await Future.forEach(Get.find<OutOfZoneController>().nearestZone, (v){
      polygonLatLongs.add(LatLng(v.latitude, v.longitude));
    });

    _polygons.add(Polygon(
      polygonId: const PolygonId("0"),
      points: polygonLatLongs,
      fillColor: Colors.green.withValues(alpha: 0.15),
      strokeColor: Colors.green,
      strokeWidth: 0,
    ));

    _polyLine.add(Polyline(
        polylineId: const PolylineId('id'),
        points: polygonLatLongs,
        color: Colors.green,
        width: 2,
        patterns: [
          PatternItem.dash(10),
          PatternItem.gap(8),
        ]
    ));

    location = await Geolocator.getCurrentPosition(locationSettings: LocationSettings(accuracy: LocationAccuracy.high));


    byteData = await assetBundle.load(Images.carTop);
    _markers.add(Marker(
        markerId: const MarkerId('marker id'),
        position: LatLng(location!.latitude, location!.longitude),
        icon: BitmapDescriptor.bytes(byteData!.buffer.asUint8List(), width: 70 )
    ));

    _timer = Timer.periodic(const Duration(seconds: 10), (_) async{
      _markers = {};
      location = await Geolocator.getCurrentPosition(
          locationSettings: LocationSettings(accuracy: LocationAccuracy.high,timeLimit: const Duration(seconds: 1))
      );

      _markers.add(Marker(
          markerId: const MarkerId('marker id'),
          position: LatLng(location!.latitude, location!.longitude),
          icon: BitmapDescriptor.bytes(byteData!.buffer.asUint8List(), width: 70)
      ));

      if(!(Get.find<OutOfZoneController>().nearestZone[0].latitude == polygonLatLongs[0].latitude)){
        _polygons = {};
        _polyLine = {};
        polygonLatLongs = [];
        Get.find<OutOfZoneController>().nearestZone.forEach((v){
          polygonLatLongs.add(LatLng(v.latitude, v.longitude));
        });
        _polygons.add(
          Polygon(
            polygonId: const PolygonId("polyGoneId"),
            points: polygonLatLongs,
            fillColor: Colors.green.withValues(alpha: 0.15),
            strokeColor: Colors.green,
            strokeWidth: 0,
          ),
        );
        _polyLine.add(
          Polyline(
              polylineId: const PolylineId('polyLineId'),
              points: polygonLatLongs,
              color: Colors.green,
              width: 2,
              patterns: [
                PatternItem.dash(10),
                PatternItem.gap(8),
              ]
          ),
        );

        _setMapBounds();
      }

      setState(() {});
    });
  }


  @override
  void dispose() {
    _mapController?.dispose();
    _timer?.cancel();
    rideShareToolTip.dispose();
    parcelDeliveryToolTip.dispose();
    _scrollController.dispose();
    super.dispose();
  }


  @override
  void initState() {

    _scrollController.addListener((){
      if(_scrollController.offset > 20){
        setState(() {
          _isShowRideIcon = false;
        });
      }else{
        setState(() {
          _isShowRideIcon = true;
        });
      }
    });


    loadData();
    super.initState();
  }



  Future<void> loadData() async{
    final RideController rideController = Get.find<RideController>();

    Get.find<ProfileController>().getCategoryList(1);
    Get.find<ProfileController>().getProfileInfo();
    Get.find<ProfileController>().getDailyLog();
    rideController.getLastRideDetail();

    await loadOngoingList();

    Get.find<ProfileController>().getProfileLevelInfo();
    if(rideController.ongoingRideList != null){
      HomeScreenHelper().ongoingLastRidePusherImplementation();
    }

    if(rideController.parcelListModel?.data != null){
      HomeScreenHelper().ongoingParcelListPusherImplementation();
    }

    await rideController.getPendingRideRequestList(1,limit: 100);
    if(rideController.getPendingRideRequestModel != null){
      HomeScreenHelper().pendingListPusherImplementation();
    }

    if(Get.find<ProfileController>().profileInfo?.vehicle == null  &&
        Get.find<ProfileController>().isFirstTimeShowBottomSheet){

      Get.find<ProfileController>().updateFirstTimeShowBottomSheet(false);
      showModalBottomSheet(
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        context: Get.context!,
        isDismissible: false,
        builder: (_) => const HomeBottomSheetWidget(),
      );
    }

    HomeScreenHelper().checkMaintanenceMode();
  }


  Future loadOngoingList() async {
    final RideController rideController = Get.find<RideController>();
    final SplashController splashController = Get.find<SplashController>();

    await rideController.getOngoingParcelList();
    await rideController.ongoingTripList();
    Map<String, dynamic>? lastRefundData = splashController.getLastRefundData();

    bool isShowBottomSheet = ((rideController.ongoingRideList?.length ?? 0) == 0) && ((rideController.parcelListModel?.totalSize ?? 0) == 0 ) && lastRefundData != null;

    if(isShowBottomSheet) {
      await showModalBottomSheet(context: Get.context!, builder: (ctx)=> RefundAlertBottomSheet(
        title: lastRefundData['title'],
        description: lastRefundData['body'],
        tripId: lastRefundData['ride_request_id'],
      ));

      /// Removes the last refund data by setting it to null.
      splashController.addLastReFoundData(null);

    }
  }


  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: Theme.of(context).primaryColor,
      onRefresh: () async{
        Get.find<ProfileController>().getProfileInfo();
      },
      child: Scaffold(


          body: Stack(children: [
            Container(
              width: double.infinity,
              height: 80,
              decoration: BoxDecoration(
                color: Get.isDarkMode ?
                Color(0xFF1C1F1F): Colors.white,
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black54,

                    offset: Offset(0, 2),
                    blurRadius: 9,
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: 30.0,right: 20,left: 20),
                child: Row(
                  children: [
                    Text( 'dashboard'.tr,style:  textSemiBold.copyWith(
                        fontSize: Dimensions.fontSizeExtraLarge,
                        color: Theme.of(context).primaryColor,
                      ),),
                    Spacer(),
                    IconButton(onPressed:(){Get.to(() => const NotificationScreen());}, icon: Icon(Icons.notifications_active_outlined,color: Theme.of(context).primaryColor,))
                  ],
                ),
              ),

            ),

            CustomScrollView(
              controller: _scrollController,
                slivers: [
                  SliverPersistentHeader(pinned: true, delegate: SliverDelegate(
                  height: GetPlatform.isIOS ? 150 : 120,
                  child: Column(children: [

                  ])
              )),
                  SliverToBoxAdapter(child:  GetBuilder<RiderMapController>(builder: (riderMapController) {
                     return   GetBuilder<RideController>(builder: (rideController) {
                    return
                      Container(
                      height: 400,
                      child:
                      GoogleMap(
                        style: Get.isDarkMode ? Get.find<ThemeController>().darkMap :
                        Get.find<ThemeController>().lightMap,
                        initialCameraPosition:  CameraPosition(
                          target:  (rideController.tripDetail != null &&
                              rideController.tripDetail!.pickupCoordinates != null) ?
                          LatLng(
                            rideController.tripDetail!.pickupCoordinates!.coordinates![1],
                            rideController.tripDetail!.pickupCoordinates!.coordinates![0],
                          ) : Get.find<LocationController>().initialPosition,
                          zoom: 16,
                        ),
                        onMapCreated: (GoogleMapController controller) async {
                          riderMapController.mapController = controller;
                          if(riderMapController.currentRideState.name != 'initial'){
                            if(riderMapController.currentRideState.name == 'accepted' || riderMapController.currentRideState.name == 'ongoing'){
                              Get.find<RideController>().remainingDistance(Get.find<RideController>().tripDetail!.id!,mapBound: true);
                            }else{
                              riderMapController.getPickupToDestinationPolyline();}
                          }
                          _mapController = controller;
                        },
                        onCameraMove: (CameraPosition cameraPosition) {
                        },
                        onCameraIdle: () {

                        },
                        minMaxZoomPreference: const MinMaxZoomPreference(0, AppConstants.mapZoom),
                        markers: Set<Marker>.of(riderMapController.markers),
                        polylines: riderMapController.polylines,
                        zoomControlsEnabled: false,
                        compassEnabled: false,
                        trafficEnabled: riderMapController.isTrafficEnable,
                        indoorViewEnabled: true,
                        mapToolbarEnabled: true,
                      ),
                    ) ;
                  });}),),

                  SliverToBoxAdapter(child: GetBuilder<ProfileController>(builder: (profileController) {
                return profileController.profileInfo != null ?
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const SizedBox(height: 10.0),

                  if(profileController.profileInfo?.vehicle != null &&
                      profileController.profileInfo?.vehicle?.vehicleRequestStatus == 'approved'
                  )
                    GetBuilder<RideController>(builder: (rideController) {
                      return const OngoingRideCardWidget();
                    }),

                  if(profileController.profileInfo?.vehicle == null)
                    const AddYourVehicleWidget(),


                  GetBuilder<OutOfZoneController>(builder: (outOfZoneController){
                    return outOfZoneController.isDriverOutOfZone ?
                    InkWell(
                      onTap: ()=> Get.to(()=> const OutOfZoneMapScreen()),
                      child: Container(
                        padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                        margin: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall, horizontal: Dimensions.paddingSizeDefault),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                            color: Theme.of(context).colorScheme.tertiaryContainer.withValues(alpha: 0.1)
                        ),
                        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Row(children: [
                            Icon(Icons.warning,size: 24,color: Theme.of(context).colorScheme.error),
                            const SizedBox(width: Dimensions.paddingSizeDefault),

                            Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
                              Text('you_are_out_of_zone'.tr,style: textBold.copyWith(fontSize: Dimensions.fontSizeSmall)),

                              Text('to_get_request_must'.tr,style: textRegular.copyWith(fontSize: 10,color: Theme.of(context).primaryColor))
                            ])
                          ]),

                          Image.asset(Images.homeOutOfZoneIcon,height: 30,width: 30)
                        ]),
                      ),
                    ) :
                    const SizedBox();
                  }),

                  if(profileController.profileInfo?.vehicle != null &&
                      (profileController.profileInfo?.vehicle?.vehicleRequestStatus == 'pending' || profileController.profileInfo?.vehicle?.vehicleRequestStatus == 'denied')
                  )
                    VehiclePendingWidget(),

                  if(Get.find<ProfileController>().profileInfo?.vehicle != null)
                  //  const MyActivityListViewWidget(),
                  const SizedBox(height: Dimensions.paddingSizeDefault),

                  if(Get.find<SplashController>().config?.referralEarningStatus ?? false)
                    const HomeReferralViewWidget(),

                  const SizedBox(height: 100),
                ]) :
                const NotificationShimmerWidget();
              }))
                ]
            ),

            Positioned(
              top: 70,left: 0,right: 0,
              child: GetBuilder<ProfileController>(builder: (profileController) {
                return GestureDetector(
                    onTap: (){
                      Get.to(()=> const ProfileScreen());
                    },
                    child: ProfileStatusCardWidget(profileController: profileController));
              }),
            ),
          ]),

          floatingActionButton: GetBuilder<RideController>(builder: (rideController) {
            int ridingCount = rideController.ongoingRideList?.length ?? 0;
            int parcelCount = rideController.parcelListModel?.totalSize ?? 0;

            if(Get.find<SplashController>().isShowToolTips){
              showToolTips(ridingCount,parcelCount);
            }

            return Column(mainAxisSize: MainAxisSize.min, children: [
              parcelCount > 0 && _isShowRideIcon ?
              Padding(
                padding: EdgeInsets.only(bottom: (ridingCount == 0) ? Get.height * 0.08 : 0),
                child: JustTheTooltip(
                  backgroundColor: Get.isDarkMode ?
                  Theme.of(context).primaryColor :
                  Theme.of(context).textTheme.bodyMedium!.color,
                  controller: parcelDeliveryToolTip,
                  preferredDirection: AxisDirection.right,
                  tailLength: 10,
                  tailBaseWidth: 20,
                  content: Container(width: 150,
                    padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                    child: Text(
                      'parcel_delivery'.tr,
                      style: textRegular.copyWith(
                        color: Colors.white, fontSize: Dimensions.fontSizeDefault,
                      ),
                    ),
                  ),
                  child: InkWell(
                    onTap: ()=> Get.to(()=> const ParcelListScreen(title: 'ongoing_parcel_list')),
                    child: Stack(children: [
                      Container(height: 38,width: 38,
                        padding: EdgeInsets.all(Dimensions.paddingSizeSmall),
                        margin: EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Theme.of(context).primaryColor
                        ),
                        child: Image.asset(Images.parcelDeliveryIcon),
                      ),

                      Positioned(
                        child: Container(height: 20,width: 20,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Theme.of(context).cardColor
                          ),

                          child: Center(
                            child: Container(height: 18,width: 18,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Theme.of(context).colorScheme.error
                              ),
                              child: Center(child: Text(
                                '${rideController.parcelListModel?.totalSize}',
                                style: textRegular.copyWith(color: Theme.of(context).cardColor,fontSize: Dimensions.fontSizeSmall),
                              )),
                            ),
                          ),
                        ),
                      )
                    ]),
                  ),
                ),
              ) :
              const SizedBox(),
              const SizedBox(height: Dimensions.paddingSizeSmall),

              ridingCount > 0 && _isShowRideIcon ?
              Padding(
                padding: EdgeInsets.only(bottom: Get.height * 0.08),
                child: JustTheTooltip(
                  backgroundColor: Get.isDarkMode ?
                  Theme.of(context).primaryColor :
                  Theme.of(context).textTheme.bodyMedium!.color,
                  controller: rideShareToolTip,
                  preferredDirection: AxisDirection.right,
                  tailLength: 10,
                  tailBaseWidth: 20,
                  content: Container(width: 100,
                    padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                    child: Text(
                      'ride_share'.tr,
                      style: textRegular.copyWith(
                        color: Colors.white, fontSize: Dimensions.fontSizeDefault,
                      ),
                    ),
                  ),
                  child: InkWell(
                    onTap: ()=> Get.to(()=> RideListScreen()),
                    child: Image.asset(Images.rideShareIcon,height: 60,width: 60),
                  ),
                ),
              ) :
              const SizedBox(),
            ]);

          })
      ),
    );
  }

  void showToolTips(int ridingCount, int parcelCount){
    WidgetsBinding.instance.addPostFrameCallback((_){
      Future.delayed(const Duration(seconds: 1)).then((_){
        if(ridingCount > 0 && _isShowRideIcon){
          rideShareToolTip.showTooltip();
          Get.find<SplashController>().hideToolTips();
          Future.delayed(const Duration(seconds: 5)).then((_){
            rideShareToolTip.hideTooltip();
          });
        }

        if(parcelCount > 0 && _isShowRideIcon){
          parcelDeliveryToolTip.showTooltip();
          Get.find<SplashController>().hideToolTips();
          Future.delayed(const Duration(seconds: 5)).then((_){
            parcelDeliveryToolTip.hideTooltip();
          });
        }

      });
    });
  }
  void _setMapBounds() async{
    LatLngBounds bounds = _getPolygonAndPointBounds(LatLng(location!.latitude, location!.longitude), polygonLatLongs);
    LatLng centerBounds = LatLng(
      (bounds.northeast.latitude + bounds.southwest.latitude)/2,
      (bounds.northeast.longitude + bounds.southwest.longitude)/2,
    );
    zoomToFit(_mapController, bounds, centerBounds, 0);
  }

  Future<void> zoomToFit(GoogleMapController? controller, LatLngBounds? bounds, LatLng centerBounds, double bearing, {double padding = 0.2}) async {
    bool keepZoomingOut = true;
    while(keepZoomingOut) {
      final LatLngBounds screenBounds = await controller!.getVisibleRegion();
      if(fits(bounds!, screenBounds)) {
        keepZoomingOut = false;
        final double zoomLevel = await controller.getZoomLevel() - padding;
        controller.moveCamera(CameraUpdate.newCameraPosition(CameraPosition(
          target: centerBounds,
          zoom: zoomLevel,
          bearing: bearing,
        )));
        break;
      }
      else {
        // Zooming out by 0.1 zoom level per iteration
        final double zoomLevel = await controller.getZoomLevel() - 0.1;
        controller.moveCamera(CameraUpdate.newCameraPosition(CameraPosition(
          target: centerBounds,
          zoom: zoomLevel,
        )));
      }
    }
  }

  bool fits(LatLngBounds fitBounds, LatLngBounds screenBounds) {
    final bool northEastLatitudeCheck = screenBounds.northeast.latitude >= fitBounds.northeast.latitude;
    final bool northEastLongitudeCheck = screenBounds.northeast.longitude >= fitBounds.northeast.longitude;

    final bool southWestLatitudeCheck = screenBounds.southwest.latitude <= fitBounds.southwest.latitude;
    final bool southWestLongitudeCheck = screenBounds.southwest.longitude <= fitBounds.southwest.longitude;

    return northEastLatitudeCheck && northEastLongitudeCheck && southWestLatitudeCheck && southWestLongitudeCheck;
  }

  LatLngBounds _getPolygonAndPointBounds(LatLng point, List<LatLng> polygon) {
    double minLat = point.latitude;
    double minLng = point.longitude;
    double maxLat = point.latitude;
    double maxLng = point.longitude;

    for (LatLng coord in polygon) {
      if (coord.latitude < minLat) minLat = coord.latitude;
      if (coord.latitude > maxLat) maxLat = coord.latitude;
      if (coord.longitude < minLng) minLng = coord.longitude;
      if (coord.longitude > maxLng) maxLng = coord.longitude;
    }
    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

}





