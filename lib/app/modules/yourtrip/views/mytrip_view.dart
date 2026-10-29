import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:quick_gari/app/config/app_config.dart';
import 'package:quick_gari/app/widgets/driver_info_page.dart';

import '../controllers/mytrip_controller.dart';

class TripView extends GetView<WalletController> {
  const TripView({super.key});

  @override
  Widget build(BuildContext context) {
    final WalletController controller = Get.put(WalletController());
    final bool isOwner = AppConfig().user.isCarOwner;

    return Scaffold(
      appBar: AppBar(title: const Text("Your Trip"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: RefreshIndicator(
          onRefresh: controller.fetchData,
          child: Obx(() {
            final today = DateUtils.dateOnly(DateTime.now());
            bool isActive(Map<String, dynamic> item, String dateKey) =>
                // Cash booking approve er age o dekhabe
                (item["payment"] == "APPROVED" ||
                    item["paymentMethod"] == "cash") &&
                !(DateTime.tryParse(
                      item[dateKey] ?? "",
                    )?.toLocal().isBefore(today) ??
                    false);

            final rides = controller.dataRide
                .where((item) => isActive(item, "startTime"))
                .toList();
            final returns = controller.dataReturn
                .where((item) => isActive(item, "startTime"))
                .toList();
            final shareVehicles = controller.dataSVehicle
                .where((item) => isActive(item, "journeyStartedAt"))
                .toList();
            final int itemCount =
                rides.length + returns.length + shareVehicles.length;

            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            if (itemCount == 0) {
              return CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: const [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: Text("No Ride")),
                  ),
                ],
              );
            }

            return ListView.builder(
              itemCount: itemCount,
              itemBuilder: (context, index) {
                if (index < rides.length) {
                  final item = rides[index];
                  return rideCard(
                    item: item,
                    isOwner: isOwner,
                    tripType: "Ride",
                    refresh: controller.fetchData,
                  );
                }

                if (index < rides.length + returns.length) {
                  final item = returns[index - rides.length];
                  return rideCard(
                    item: item,
                    isOwner: isOwner,
                    tripType: "Return",
                    refresh: controller.fetchData,
                  );
                }

                final item =
                    shareVehicles[index - rides.length - returns.length];
                return shareVehicleCard(
                  item: item,
                  isOwner: isOwner,
                  refresh: controller.fetchData,
                );
              },
            );
          }),
        ),
      ),
    );
  }

  static DriverInfoContainer rideCard({
    required Map<String, dynamic> item,
    required bool isOwner,
    required String tripType,
    required Future<void> Function() refresh,
  }) {
    final String personKey = isOwner
        ? (tripType == "Return" ? "passenger" : "user")
        : "driver";
    // Not populated person comes as id string
    final Map<String, dynamic> person = item[personKey] is Map
        ? Map<String, dynamic>.from(item[personKey])
        : {"_id": item[personKey]};

    return DriverInfoContainer(
      refresh: refresh,
      tripType: tripType,
      name: person["name"] ?? "N/A",
      phone: person["phoneNumber"] ?? "N/A",
      image: person["avatar"] ?? "N/A",
      vehicleName: item["car"]?["carName"] ?? "N/A",
      fare: item["fare"]?.toString() ?? "0",
      startPoint: item["startLocation"] ?? "N/A",
      endPoint: item["endLocation"] ?? "N/A",
      carImage: item["car"]?["features"]?["images"]?[0] ?? "N/A",
      id: item["_id"] ?? "N/A",
      driverID: person["_id"]?.toString() ?? "N/A",
      status: item["status"] ?? "N/A",
      date: item["startTime"] ?? DateTime.now().toString(),
      isVerified:
          item[tripType == "Return" ? "returnOtpVerified" : "rideOtpVerified"] ==
          true,
      isPaymentComplete: item["payment"] == "APPROVED",
      isCash: item["paymentMethod"] == "cash",
    );
  }

  static DriverInfoContainer shareVehicleCard({
    required Map<String, dynamic> item,
    required bool isOwner,
    required Future<void> Function() refresh,
  }) {
    final Map<String, dynamic> passenger = Map<String, dynamic>.from(
      item["passenger"] ?? {},
    );
    final Map<String, dynamic> shareVehicle = Map<String, dynamic>.from(
      item["shareVehicle"] ?? {},
    );
    final Map<String, dynamic> owner = shareVehicle["carOwner"] is Map
        ? Map<String, dynamic>.from(shareVehicle["carOwner"])
        : {
            "_id": shareVehicle["carOwner"],
            "name": shareVehicle["vehicle"]?["driverName"],
          };
    final Map<String, dynamic> person = isOwner ? passenger : owner;
    final String pickupStop = item["pickupStop"] ?? "N/A";
    final String dropStop = item["dropStop"] ?? "N/A";

    return DriverInfoContainer(
      refresh: refresh,
      tripType: "Share Vehicle",
      name: person["name"] ?? "N/A",
      phone: person["phoneNumber"] ?? "N/A",
      image: person["avatar"] ?? "N/A",
      vehicleName: shareVehicle["vehicle"]?["carName"] ?? "N/A",
      fare: item["totalPrice"]?.toString() ?? "0",
      startPoint: pickupStop.isEmpty
          ? "N/A"
          : "${pickupStop[0].toUpperCase()}${pickupStop.substring(1)}",
      endPoint: dropStop.isEmpty
          ? "N/A"
          : "${dropStop[0].toUpperCase()}${dropStop.substring(1)}",
      carImage: shareVehicle["vehicle"]?["images"]?[0] ?? "N/A",
      id: item["_id"] ?? "N/A",
      verificationId: shareVehicle["_id"] ?? "N/A",
      driverID: isOwner
          ? (passenger["userId"]?.toString() ?? "N/A")
          : (owner["_id"]?.toString() ?? "N/A"),
      passengerID: passenger["userId"]?.toString(),
      status: item["status"] ?? "N/A",
      date: item["journeyStartedAt"] ?? "N/A",
      isVerified: item["bookingOtpVerified"] == true,
      isPaymentComplete: item["payment"] == "APPROVED",
      isCash: item["paymentMethod"] == "cash",
    );
  }
}
