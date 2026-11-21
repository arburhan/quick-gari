import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:quick_gari/app/services/api_service.dart';
import 'package:quick_gari/app/widgets/payment_qr.dart';

/// Driver: cash trip er charge admin ke online e pay
class DueChargeView extends StatefulWidget {
  const DueChargeView({super.key});

  @override
  State<DueChargeView> createState() => _DueChargeViewState();
}

class _DueChargeViewState extends State<DueChargeView> {
  final TextEditingController trxController = TextEditingController();

  bool isLoading = true;
  bool isSubmitting = false;
  Map data = {};

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  @override
  void dispose() {
    trxController.dispose();
    super.dispose();
  }

  Future<void> fetchData() async {
    final response = await ApiService.getDueCharge();
    if (!mounted) return;
    setState(() {
      data = response["data"] ?? {};
      isLoading = false;
    });
  }

  Future<void> submitPayment() async {
    if (trxController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter transaction ID")),
      );
      return;
    }

    setState(() => isSubmitting = true);
    final response = await ApiService.payDueCharge(trxController.text.trim());
    if (!mounted) return;
    setState(() => isSubmitting = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response["message"]?.toString() ?? "Failed")),
    );
    if (response["success"] == true) {
      trxController.clear();
      fetchData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final num total = data["total"] ?? 0;
    final bool isPending = data["isPending"] == true;
    final List payments = data["payments"] ?? [];

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text("Due Charge", style: TextStyle(color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  /// Total
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Total Due Charge",
                          style: TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "${total.toStringAsFixed(2)} TK",
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: total > 0 ? Colors.red : Colors.green,
                          ),
                        ),
                        if (total > 0) ...[
                          const SizedBox(height: 8),
                          const Text(
                            "You received cash from a passenger, so this service charge is due to admin. Until it is paid, you cannot post a new Share Vehicle/Return, send ride proposals or make bookings.",
                            style: TextStyle(fontSize: 14),
                          ),
                        ],
                      ],
                    ),
                  ),

                  /// Cash trips
                  for (final item in payments) _tripItem(item),

                  /// Pay
                  if (total > 0) ...[
                    const SizedBox(height: 10),
                    if (isPending)
                      _card(
                        child: const Text(
                          "Your payment is waiting for admin verification.",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.orange,
                          ),
                        ),
                      )
                    else ...[
                      _card(child: const PaymentQr()),
                      _card(
                        child: Row(
                          children: [
                            const Expanded(
                              child: Text(
                                "Send Money on Bkash: 01570269334",
                                style: TextStyle(fontSize: 18),
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                Clipboard.setData(
                                  const ClipboardData(text: "01570269334"),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Number copied"),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.copy, size: 20),
                            ),
                          ],
                        ),
                      ),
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
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: isSubmitting ? null : submitPayment,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: isSubmitting
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Text(
                                  "Pay Charge",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
    );
  }

  Widget _tripItem(Map item) {
    final Map trip =
        item["rideId"] ??
        item["returnId"] ??
        item["shareVehicleBookingId"] ??
        {};
    final String from = trip["startLocation"] ?? trip["pickupStop"] ?? "N/A";
    final String to = trip["endLocation"] ?? trip["dropStop"] ?? "N/A";
    final DateTime? time = DateTime.tryParse(
      trip["startTime"] ?? trip["journeyStartedAt"] ?? "",
    );

    return _card(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "$from → $to",
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (time != null)
                  Text(
                    DateFormat('MMM dd, hh:mm a').format(time.toLocal()),
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
              ],
            ),
          ),
          Text(
            "${(item["serviceCharge"] ?? 0).toStringAsFixed(2)} TK",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}
