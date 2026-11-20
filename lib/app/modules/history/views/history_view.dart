import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:quick_gari/app/modules/yourtrip/views/mytrip_view.dart';

import '../controllers/history_controller.dart';

class HistoryView extends GetView<HistoryController> {
  const HistoryView({super.key});
  @override
  Widget build(BuildContext context) {
    // Notification / OTP dialog theke ashle Unverified tab e
    return DefaultTabController(
      length: 2,
      initialIndex: controller.focusTripId != null ? 1 : 0,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("History"),
          centerTitle: true,
          bottom: const TabBar(
            tabs: [
              Tab(text: "Verified"),
              Tab(text: "Unverified"),
            ],
          ),
          actions: [
            // Date/time onujayi sort: notun age (desc) / purono age (asc)
            Obx(
              () => IconButton(
                tooltip: controller.isAsc.value
                    ? "Oldest first"
                    : "Newest first",
                onPressed: () => controller.isAsc.toggle(),
                icon: Icon(
                  controller.isAsc.value
                      ? Icons.arrow_upward
                      : Icons.arrow_downward,
                ),
              ),
            ),
          ],
        ),
        body: TabBarView(children: [_tripList(true), _tripList(false)]),
      ),
    );
  }

  // OTP verified / unverified trip er list
  Widget _tripList(bool verified) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: RefreshIndicator(
        onRefresh: () async {
          await controller.fetchData();
        },
        child: Obx(() {
          if (controller.isLoading.value) {
            return Center(child: CircularProgressIndicator());
          }

          DateTime tripDate(Map<String, dynamic> item, String dateKey) =>
              DateTime.tryParse(item[dateKey] ?? "") ?? DateTime(0);

          // Sob trip eksathe, date onujayi sort
          final trips = <(DateTime, Widget, String?, bool)>[
            // Your Trip er card: OTP baki thakle History thekei verify
            for (final item in controller.dataRide)
              (
                tripDate(item, "startTime"),
                TripView.rideCard(
                  item: item,
                  isOwner: controller.isOwner,
                  tripType: "Ride",
                  refresh: controller.fetchData,
                  isHistory: true,
                ),
                item["_id"]?.toString(),
                item["rideOtpVerified"] == true,
              ),
            for (final item in controller.dataReturn)
              (
                tripDate(item, "startTime"),
                TripView.rideCard(
                  item: item,
                  isOwner: controller.isOwner,
                  tripType: "Return",
                  refresh: controller.fetchData,
                  isHistory: true,
                ),
                item["_id"]?.toString(),
                item["returnOtpVerified"] == true,
              ),
            for (final item in controller.dataSVehicle)
              (
                tripDate(item, "journeyStartedAt"),
                TripView.shareVehicleCard(
                  item: item,
                  isOwner: controller.isOwner,
                  refresh: controller.fetchData,
                  isHistory: true,
                ),
                item["_id"]?.toString(),
                item["bookingOtpVerified"] == true,
              ),
          ]..removeWhere((t) => t.$4 != verified);
          trips.sort(
            (a, b) => controller.isAsc.value
                ? a.$1.compareTo(b.$1)
                : b.$1.compareTo(a.$1),
          );
          // Notification theke ashle oi trip sobar upore
          final focusId = controller.focusTripId;
          final focusIndex = trips.indexWhere((t) => t.$3 == focusId);
          if (focusId != null && focusIndex > 0) {
            trips.insert(0, trips.removeAt(focusIndex));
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
            itemBuilder: (context, index) => trips[index].$3 == focusId
                ? Container(
                    // OTP baki trip ta chinhito
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: Colors.orange, width: 3),
                    ),
                    child: trips[index].$2,
                  )
                : trips[index].$2,
          );
        }),
      ),
    );
  }
}
