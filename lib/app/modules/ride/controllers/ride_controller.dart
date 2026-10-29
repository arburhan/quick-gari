import 'package:get/get.dart';
import 'package:quick_gari/app/config/app_config.dart';
import 'package:quick_gari/app/services/api_service.dart';
import 'package:quick_gari/app/utils/api_config.dart';

class RideController extends GetxController {
  bool isLoading = true;
  List<Map<String, dynamic>> dataList = [];

  // Inside RideController
  List get filteredList =>
      dataList.where((data) => data["status"] != "ACCEPTED").toList();

  @override
  void onInit() {
    //AppConfig().user.isCarOwner ? getAlluserList() : getUserRideList();
    dataRefresh();
    super.onInit();
  }

  void getUserRideList() async {
    dataList = await ApiService.getUserRideList();
    isLoading = false;
    update();
  }

  void dataRefresh() async {
    isLoading = true;
    update();
    dataList = AppConfig().user.isCarOwner
        ? await ApiService.getAllRideList()
        : await ApiService.getUserRideList();
    isLoading = false;
    update();
  }

  // Delete (booking/payment hoye gele server delete korte dibe na)
  void deleteRide(String id) {
    Get.defaultDialog(
      title: "Delete",
      middleText: "আপনি কি এই রাইড রিকোয়েস্ট ডিলিট করতে চান?",
      textCancel: "না",
      textConfirm: "হ্যাঁ",
      onConfirm: () async {
        Get.back();
        final Map res = await ApiService.deleteTrip(Config.rideAPI, id);
        Get.snackbar("Delete", res["message"]?.toString() ?? "Failed");
        if (res["success"] == true) dataRefresh();
      },
    );
  }

  void getAlluserList() async {
    dataList = await ApiService.getAllRideList();
    isLoading = false;
    update();
  }
}
