import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_chat_core/flutter_chat_core.dart' as core;
import 'package:get/get.dart';
import 'package:quick_gari/app/config/app_config.dart';
import 'package:quick_gari/app/modules/yourtrip/controllers/mytrip_controller.dart';
import 'package:quick_gari/app/modules/yourtrip/views/mytrip_view.dart';
import 'package:quick_gari/app/services/api_service.dart';
import 'package:quick_gari/app/services/chat_socket_service.dart';
import 'package:quick_gari/app/widgets/driver_info_page.dart';

class ChatControllerGet extends GetxController {
  late String type;
  late String id;
  late String receiver;
  final name = "".obs;
  final date = "".obs;

  RxBool isLoading = true.obs;
  final _messageIds = <String>{};
  RxMap<String, dynamic> data = <String, dynamic>{}.obs;

  final isRemoteTyping = false.obs;

  Timer? _typingTimer;

  late final core.InMemoryChatController chatController;
  final textController = TextEditingController();
  final chatSocket = Get.find<ChatSocketService>();

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;

    type = args['type'].toString().toLowerCase();
    id = args['Id'];
    receiver = args['driverId'];
    name.value = args['name'] ?? "";
    date.value = args['date'] ?? "";

    chatController = core.InMemoryChatController();
    createChat();
    //_loadDummyMessages();
    textController.addListener(() {
      chatSocket.onTextChanged(
        text: textController.text,
        contextType: type,
        contextId: id,
        senderId: AppConfig().user.id,
        receiverId: receiver,
      );
    });

    /////

    chatSocket.onTyping = () => showTyping();
    chatSocket.onStopTyping = () => stopTyping();
    chatSocket.onNewMessage = _onNewMessage;
    chatSocket.onRefreash = () => _refresh();
  }

  @override
  void onClose() {
    _typingTimer?.cancel();
    chatSocket.onTyping = null;
    chatSocket.onStopTyping = null;
    chatSocket.onNewMessage = null;
    chatSocket.onRefreash = null;

    super.onClose();
  }

  void showTyping() {
    isRemoteTyping.value = true;

    _typingTimer?.cancel();

    _typingTimer = Timer(const Duration(seconds: 5), () {
      isRemoteTyping.value = false;
    });
  }

  void stopTyping() {
    _typingTimer?.cancel();
    isRemoteTyping.value = false;
  }

  Future<void> sendMessage(String text) async {
    if (!await ApiService.sendMessage(type, id, receiver, text)) {
      Get.snackbar("Failed", "Can not send message !");
    }
  }

  Future<core.User> resolveUser(String id) async {
    if (id == "1") {
      return const core.User(id: "1", name: "Me");
    }

    return core.User(id: "2", name: name.value);
  }

  // Api

  void _refresh() async {
    data.value = await ApiService.getChat(type, id);
    final List<dynamic> messages = data["data"]?["messages"] ?? [];

    for (final item in messages) {
      if (!_messageIds.add(item["_id"])) continue;
      final msg = core.TextMessage(
        id: item["_id"],
        authorId: item["senderId"]["_id"] == AppConfig().user.id ? '1' : '2',
        text: item["message"],
        createdAt: DateTime.parse(item["createdAt"]),
      );
      await chatController.insertMessage(msg);
    }
  }

  bool _isMissing(String value) => value.isEmpty || value == "N/A";

  // From notification name/date may not come, take them like 'Your Trip'
  Future<void> _loadTripInfo() async {
    final trips = WalletController();
    await trips.fetchData();
    final isOwner = AppConfig().user.isCarOwner;

    DriverInfoContainer? card;
    if (type == "share_vehicle") {
      final item = trips.dataSVehicle.firstWhereOrNull((e) => e["_id"] == id);
      if (item != null) {
        card = TripView.shareVehicleCard(
          item: item,
          isOwner: isOwner,
          refresh: trips.fetchData,
        );
      }
    } else {
      final list = type == "return" ? trips.dataReturn : trips.dataRide;
      final item = list.firstWhereOrNull((e) => e["_id"] == id);
      if (item != null) {
        card = TripView.rideCard(
          item: item,
          isOwner: isOwner,
          tripType: type == "return" ? "Return" : "Ride",
          refresh: trips.fetchData,
        );
      }
    }
    if (card == null) return;

    if (_isMissing(name.value)) name.value = card.name;
    if (_isMissing(date.value)) date.value = card.date;
  }

  void createChat() async {
    isLoading.value = true;
    if (await ApiService.createChat(type, id, receiver)) {
      if (_isMissing(name.value) || _isMissing(date.value)) {
        await _loadTripInfo();
      }
      _refresh();
    } else {
      Get.back();
      Get.snackbar("Error", "Chat Create Failed !");
    }
    isLoading.value = false;
  }

  Future<void> _onNewMessage(Map<String, dynamic> data) async {
    // Ignore messages from other chats
    if (data['contextType'] != type) return;

    if (data['contextId'] != id) return;

    if (!_messageIds.add(data['_id'])) return;

    final message = core.TextMessage(
      id: data['_id'],
      authorId: data['senderId'] == AppConfig().user.id ? '1' : '2',
      text: data['message'],
      createdAt: DateTime.parse(data['createdAt']),
    );

    await chatController.insertMessage(message);
    await chatController.scrollToMessage(message.id);
  }
}
