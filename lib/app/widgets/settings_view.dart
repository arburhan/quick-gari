import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:quick_gari/app/modules/navbar/controllers/navbar_controller.dart';
import 'package:quick_gari/app/routes/app_pages.dart';
import 'package:quick_gari/app/services/api_service.dart';
import 'package:quick_gari/app/services/external_app_open_service.dart';
import 'package:quick_gari/app/utils/api_config.dart';

/// Menu > Settings: Delete Account ekhane, highlight chara
class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text("Settings", style: TextStyle(color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.description_outlined, size: 22),
            title: const Text("Terms & Conditions"),
            onTap: () => ExternalAppOpenService.openLink(Config.termsUrl),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined, size: 22),
            title: const Text("Privacy Policy"),
            onTap: () => ExternalAppOpenService.openLink(Config.privacyPolicyUrl),
          ),
          const Divider(height: 32),
          ListTile(
            title: Text(
              "Delete Account",
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
            onTap: _deleteAccount,
          ),
        ],
      ),
    );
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
      await Get.find<NavbarController>().unInit();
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
}
