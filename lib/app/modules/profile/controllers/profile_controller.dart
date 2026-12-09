import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:quick_gari/app/config/app_config.dart';
import 'package:quick_gari/app/modules/navbar/controllers/navbar_controller.dart';
import 'package:quick_gari/app/services/api_service.dart';

class ProfileController extends GetxController {
  final user = AppConfig().user;

  final emailController = TextEditingController();
  final phoneController = TextEditingController();

  final presentVillage = TextEditingController();
  final presentUnion = TextEditingController();
  final presentUpazila = TextEditingController();
  final presentDistrict = TextEditingController();

  final permanentVillage = TextEditingController();
  final permanentUnion = TextEditingController();
  final permanentUpazila = TextEditingController();
  final permanentDistrict = TextEditingController();

  final nidController = TextEditingController();

  var selectedGender = "male".obs;

  var showAddress = false.obs;
  var sameAddress = false.obs;
  var showNid = false.obs;

  var isAddressSaving = false.obs;
  var isNidSaving = false.obs;

  Rxn<Uint8List> nidFront = Rxn<Uint8List>();
  Rxn<Uint8List> nidBack = Rxn<Uint8List>();

  @override
  void onInit() {
    super.onInit();

    selectedGender.value = user.gender ?? "male";

    emailController.text = user.email;
    phoneController.text = "+88${user.phoneNumber}";

    // Age save kora thikana / NID thakle dekhano
    presentVillage.text = user.presentAddress["village"] ?? "";
    presentUnion.text = user.presentAddress["union"] ?? "";
    presentUpazila.text = user.presentAddress["upazila"] ?? "";
    presentDistrict.text = user.presentAddress["district"] ?? "";

    permanentVillage.text = user.permanentAddress["village"] ?? "";
    permanentUnion.text = user.permanentAddress["union"] ?? "";
    permanentUpazila.text = user.permanentAddress["upazila"] ?? "";
    permanentDistrict.text = user.permanentAddress["district"] ?? "";

    nidController.text = user.nidNumber ?? "";
  }

  final navController = Get.put(NavbarController());

  void unInit() {
    navController.unInit();
  }

  void toggleAddress() {
    showAddress.toggle();
  }

  void toggleNid() {
    showNid.toggle();
  }

  void changeGender(String value) {
    selectedGender.value = value;
  }

  void changeSameAddress(bool value) {
    sameAddress.value = value;

    if (value) {
      permanentVillage.text = presentVillage.text;
      permanentUnion.text = presentUnion.text;
      permanentUpazila.text = presentUpazila.text;
      permanentDistrict.text = presentDistrict.text;
    }
  }

  Future<void> pickNidImage(bool front) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );

    if (result != null && result.files.first.bytes != null) {
      Uint8List bytes = result.files.first.bytes!;
      // Server 5MB er beshi chobi ney na: JPEG e choto kora (lekha porar moto)
      if (!kIsWeb) {
        bytes = await FlutterImageCompress.compressWithList(
          bytes,
          quality: 80,
          minWidth: 1200,
          minHeight: 800,
        );
      }
      if (front) {
        nidFront.value = bytes;
      } else {
        nidBack.value = bytes;
      }
    }
  }

  Map<String, String> _address(
    TextEditingController village,
    TextEditingController union,
    TextEditingController upazila,
    TextEditingController district,
  ) {
    return {
      "village": village.text.trim(),
      "union": union.text.trim(),
      "upazila": upazila.text.trim(),
      "district": district.text.trim(),
    };
  }

  Future<void> saveAddress() async {
    if (sameAddress.value) changeSameAddress(true);

    final present = _address(
      presentVillage,
      presentUnion,
      presentUpazila,
      presentDistrict,
    );
    final permanent = _address(
      permanentVillage,
      permanentUnion,
      permanentUpazila,
      permanentDistrict,
    );

    if (present.values.any((v) => v.isEmpty) ||
        permanent.values.any((v) => v.isEmpty)) {
      Get.snackbar("Address", "Please fill in all address fields");
      return;
    }

    isAddressSaving.value = true;
    final result = await ApiService.updateProfile({
      "presentAddress": present,
      "permanentAddress": permanent,
    });
    isAddressSaving.value = false;

    Get.snackbar(
      "Address",
      result['success'] == true
          ? "Address saved successfully"
          : result['message'] ?? "Could not save address",
    );
  }

  Future<void> saveNid() async {
    final nid = nidController.text.trim();

    if (!RegExp(r'^(\d{10}|\d{13}|\d{17})$').hasMatch(nid)) {
      Get.snackbar("NID", "NID number must be 10, 13 or 17 digits");
      return;
    }
    final saved = AppConfig().user;
    if ((nidFront.value == null && saved.nidFrontPhoto == null) ||
        (nidBack.value == null && saved.nidBackPhoto == null)) {
      Get.snackbar("NID", "Please upload both NID front and back photos");
      return;
    }

    isNidSaving.value = true;
    final result = await ApiService.updateProfile(
      {"nidNumber": nid},
      nidFront: nidFront.value,
      nidBack: nidBack.value,
    );
    isNidSaving.value = false;

    Get.snackbar(
      "NID",
      result['success'] == true
          ? "NID saved successfully"
          : result['message'] ?? "Could not save NID",
    );
  }

  @override
  void onClose() {
    emailController.dispose();
    phoneController.dispose();

    presentVillage.dispose();
    presentUnion.dispose();
    presentUpazila.dispose();
    presentDistrict.dispose();

    permanentVillage.dispose();
    permanentUnion.dispose();
    permanentUpazila.dispose();
    permanentDistrict.dispose();

    nidController.dispose();

    super.onClose();
  }
}
