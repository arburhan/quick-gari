import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:quick_gari/app/config/app_config.dart';
import 'package:quick_gari/app/modules/my_vehicle/controllers/my_vehicle_controller.dart';
import 'package:quick_gari/app/modules/navbar/controllers/navbar_controller.dart';
import 'package:quick_gari/app/routes/app_pages.dart';
import 'package:quick_gari/app/services/api_service.dart';
import 'package:quick_gari/app/widgets/due_charge_view.dart';
import 'package:quick_gari/app/widgets/due_dot.dart';

class MenuView extends GetView<NavbarController> {
  const MenuView({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AppConfig().user.obs;
    final setting = AppConfig().settings;

    return Material(
      //width: MediaQuery.of(context).size.width * .75,
      color: Colors.white,
      borderRadius: const BorderRadius.only(
        topRight: Radius.circular(80),
        bottomRight: Radius.circular(80),
      ),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            Stack(
              children: [
                Center(
                  child: Obx(
                    () => Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundImage: NetworkImage(user.value.avatar),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          user.value.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          user.value.email,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          user.value.isCarOwner ? "Car Owner" : "User",
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),

                Positioned(
                  right: 0,
                  child: IconButton(
                    onPressed: () => controller.closeDrawer(),
                    icon: const Icon(Icons.close),
                    iconSize: 30,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            Obx(() {
              final request = setting.value.carRegistrationRequest;
              if (request == null) {
                return _menuItem(
                  Icons.app_registration,
                  "Register Your Vehicle",
                  route: Routes.REGISTER_VEHICLE,
                );
              }
              if (request == true) {
                return _menuItem(
                  Icons.car_rental,
                  "My Vehicle",
                  route: Routes.MY_VEHICLE,
                );
              }
              return _pendingRequest();
            }),

            // Cash trip er charge admin ke pay
            if (AppConfig().user.isCarOwner)
              ListTile(
                leading: const Icon(Icons.receipt_long, size: 22),
                title: const Text("Due Charge", style: TextStyle(fontSize: 16)),
                trailing: Obx(
                  () => AppConfig().hasDueCharge.value
                      ? const DueDot()
                      : const SizedBox.shrink(),
                ),
                onTap: () {
                  Get.to(() => const DueChargeView());
                  controller.closeDrawer();
                },
              ),

            //_menuItem(Icons.report_problem_outlined, "Complain"),

            _menuItem(Icons.history, "History", route: Routes.HISTORY),

            _menuItem(Icons.info_outline, "About Us", route: Routes.ABOUT_US),

            // _menuItem(
            //   Icons.settings_outlined,
            //   "Settings",
            // ),
            _menuItem(
              Icons.help_outline,
              "Help & Support",
              route: Routes.HELP_SUPPORT,
            ),

            const Spacer(),

            ListTile(
              leading: const Icon(
                Icons.delete_outline,
                size: 22,
                color: Colors.red,
              ),
              title: const Text(
                "Delete Account",
                style: TextStyle(fontSize: 16, color: Colors.red),
              ),
              onTap: _deleteAccount,
            ),

            ListTile(
              leading: const Icon(Icons.logout, size: 22),
              title: const Text("Log Out", style: TextStyle(fontSize: 16)),
              onTap: () async{
                await controller.unInit();
                Get.offAllNamed(Routes.AUTH, arguments: {"isInit": false});
              },
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Vehicle registration request admin approve korar age
  Widget _pendingRequest() {
    // tap korle Update / Cancel button dekhabe
    return ExpansionTile(
      leading: const Icon(Icons.pending_outlined, size: 22),
      title: const Text("Request Pending", style: TextStyle(fontSize: 16)),
      subtitle: const Text("Tap to update or cancel your request"),
      shape: const Border(),
      collapsedShape: const Border(),
      childrenPadding: const EdgeInsets.only(left: 56),
      expandedAlignment: Alignment.centerLeft,
      children: [
        Wrap(
          spacing: 4,
          children: [
            TextButton(
              onPressed: _updateRequest,
              child: const Text("Update Details"),
            ),
            TextButton(
              onPressed: _cancelRequest,
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text("Cancel Request"),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _updateRequest() async {
    final res = await ApiService.getCarByUserId();
    final car = res["data"];
    if (car == null) {
      Get.snackbar("Error", "Could not load vehicle details");
      return;
    }
    controller.closeDrawer();
    Get.toNamed(
      Routes.REGISTER_VEHICLE,
      arguments: MyVehicleController.updateArgs(car),
    );
  }

  Future<void> _cancelRequest() async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: const Text("Cancel Request"),
        content: const Text(
          "Are you sure you want to cancel your vehicle registration request?",
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text("No"),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text("Yes, Cancel"),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    final res = await ApiService.cancelCarRequest();
    if (res["success"] == true) {
      await ApiService.getUserSettings();
      Get.snackbar("Status", "Registration request cancelled");
    } else {
      Get.snackbar(
        "Status",
        res["message"]?.toString() ?? "Could not cancel request",
      );
    }
  }

  // Trip / payment / charge baki thakle backend 403 er karon dey
  Future<void> _deleteAccount() async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: const Text("Delete Account"),
        content: const Text(
          "Your account and personal information will be deleted permanently. "
          "This cannot be undone.\n\n"
          "You cannot delete your account while you have a booked trip that is "
          "not completed, a payment waiting for approval, or a due charge.",
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text("Delete"),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    final res = await ApiService.deleteAccount();
    if (res["success"] == true) {
      await controller.unInit();
      Get.offAllNamed(Routes.AUTH, arguments: {"isInit": false});
      Get.snackbar("Account Deleted", "Your account has been deleted");
    } else {
      Get.dialog(
        AlertDialog(
          title: const Text("Cannot Delete Account"),
          content: Text(
            res["message"]?.toString() ?? "Could not delete account",
          ),
          actions: [
            TextButton(onPressed: Get.back, child: const Text("OK")),
          ],
        ),
      );
    }
  }

  Widget _menuItem(IconData icon, String title, {String? route}) {
    return ListTile(
      leading: Icon(icon, size: 22),
      title: Text(title, style: const TextStyle(fontSize: 16)),
      onTap: () {
        if (route != null) {
          Get.toNamed(route);
        }

        controller.closeDrawer();
      },
    );
  }
}
