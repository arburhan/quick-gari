import 'package:get/get.dart';
import 'package:quick_gari/app/services/api_service.dart';
import 'package:quick_gari/app/utils/api_config.dart';

class ReturnController extends GetxController {
  bool isLoading = true;
  List<Map> data = [];

  @override
  void onInit() {
    getReturnList();
    super.onInit();
  }



  void getReturnList() async {
    data = await ApiService.getAllReturnTrip();
    isLoading = false;
    update();
  }

  void dataRefresh() async {
    isLoading = true;
    update();
    data = await ApiService.getAllReturnTrip();
    isLoading = false;
    update();
  }

  // Delete (server blocks it after booking/payment)
  void deleteReturn(String id) {
    Get.defaultDialog(
      title: "Delete",
      middleText: "Do you want to delete this Return Vehicle?",
      textCancel: "No",
      textConfirm: "Yes",
      onConfirm: () async {
        Get.back();
        final Map res = await ApiService.deleteTrip(Config.returnTripAPI, id);
        Get.snackbar("Delete", res["message"]?.toString() ?? "Failed");
        if (res["success"] == true) dataRefresh();
      },
    );
  }
}
