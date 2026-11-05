import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:get/get.dart';
import 'package:quick_gari/app/models/notification_model.dart';
import 'package:quick_gari/app/services/api_service.dart';
import 'package:quick_gari/app/services/chat_socket_service.dart';
import 'package:quick_gari/app/services/hive_service.dart';
import 'package:quick_gari/app/services/notification_service.dart';

class NavbarController extends GetxController {
  final _currentIndex = 0.obs;

  RxInt get notificationCount => _notificationService.notificationCount;

  int get currentIndex => _currentIndex.value;

  final ChatSocketService _chatSocket = Get.find<ChatSocketService>();
  final NotificationService _notificationService =
      Get.find<NotificationService>();

  @override
  void onInit() async {
    super.onInit();
    _chatSocket.onNewNotification = () {
      _notificationService.notificationCount.value++;
    };
    _chatSocket.init();
    await _notificationService.initialize();
    if (!kIsWeb) {
      await ApiService.patchFCM(await FirebaseMessaging.instance.getToken());
    }
  }

  @override
  void onReady() async {
    super.onReady();
    if (kIsWeb) return;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final message = await FirebaseMessaging.instance.getInitialMessage();
      if (message == null) {
        return;
      }

      _notificationService.notificationRedirect(
        NotificationModel.fromRemoteMessage(message),
      );
    });
  }

  Future<void> unInit() async {
    _chatSocket.unInit();
    await _notificationService.unInit();

    if (!kIsWeb) {
      await ApiService.deleteFCM(await FirebaseMessaging.instance.getToken());
    }

    await HiveService.clear();
  }

  set currentIndex(int index) => _currentIndex.value = index;
  final advancedDrawerController = AdvancedDrawerController();

  void openDrawer() {
    advancedDrawerController.showDrawer();
  }

  void closeDrawer() {
    advancedDrawerController.hideDrawer();
  }
}
