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
                // Ongoing trip backend 2 min porjonto pathay, tarpor History te
                // Pay submit korlei dekhabe (online approve er age o).
                // Ride: pay er age "REQUESTED", reject hole "PENDING"
                item["status"] != "REQUESTED" &&
                item["status"] != "PENDING" &&
                !(DateTime.tryParse(
                      item[dateKey] ?? "",
                    )?.toLocal().isBefore(today) ??
                    false);

            DateTime tripDate(Map<String, dynamic> item, String dateKey) =>
                DateTime.tryParse(item[dateKey] ?? "") ?? DateTime(9999);

            // Sob trip eksathe, age jeta shuru hobe seta upore
            final trips = <(DateTime, Widget)>[
              for (final item in controller.dataRide)
                if (isActive(item, "startTime"))
                  (
                    tripDate(item, "startTime"),
                    rideCard(
                      item: item,
                      isOwner: isOwner,
                      tripType: "Ride",
                      refresh: controller.fetchData,
                    ),
                  ),
              for (final item in controller.dataReturn)
                if (isActive(item, "startTime"))
                  (
                    tripDate(item, "startTime"),
                    rideCard(
                      item: item,
                      isOwner: isOwner,
                      tripType: "Return",
                      refresh: controller.fetchData,
                    ),
                  ),
              for (final item in controller.dataSVehicle)
                if (isActive(item, "journeyStartedAt"))
                  (
                    tripDate(item, "journeyStartedAt"),
                    shareVehicleCard(
                      item: item,
                      isOwner: isOwner,
                      refresh: controller.fetchData,
                    ),
                  ),
            ]..sort((a, b) => a.$1.compareTo(b.$1));

            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            if (trips.isEmpty) {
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
              itemCount: trips.length,
              itemBuilder: (context, index) => trips[index].$2,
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
    bool isHistory = false,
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
      isHistory: isHistory,
    );
  }

  static DriverInfoContainer shareVehicleCard({
    required Map<String, dynamic> item,
    required bool isOwner,
    required Future<void> Function() refresh,
    bool isHistory = false,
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
      isHistory: isHistory,
    );
  }
}
