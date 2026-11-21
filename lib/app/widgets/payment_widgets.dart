import 'package:flutter/material.dart';
import 'package:quick_gari/app/widgets/payment_qr.dart';
import 'package:flutter/services.dart';
import 'package:get/route_manager.dart';
import 'package:quick_gari/app/routes/app_pages.dart';
import 'package:quick_gari/app/services/api_service.dart';

class PaymentView extends StatefulWidget {
  final String? name;
  final String? number;
  final String fare;
  final String? id;
  final String? serviceFor;
  final String? proposalId;
  final Map<String, dynamic>? body;

  const PaymentView({
    super.key,
    this.name,
    this.number,
    required this.fare,
    this.proposalId,
    this.serviceFor,
    this.id,
    this.body,
  });

  @override
  State<PaymentView> createState() => _PaymentViewState();
}

class _PaymentViewState extends State<PaymentView> {
  final TextEditingController trxController = TextEditingController();

  bool isLoading = false;

  /// "bkash" (online) or "cash"
  String? paymentMethod;

  void copyNumber() {
    Clipboard.setData(ClipboardData(text: "01570269334"));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Driver number copied")));
  }

  Future<void> submitPayment() async {
    final bool isCash = paymentMethod == "cash";
    if (!isCash && trxController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter transaction ID")),
      );
      return;
    }

    // submit logic
    Map<String, dynamic> body;
    if (widget.body != null) {
      body = {
        "shareVehicleBookingPayload": widget.body,
        "paymentMethod": paymentMethod,
        if (!isCash) "transactionId": trxController.text.trim(),
      };
    } else {
      body = {
        widget.serviceFor ?? "rideId": widget.id,
        "paymentMethod": paymentMethod,
        if (!isCash) "transactionId": trxController.text.trim(),
        "proposalId": widget.proposalId,
      };
    }
    Map response = await ApiService.postPayment(body);
    if (!mounted) return;
    if (response['success'] ?? false) {
      showBookingSuccessDialog(context);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(response['message'].toString())));
      return;
    }
  }

  @override
  void dispose() {
    trxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text("Payment", style: TextStyle(color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              /// Payment Method
              _methodOption("Online Payment", Icons.phone_android, "bkash"),
              const SizedBox(height: 12),
              _methodOption("Cash", Icons.payments, "cash"),
              const SizedBox(height: 25),

              /// Cash Info
              if (paymentMethod == "cash") ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Fare: ${(int.parse(widget.fare) * 1.1).toStringAsFixed(2)} TK",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const Divider(height: 30),
                      const Text(
                        "Pay the driver in cash. Once the driver confirms receiving it, the OTP will be sent to your email.",
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
              ],

              /// Payment Card
              if (paymentMethod == "bkash") ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.shade300,
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Image.asset("assets/bkash.png", height: 70),
                      ),
                      const SizedBox(height: 8),
                      const PaymentQr(),
                      const SizedBox(height: 16),

                      const Text(
                        "Payment Number",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Send Money on Bkash: 01570269334",
                              style: const TextStyle(fontSize: 18),
                            ),
                          ),
                          IconButton(
                            onPressed: copyNumber,
                            icon: const Icon(Icons.copy, size: 20),
                          ),
                        ],
                      ),

                      const Divider(height: 30),

                      Text(
                        "Fare: ${(int.parse(widget.fare) * 1.1).toStringAsFixed(2)} TK",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const Divider(height: 30),

                      Text(
                        "**Please send the payment to this number and paste the transaction ID. Your request will remain pending until we receive confirmation.**",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                      Text(
                        "**Payment method : Send Money on Bkash**",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                /// Transaction ID Field
                TextField(
                  controller: trxController,
                  decoration: InputDecoration(
                    labelText: "Transaction ID",
                    hintText: "Enter your payment transaction ID",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.payment),
                  ),
                ),

                const SizedBox(height: 30),
              ],

              /// Submit Button
              if (paymentMethod != null)
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      setState(() {
                        isLoading = true;
                      });

                      await submitPayment();

                      setState(() {
                        isLoading = false;
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            paymentMethod == "cash"
                                ? "Confirm Booking"
                                : "Submit Payment",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _methodOption(String title, IconData icon, String method) {
    final bool selected = paymentMethod == method;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => setState(() => paymentMethod = method),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? const Color(0xFF007F4F) : Colors.grey.shade300,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF007F4F)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: const Color(0xFF007F4F),
            ),
          ],
        ),
      ),
    );
  }

  void showBookingSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ---------- Checkmark Image ----------
                Image.asset("assets/check.png", width: 120, height: 120),

                const SizedBox(height: 25),

                // ---------- Title ----------
                const Text(
                  "Thank you",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 8),

                // ---------- Subtitle ----------
                Text(
                  paymentMethod == "cash"
                      ? "Booking Confirmed Successfully"
                      : "Payment Submitted Successtully",
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, color: Colors.black54),
                ),

                const SizedBox(height: 35),

                // ---------- Close Button ----------
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Get.offAllNamed(Routes.NAVBAR);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF007F4F),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      "Okay",
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
