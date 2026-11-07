import 'package:flutter/material.dart';

/// Bangla QR for online payments (not for cash)
class PaymentQr extends StatelessWidget {
  const PaymentQr({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(child: Image.asset("assets/bangla_qr.png", width: 240));
  }
}
