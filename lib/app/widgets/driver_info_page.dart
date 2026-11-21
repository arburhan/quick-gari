import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:intl/intl.dart';
import 'package:quick_gari/app/config/app_config.dart';
import 'package:quick_gari/app/routes/app_pages.dart';
import 'package:quick_gari/app/services/api_service.dart';
import 'package:quick_gari/app/services/external_app_open_service.dart';
import 'package:quick_gari/app/widgets/otp_input.dart';

class DriverInfoContainer extends StatelessWidget {
  final String tripType;
  final String carImage;
  final String id;
  final String? verificationId;
  final String driverID;
  final String? passengerID;
  final String vehicleName;
  final String image;
  final String name;
  final String phone;
  final String startPoint;
  final String endPoint;
  final String fare;
  final String status;
  final String date;
  final String startTime;
  final bool isVerified;
  final bool isPaymentComplete;
  final bool isCash;
  final bool isHistory;
  final Function refresh;

  const DriverInfoContainer({
    super.key,
    this.tripType = "N/A",
    this.carImage = "N/A",
    this.vehicleName = "N/A",
    this.image = "N/A",
    this.name = "N/A",
    this.phone = "N/A",
    this.startPoint = "N/A",
    this.endPoint = "N/A",
    this.fare = "N/A",
    this.status = "N/A",
    this.date = "N/A",
    this.startTime = "N/A",
    this.id = "N/A",
    this.verificationId,
    this.driverID = "N/A",
    this.passengerID,
    this.isVerified = false,
    this.isPaymentComplete = false,
    this.isCash = false,
    this.isHistory = false,
    required this.refresh,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        //color: Colors.grey.shade400,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey, width: 2),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Text(
            tripType,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 10),

          /// MAP / CAR IMAGE
          Container(
            height: 270,
            width: double.infinity,
            decoration: const BoxDecoration(color: Colors.white),
            child: Image.network(
              carImage,
              height: 270,
              width: double.infinity,
              fit: BoxFit.cover,

              /// LOADING
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) {
                  return child;
                }

                return const Center(child: CircularProgressIndicator());
              },

              /// ERROR
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey.shade300,
                  child: const Center(
                    child: Icon(
                      Icons.image_not_supported,
                      size: 70,
                      color: Colors.grey,
                    ),
                  ),
                );
              },
            ),
          ),

          /// CONTENT
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                /// CARD
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      /// VEHICLE
                      if (!AppConfig().user.isCarOwner)
                        Row(
                          children: [
                            const Icon(
                              Icons.directions_car,
                              size: 34,
                              color: Colors.green,
                            ),

                            const SizedBox(width: 10),

                            Expanded(
                              child: Text(
                                vehicleName,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),

                      const SizedBox(height: 20),

                      /// DRIVER INFO
                      Row(
                        children: [
                          /// DRIVER IMAGE
                          ClipOval(
                            child: Image.network(
                              image,
                              height: 60,
                              width: 60,
                              fit: BoxFit.cover,

                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  height: 60,
                                  width: 60,
                                  color: Colors.grey.shade300,
                                  child: const Icon(Icons.person),
                                );
                              },
                            ),
                          ),

                          const SizedBox(width: 14),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "${AppConfig().user.isCarOwner ? "Passenger" : "Driver"} : $name",
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Text(
                                  _canContact()
                                      ? "Phone : $phone"
                                      : "Waiting for payment verification",
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: Colors.grey.shade700,
                                  ),
                                ),

                                /// CASH NOT PAID TAG
                                if (isCash && !isPaymentComplete) ...[
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.red.shade50,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      "Cash - User has not paid yet",
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.red.shade700,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),

                      /// START POINT
                      buildInfoRow(
                        icon: Icons.location_on,
                        iconColor: Colors.green,
                        title: "Starting Point",
                        value: startPoint,
                      ),

                      const SizedBox(height: 16),

                      /// END POINT
                      buildInfoRow(
                        icon: Icons.location_on_outlined,
                        iconColor: Colors.red,
                        title: "Ending Point",
                        value: endPoint,
                      ),

                      const SizedBox(height: 16),

                      /// TIME
                      buildInfoRow(
                        icon: Icons.access_time,
                        iconColor: Colors.orange,
                        title: "Date & Time",
                        value: date != "N/A"
                            ? DateFormat('yyyy-MM-dd hh:mm a').format(
                                DateTime.parse(
                                  date,
                                ).toUtc().add(const Duration(hours: 6)),
                              )
                            : "N/A",
                      ),

                      const SizedBox(height: 16),

                      /// FARE
                      buildInfoRow(
                        icon: Icons.payments,
                        iconColor: Colors.green,
                        title: "Fare",
                        value: "$fare TK",
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                /// BUTTONS (History: shesh trip e na, shudhu OTP baki thakle)
                if (!isHistory || _isOtpOverdue)
                Row(
                  children: [
                    /// CALL
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          if (!_canContact()) {
                            _showContactUnavailable();
                            return;
                          }
                          ExternalAppOpenService.call(phone);
                        },
                        icon: const Icon(Icons.call),
                        label: Text(
                          AppConfig().user.isCarOwner
                              ? "Call Passenger"
                              : "Call Driver",
                        ),

                        style: ElevatedButton.styleFrom(
                          backgroundColor: _canContact()
                              ? Colors.green
                              : Colors.grey,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    /// MESSAGE
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          if (!_canContact()) {
                            _showContactUnavailable();
                            return;
                          }
                          Get.toNamed(
                            Routes.CHAT,
                            arguments: {
                              'type': tripType == "Share Vehicle"
                                  ? "share_vehicle"
                                  : tripType == "Return"
                                  ? "return"
                                  : "ride",
                              'Id': id,
                              'driverId': driverID,
                              'name': name,
                              'date': date,
                            },
                          );
                        },
                        icon: const Icon(Icons.message),
                        label: const Text("Message"),

                        style: ElevatedButton.styleFrom(
                          backgroundColor: _canContact()
                              ? Colors.green
                              : Colors.grey,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                /// CANCEL BUTTON
                /*SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {},
        
                      icon: const Icon(Icons.close),
        
                      label: const Text(
                        "Cancel Ride",
                        style: TextStyle(fontSize: 18),
                      ),
        
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
                  ),*/
                /// Start time par, OTP verify hoyni: verify na kora porjonto notun kaj bondho
                if (_isOtpOverdue) ...[
                  Divider(),
                  const SizedBox(height: 10),
                  const Text(
                    "Trip time has started but the OTP is not verified. Until it is verified, you will not be able to book, post or bid on new trips.",
                    style: TextStyle(color: Colors.orange),
                  ),
                ],

                /// DRIVER: CASH RECEIVED CONFIRM
                if (AppConfig().user.isCarOwner &&
                    isCash &&
                    !isPaymentComplete) ...[
                  Divider(),
                  const SizedBox(height: 10),
                  Text(
                    "Confirm after receiving the money. The OTP will be sent to the user's email.",
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _confirmCash(context),
                      icon: const Icon(Icons.payments),
                      label: const Text("Money Received"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
                  ),
                ],
                if (AppConfig().user.isCarOwner &&
                    isPaymentComplete &&
                    !isVerified) ...[
                  Divider(),
                  const SizedBox(height: 10),
                  Text("Verification is required to complete the trip."),
                  const SizedBox(height: 10),
                  Text(
                    "Enter OTP:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  OtpInputWidget(
                    length: 6,
                    onSubmit: (value) async {
                      Map<dynamic, dynamic> response =
                          await ApiService.tripVerifyOtp(
                            tripType: tripType == "Ride"
                                ? "ride"
                                : tripType == "Share Vehicle"
                                ? "share-vehicle"
                                : "return-trip",
                            tripId: verificationId ?? id,
                            otp: value,
                            passengerID: passengerID,
                          );
                      Get.snackbar("Verification", response["message"]);
                      if (response["success"]) {
                        refresh();
                      }
                    },

                    validator: (value) {
                      if (value.length < 6) {
                        return "Please enter full OTP";
                      }

                      return null;
                    },
                  ),
                ],
                if (tripType == "Share Vehicle") const SizedBox(height: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Booked kintu start time par, OTP ekhono verify hoyni
  // Online payment approve na hole OTP-i nai, tai shudhu approved ba cash
  bool get _isOtpOverdue =>
      !isVerified &&
      (isPaymentComplete || isCash) &&
      const [
        "ACCEPTED",
        "BOOKED",
        "PENDING",
        "CONFIRMED",
      ].contains(status.toUpperCase()) &&
      (DateTime.tryParse(date)?.isBefore(DateTime.now()) ?? false);

  // Cash e dekha kore taka dite hoy, tai age thekei jogajog
  bool _canContact() => isPaymentComplete || isCash;

  void _confirmCash(BuildContext context) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Money Received?"),
        content: const Text("Have you received the cash from the user?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("No"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Yes, Received"),
          ),
        ],
      ),
    );
    if (ok != true) return;

    final Map response = await ApiService.confirmCash({
      tripType == "Ride"
          ? "rideId"
          : tripType == "Share Vehicle"
          ? "shareVehicleBookingId"
          : "returnId": id,
    });
    if (response["success"] == true) {
      Get.snackbar(
        "Cash Received",
        "You now owe the service charge to admin. Pay it from Menu > Due Charge.",
      );
      ApiService.getDueCharge();
      refresh();
    } else {
      Get.snackbar("Cash", response["message"]?.toString() ?? "Failed");
    }
  }

  void _showContactUnavailable() {
    Get.snackbar("Contact Unavailable", "Payment is waiting for verification");
  }

  Widget buildInfoRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 24),

        const SizedBox(width: 10),

        Text(
          "$title :  ",
          style: TextStyle(fontSize: 15, color: Colors.grey.shade700),
        ),

        //const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

Widget passengerCard(
  Map<String, dynamic> passenger, {
  Function(String otp)? onOtpSubmit,
}) {
  return Card(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    elevation: 3,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(child: Icon(Icons.person)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  passenger["passenger"]?["name"] ?? "",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const Divider(height: 24),

          _infoRow(
            Icons.email,
            "Email",
            passenger["passenger"]?["email"] ?? "",
          ),
          _infoRow(
            Icons.phone,
            "Phone",
            passenger["passenger"]?["phoneNumber"].toString() ?? "",
          ),
          _infoRow(Icons.location_on, "Pickup", passenger["pickupStop"] ?? ""),
          _infoRow(Icons.flag, "Drop", passenger["dropStop"] ?? ""),
          _infoRow(
            Icons.event_seat,
            "Seats",
            passenger["seatsBooked"].toString(),
          ),
          _infoRow(Icons.money, "Fare", "${passenger["totalFare"]} TK"),
          _infoRow(
            Icons.payments,
            "Total Price",
            "${passenger["totalPrice"]} TK",
          ),
          const SizedBox(height: 12),

          if (!(passenger["bookingOtpVerified"] ?? false))
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                const SizedBox(height: 8),

                const Text(
                  "Verify Passenger OTP",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                OtpInputWidget(
                  length: 6,
                  validator: (value) {
                    if (value.length != 6) {
                      return "Please enter 6 digit OTP";
                    }
                    return null;
                  },
                  onSubmit: (otp) {
                    onOtpSubmit?.call(otp);
                  },
                ),
              ],
            ),
        ],
      ),
    ),
  );
}

Widget _infoRow(IconData icon, String title, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 8),
        Text("$title: ", style: const TextStyle(fontWeight: FontWeight.w600)),
        Expanded(child: Text(value)),
      ],
    ),
  );
}
