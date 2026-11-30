import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../entities/order.dart';
import '../../../database/generate_order_pdf_service.dart';
import 'order_payment_select_page.dart';
import 'providers/order_detail_provider.dart';

/// Displays an existing [Order] summary with PDF sharing and deletion, or
/// delegates to [OrderPaymentSelectPage] for a new order draft.
class OrderDetailPage extends StatefulWidget {
  /// Identifier of an existing order to inspect, or `null` for a new order.
  final int? orderId;

  /// Creates an [OrderDetailPage] for the optional [orderId].
  const OrderDetailPage({super.key, this.orderId});

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  bool _isDeleting = false;
  bool _isSharingPdf = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<OrderDetailProvider>().loadFormData(orderId: widget.orderId);
    });
  }

  String _cleanError(Object error) {
    return error.toString().replaceAll('Exception: ', '');
  }

  void _showSnackBar(ScaffoldMessengerState messenger, String message) {
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmAndDeleteOrder(
      BuildContext context,
      OrderDetailProvider provider,
      ) async {
    final orderId = widget.orderId;
    if (orderId == null || _isDeleting) return;

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Order'),
        content: Text(
          'Are you sure you want to delete order #$orderId? '
              'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isDeleting = true);

    try {
      await provider.orderUseCase.deleteOrder(orderId);
      if (!mounted) return;
      navigator.popUntil((route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isDeleting = false);
      _showSnackBar(messenger, 'Failed to delete order: ${_cleanError(e)}');
    }
  }

  String _formatPaymentMethod(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.creditCard:
        return 'Credit Card';
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.bankTransfer:
        return 'Bank Transfer (TED/DOC)';
      case PaymentMethod.pix:
        return 'PIX';
    }
  }

  Future<void> _shareOrderPdf(
      BuildContext context,
      OrderDetailProvider provider,
      ) async {
    if (_isSharingPdf) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isSharingPdf = true);

    try {
      final storeSettings = await provider.ensureStoreSettings();
      final pdfService = OrderReceiptPdfService();
      await pdfService.shareOrderReceipt(
        provider: provider,
        orderId: widget.orderId,
        storeSettings: storeSettings,
      );
    } catch (e) {
      _showSnackBar(
        messenger,
        'Failed to generate/share PDF: ${_cleanError(e)}',
      );
    } finally {
      if (mounted) {
        setState(() => _isSharingPdf = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderDetailProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return Scaffold(
            appBar: AppBar(
              title: Text(
                widget.orderId == null
                    ? 'New Order'
                    : 'Order #${widget.orderId}',
              ),
            ),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (widget.orderId == null) {
          return const OrderPaymentSelectPage();
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('Order #${widget.orderId}'),
            actions: [
              IconButton(
                tooltip: 'Delete Order',
                icon: _isDeleting
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.delete_outline),
                onPressed: _isDeleting
                    ? null
                    : () => _confirmAndDeleteOrder(context, provider),
              ),
              IconButton(
                tooltip: 'Share PDF',
                icon: _isSharingPdf
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.share),
                onPressed: (_isDeleting || _isSharingPdf)
                    ? null
                    : () => _shareOrderPdf(context, provider),
              ),
            ],
          ),
          body: _OrderStaticSummaryView(
            provider: provider,
            paymentMethodLabel: _formatPaymentMethod(provider.paymentMethod),
          ),
        );
      },
    );
  }
}

class _OrderStaticSummaryView extends StatelessWidget {
  final OrderDetailProvider provider;
  final String paymentMethodLabel;

