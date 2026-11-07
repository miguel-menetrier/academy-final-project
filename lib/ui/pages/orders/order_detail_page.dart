import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'order_payment_select_page.dart';
import 'providers/order_detail_provider.dart';

class OrderDetailPage extends StatefulWidget {
  final int? orderId;

  const OrderDetailPage({super.key, this.orderId});

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<OrderDetailProvider>();
      provider.loadFormData(orderId: widget.orderId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderDetailProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return Scaffold(
            appBar: AppBar(
              title: Text(widget.orderId == null ? 'New Order' : 'Edit Order'),
            ),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        // Render individual Order Payment & Summary Page for editing/reviewing
        return const OrderPaymentSelectPage();
      },
    );
  }
}
