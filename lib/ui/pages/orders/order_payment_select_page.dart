import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../entities/order.dart';
import '../../../../l10n/app_localizations.dart';
import 'providers/order_detail_provider.dart';

/// Final order checkout step for reviewing totals, choosing payment method and
/// installments, setting delivery date and notes, and persisting the order.
class OrderPaymentSelectPage extends StatefulWidget {
  /// Creates an [OrderPaymentSelectPage].
  const OrderPaymentSelectPage({super.key});

  @override
  State<OrderPaymentSelectPage> createState() => _OrderPaymentSelectPageState();
}

class _OrderPaymentSelectPageState extends State<OrderPaymentSelectPage> {
  static const int _maxInstallments = 18;
  static const int _maxPaymentNotesLength = 90;
  static final RegExp _datePattern = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$');

  late final TextEditingController _paymentNotesController;
  late final TextEditingController _orderNotesController;
  late final TextEditingController _deliveryDateController;

  @override
  void initState() {
    super.initState();
    final provider = context.read<OrderDetailProvider>();
    _paymentNotesController = TextEditingController(
      text: provider.paymentNotes,
    );
    _orderNotesController = TextEditingController(text: provider.orderNotes);
    _deliveryDateController = TextEditingController(
      text: provider.deliveryDate ?? '',
    );
  }

  @override
  void dispose() {
    _paymentNotesController.dispose();
    _orderNotesController.dispose();
    _deliveryDateController.dispose();
    super.dispose();
  }

  String _formatIsoDate(DateTime date) {
    final yyyy = date.year.toString().padLeft(4, '0');
    final mm = date.month.toString().padLeft(2, '0');
    final dd = date.day.toString().padLeft(2, '0');
    return '$yyyy-$mm-$dd';
  }

