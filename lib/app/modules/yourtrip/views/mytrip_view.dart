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
            final rides = controller.dataRide
                .where((item) => item["payment"] == "APPROVED")
                .toList();
            final returns = controller.dataReturn
                .where((item) => item["payment"] == "APPROVED")
                .toList();
            final shareVehicles = controller.dataSVehicle
                .where((item) => item["payment"] == "APPROVED")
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
                  return _rideCard(
                    item: item,
                    isOwner: isOwner,
                    tripType: "Ride",
                    refresh: controller.fetchData,
                  );
                }

                if (index < rides.length + returns.length) {
                  final item = returns[index - rides.length];
                  return _rideCard(
                    item: item,
                    isOwner: isOwner,
                    tripType: "Return",
                    refresh: controller.fetchData,
                  );
                }

                final item =
                    shareVehicles[index - rides.length - returns.length];
                return _shareVehicleCard(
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

  Widget _rideCard({
    required Map<String, dynamic> item,
    required bool isOwner,
    required String tripType,
    required Future<void> Function() refresh,
  }) {
    final String personKey = isOwner ? "user" : "driver";

    return DriverInfoContainer(
      refresh: refresh,
      tripType: tripType,
      name: item[personKey]?["name"] ?? "N/A",
      phone: item[personKey]?["phoneNumber"] ?? "N/A",
      image: item[personKey]?["avatar"] ?? "N/A",
      vehicleName: item["car"]?["carName"] ?? "N/A",
      fare: item["fare"]?.toString() ?? "0",
      startPoint: item["startLocation"] ?? "N/A",
      endPoint: item["endLocation"] ?? "N/A",
      carImage: item["car"]?["features"]?["images"]?[0] ?? "N/A",
      id: item["_id"] ?? "N/A",
      driverID: isOwner
          ? (item["user"]?["_id"] ?? "N/A")
          : (item["driver"]?["_id"] ?? "N/A"),
      status: item["status"] ?? "N/A",
      date: item["startTime"] ?? DateTime.now().toString(),
      isVerified: item["rideOtpVerified"] ?? false,
      isPaymentComplete: true,
    );
  }

  Widget _shareVehicleCard({
    required Map<String, dynamic> item,
    required bool isOwner,
    required Future<void> Function() refresh,
  }) {
    final String personKey = isOwner ? "passenger" : "driver";
    final String pickupStop = item["pickupStop"] ?? "N/A";
    final String dropStop = item["dropStop"] ?? "N/A";

    return DriverInfoContainer(
      refresh: refresh,
      tripType: "Share Vehicle",
      name: item[personKey]?["name"] ?? "N/A",
      phone: item[personKey]?["phoneNumber"] ?? "N/A",
      image: item[personKey]?["avatar"] ?? "N/A",
      vehicleName: item["shareVehicle"]?["vehicle"]?["carName"] ?? "N/A",
      fare: item["totalPrice"]?.toString() ?? "0",
      startPoint: pickupStop.isEmpty
          ? "N/A"
          : "${pickupStop[0].toUpperCase()}${pickupStop.substring(1)}",
      endPoint: dropStop.isEmpty
          ? "N/A"
          : "${dropStop[0].toUpperCase()}${dropStop.substring(1)}",
      carImage: item["shareVehicle"]?["vehicle"]?["images"]?[0] ?? "N/A",
      id: item["_id"] ?? "N/A",
      driverID: isOwner
          ? item["driver"] ?? "N/A"
          : item["driver"]?["_id"] ?? "N/A",
      passengerID: item[personKey]?["userId"],
      status: item["status"] ?? "N/A",
      date: item["journeyStartedAt"] ?? "N/A",
      isVerified: item["bookingOtpVerified"] ?? false,
      isPaymentComplete: true,
    );
  }
}