  const _OrderStaticSummaryView({
    required this.provider,
    required this.paymentMethodLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final deliveryDateText =
    (provider.deliveryDate == null || provider.deliveryDate!.isEmpty)
        ? 'Not set'
        : provider.deliveryDate!;
    final paymentText = provider.paymentMethod == PaymentMethod.creditCard
        ? '$paymentMethodLabel (${provider.installments}x)'
        : paymentMethodLabel;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (provider.errorMessage != null)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Colors.red[950] : Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDark ? Colors.red[800]! : Colors.red[200]!,
                ),
              ),
              child: Text(
                provider.errorMessage!,
                style: TextStyle(
                  color: isDark ? Colors.red[200] : Colors.redAccent,
                ),
              ),
            ),
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Order & Delivery Info',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const Divider(height: 20),
                  _InfoRow(
                    icon: Icons.person,
                    iconColor: Colors.blue,
                    label: 'Customer',
                    value: provider.selectedClient?.name ?? 'None',
                  ),
                  const SizedBox(height: 10),
                  _InfoRow(
                    icon: Icons.local_shipping,
                    iconColor: Colors.orange,
                    label: 'Carrier',
                    value: '${provider.selectedCarrier?.name ?? 'None'} '
                        '(${provider.distanceKm.toStringAsFixed(1)} km)',
                  ),
                  const SizedBox(height: 10),
                  _InfoRow(
                    icon: Icons.calendar_today,
                    iconColor: Colors.purple,
                    label: 'Delivery Date',
                    value: deliveryDateText,
                  ),
                  const SizedBox(height: 10),
                  _InfoRow(
                    icon: Icons.payment,
                    iconColor: Colors.teal,
                    label: 'Payment',
                    value: paymentText,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Items (${provider.selectedItems.length})',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Divider(height: 20),
                  if (provider.selectedItems.isEmpty)
                    const Text('No items in this order.')
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: provider.selectedItems.length,
                      separatorBuilder: (_, _) => const Divider(height: 16),
                      itemBuilder: (_, index) {
                        final draft = provider.selectedItems[index];
                        final hasDiscount = draft.discountPercentage > 0;

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    draft.product.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${draft.quantity} x R\$ '
                                        '${draft.unitPrice.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      color: theme.textTheme.bodySmall?.color,
                                    ),
                                  ),
                                  if (hasDiscount)
                                    Text(
                                      'Discount: '
                                          '${draft.discountPercentage.
                                      toStringAsFixed(1)}%',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.orange,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'R\$ ${draft.netTotal.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: theme.dividerColor),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Financial Breakdown',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const Divider(height: 20),
                  _TotalRow(
                    label: 'Items Gross Total:',
                    value: 'R\$ ${provider.grossTotal.toStringAsFixed(2)}',
                  ),
                  const SizedBox(height: 6),
                  _TotalRow(
                    label: 'Items Net Total:',
                    value: 'R\$ ${provider.itemsNetTotal.toStringAsFixed(2)}',
                  ),
                  const SizedBox(height: 6),
                  _TotalRow(
                    label: 'Shipping Cost:',
                    value: 'R\$ ${provider.shippingCost.toStringAsFixed(2)}',
                  ),
                  if (provider.paymentMethod == PaymentMethod.creditCard) ...[
                    const SizedBox(height: 6),
                    _TotalRow(
                      label: 'Credit Card Surcharge (4%):',
                      value: 'R\$ '
                          '${provider.creditCardSurcharge.toStringAsFixed(2)}',
                    ),
                  ],
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Final Order Total:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'R\$ ${provider.finalOrderTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (provider.orderNotes.isNotEmpty ||
              provider.paymentNotes.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Notes',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const Divider(height: 20),
                    if (provider.orderNotes.isNotEmpty) ...[
                      const Text(
                        'Internal Order Notes',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(provider.orderNotes),
                    ],
                    if (provider.orderNotes.isNotEmpty &&
                        provider.paymentNotes.isNotEmpty)
                      const SizedBox(height: 12),
                    if (provider.paymentNotes.isNotEmpty) ...[
                      const Text(
                        'Payment Notes',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(provider.paymentNotes),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: DefaultTextStyle.of(context).style,
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(text: value),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label;
  final String value;

  const _TotalRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(label), Text(value)],
    );
  }
}