  String? _formatDeliveryDate(String? raw, AppLocalizations loc) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }

    final match = _datePattern.firstMatch(trimmed);
    if (match == null) {
      throw FormatException(loc.deliveryDateFormatError);
    }

    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);

    if (month < 1 || month > 12 || day < 1 || day > 31) {
      throw FormatException(loc.deliveryDateInvalidError);
    }

    final parsed = DateTime(year, month, day);
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      throw FormatException(loc.deliveryDateInvalidError);
    }

    return _formatIsoDate(parsed);
  }

  Future<void> _pickDeliveryDate(OrderDetailProvider provider) async {
    final loc = AppLocalizations.of(context)!;
    String? currentFormatted;
    try {
      currentFormatted = _formatDeliveryDate(
        _deliveryDateController.text,
        loc,
      );
    } on FormatException {
      currentFormatted = null;
    }

    final initialDate = currentFormatted != null
        ? DateTime.parse(currentFormatted)
        : DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked == null || !mounted) return;

    final formatted = _formatIsoDate(picked);
    _deliveryDateController.text = formatted;
    provider.setDeliveryDate(formatted);
  }

  Future<void> _saveOrder(BuildContext context) async {
    final loc = AppLocalizations.of(context)!;
    final provider = context.read<OrderDetailProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    String? formattedDate;
    try {
      formattedDate = _formatDeliveryDate(_deliveryDateController.text, loc);
    } on FormatException catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }

    _deliveryDateController.text = formattedDate ?? '';
    provider.setDeliveryDate(formattedDate);

    final success = await provider.saveOrder();
    if (!mounted) return;

    if (success) {
      navigator.pushNamedAndRemoveUntil(
        '/orders-list',
            (route) => route.isFirst,
      );
    }
  }

  String _paymentMethodLabel(AppLocalizations loc, PaymentMethod method) {
    switch (method) {
      case PaymentMethod.creditCard:
        return loc.paymentMethodCreditCard;
      case PaymentMethod.cash:
        return loc.paymentMethodCash;
      case PaymentMethod.bankTransfer:
        return loc.paymentMethodBankTransfer;
      case PaymentMethod.pix:
        return loc.paymentMethodPix;
    }
  }

  void _showCartItemsModal(BuildContext context, OrderDetailProvider provider) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final items = provider.selectedItems;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(sheetContext).size.height * 0.75,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: theme.dividerColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        loc.cartItemsModalTitle(items.length),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(sheetContext).pop(),
                      ),
                    ],
                  ),
                  const Divider(),
                  if (items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Center(child: Text(loc.noItemsInCartMessage)),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const Divider(height: 16),
                        itemBuilder: (_, index) {
                          final draft = items[index];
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
                                    const SizedBox(height: 4),
                                    Text(
                                      loc.cartItemLineLabel(
                                        draft.quantity,
                                        draft.unitPrice.toStringAsFixed(2),
                                      ),
                                      style: TextStyle(
                                        color: theme.textTheme.bodySmall?.color,
                                      ),
                                    ),
                                    if (hasDiscount) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        loc.cartItemDiscountLabel(
                                          draft.discountPercentage
                                              .toStringAsFixed(1),
                                          draft.grossTotal.toStringAsFixed(2),
                                        ),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.orange,
                                        ),
                                      ),
                                    ],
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
                    ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        loc.itemsNetTotalLabel,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'R\$ ${provider.itemsNetTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: Text(loc.orderPaymentSelectTitle)),
      body: Consumer<OrderDetailProvider>(
        builder: (context, provider, _) {
          final customerName = provider.selectedClient?.name ?? loc.noneValue;
          final carrierName = provider.selectedCarrier?.name ?? loc.noneValue;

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
                        Text(
                          loc.orderDetailsSummaryTitle,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const Divider(height: 20),
                        Row(
                          children: [
                            const Icon(
                              Icons.person,
                              size: 18,
                              color: Colors.blue,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                loc.summaryCustomerLabel(customerName),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.local_shipping,
                              size: 18,
                              color: Colors.orange,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                loc.summaryCarrierLabel(
                                  carrierName,
                                  provider.distanceKm.toStringAsFixed(1),
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.shopping_bag,
                              size: 18,
                              color: Colors.green,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                loc.summaryItemsCountLabel(
                                  provider.selectedItems.length,
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () =>
                                  _showCartItemsModal(context, provider),
                              icon: const Icon(Icons.visibility, size: 18),
                              label: Text(loc.viewItemsButton),
                            ),
                          ],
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
                        Text(
                          loc.financialBreakdownTitle,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(loc.itemsGrossTotalLabel),
                            Text(
                              'R\$ ${provider.grossTotal.toStringAsFixed(2)}',
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(loc.itemsNetTotalLabel),
                            Text(
                              'R\$ ${provider.itemsNetTotal.toStringAsFixed(2)}'
                              ,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(loc.shippingCostBreakdownLabel),
                            Text(
                              'R\$ ${provider.shippingCost.toStringAsFixed(2)}',
                            ),
                          ],
                        ),
                        if (provider.paymentMethod ==
                            PaymentMethod.creditCard) ...[
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(loc.creditCardSurchargeLabel),
                              Text(
                                'R\$ ${provider.creditCardSurcharge.
                                toStringAsFixed(2)}',
                              ),
                            ],
                          ),
                        ],
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              loc.finalOrderTotalLabel,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              'R\$ ${provider.finalOrderTotal.
                              toStringAsFixed(2)}',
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
                const SizedBox(height: 24),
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
                          loc.paymentMethodAndInstallmentsTitle,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<PaymentMethod>(
                          initialValue: provider.paymentMethod,
                          decoration: InputDecoration(
                            labelText: loc.paymentMethodLabel,
                            border: const OutlineInputBorder(),
                          ),
                          items: PaymentMethod.values.map((method) {
                            return DropdownMenuItem(
                              value: method,
                              child: Text(_paymentMethodLabel(loc, method)),
                            );
                          }).toList(),
                          onChanged: (method) {
                            if (method != null) {
                              provider.setPaymentMethod(method);
                            }
                          },
                        ),
                        if (provider.paymentMethod ==
                            PaymentMethod.creditCard) ...[
                          const SizedBox(height: 16),
                          DropdownButtonFormField<int>(
                            initialValue: provider.installments,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: loc.installmentsLabel,
                              border: const OutlineInputBorder(),
                            ),
                            items: List.generate(
                              _maxInstallments,
                                  (index) => index + 1,
                            ).map((count) {
                              final allowed = provider.orderUseCase
                                  .validateInstallments(
                                paymentMethod: provider.paymentMethod,
                                installments: count,
                                orderSubtotal: provider.itemsNetTotal,
                              );
                              return DropdownMenuItem<int>(
                                value: count,
                                enabled: allowed,
                                child: Text(
                                  loc.installmentsOptionLabel(
                                    count,
                                    allowed ? '' : loc.minAmountNotMetSuffix,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: allowed
                                        ? theme.colorScheme.onSurface
                                        : theme.disabledColor,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                provider.setInstallments(val);
                              }
                            },
                          ),
                        ],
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
                          loc.deliveryDateAndNotesTitle,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _deliveryDateController,
                          decoration: InputDecoration(
                            labelText: loc.deliveryDateLabel,
                            border: const OutlineInputBorder(),
                            hintText: loc.deliveryDateHint,
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.calendar_today),
                              tooltip: loc.selectDeliveryDateTooltip,
                              onPressed: () => _pickDeliveryDate(provider),
                            ),
                          ),
                          onChanged: provider.setDeliveryDate,
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _orderNotesController,
                          decoration: InputDecoration(
                            labelText: loc.internalOrderNotesLabel,
                            border: const OutlineInputBorder(),
                          ),
                          maxLines: 2,
                          onChanged: provider.setOrderNotes,
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _paymentNotesController,
                          maxLength: _maxPaymentNotesLength,
                          decoration: InputDecoration(
                            labelText: loc.paymentNotesLabel,
                            border: const OutlineInputBorder(),
                          ),
                          maxLines: 2,
                          onChanged: provider.setPaymentNotes,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: theme.colorScheme.primary,
                  ),
                  onPressed: provider.isSaving
                      ? null
                      : () => _saveOrder(context),
                  child: provider.isSaving
                      ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : Text(
                    loc.finalizeAndSaveOrderButton,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}