import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../../../entities/order.dart';
import '../../../../entities/store_settings.dart';
import '../ui/pages/orders/providers/order_detail_provider.dart';

/// Generates and shares a PDF receipt for an order.
class OrderReceiptPdfService {
  /// Builds an order receipt PDF and shares it via the system share sheet.
  Future<void> shareOrderReceipt({
    required OrderDetailProvider provider,
    int? orderId,
    StoreSettings? storeSettings,
  }) async {
    final pdf = pw.Document();

    final settings = storeSettings ?? provider.storeSettings;
    final client = provider.selectedClient;
    final carrier = provider.selectedCarrier;
    final items = provider.selectedItems;

    final storeTitle = _resolveStoreTitle(settings);
    final storeCnpj = settings?.cnpj.trim() ?? '';
    final storeAddress = _formatStoreAddress(settings);
    final logoBytes = await _loadLogoBytes(settings?.logoPath);

    // Adjust if your Client or Carrier entities use different property names
    // (e.g., document instead of cnpj, or fullAddress instead of address).
    final clientCnpj =
        _tryReadString(() => (client as dynamic)?.cnpj) ??
            _tryReadString(() => (client as dynamic)?.document) ??
            'N/A';

    final carrierCnpj =
        _tryReadString(() => (carrier as dynamic)?.cnpj) ??
            _tryReadString(() => (carrier as dynamic)?.document) ??
            'N/A';

    final paymentLabel = _formatPaymentMethod(provider.paymentMethod);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          // Header: Store Logo + Store Info + Order Title
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    if (logoBytes != null && logoBytes.isNotEmpty) ...[
                      pw.Container(
                        width: 56,
                        height: 56,
                        margin: const pw.EdgeInsets.only(right: 12),
                        child: pw.Image(
                          pw.MemoryImage(logoBytes),
                          fit: pw.BoxFit.contain,
                        ),
                      ),
                    ],
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            storeTitle,
                            style: pw.TextStyle(
                              fontSize: 15,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          if (settings != null &&
                              settings.corporateName.trim().isNotEmpty &&
                              settings.corporateName.trim() !=
                                  settings.storeName.trim())
                            pw.Text(
                              settings.corporateName.trim(),
                              style: const pw.TextStyle(fontSize: 9.5),
                            ),
                          if (storeCnpj.isNotEmpty)
                            pw.Text(
                              'CNPJ: $storeCnpj',
                              style: const pw.TextStyle(fontSize: 10),
                            ),
                          if (storeAddress.isNotEmpty)
                            pw.Text(
                              storeAddress,
                              style: const pw.TextStyle(fontSize: 10),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(width: 12),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'COMPROVANTE DO PEDIDO',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    orderId != null ? 'Pedido #$orderId' : 'Pedido',
                    style: const pw.TextStyle(fontSize: 11),
                  ),
                  if (provider.deliveryDate != null &&
                      provider.deliveryDate!.isNotEmpty)
                    pw.Text(
                      'Entrega: ${provider.deliveryDate}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Divider(),
          pw.SizedBox(height: 10),

          // Client & Carrier / Shipping Info
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'CLIENTE',
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Nome: ${client?.name ?? 'N/A'}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                    pw.Text(
                      'CNPJ: $clientCnpj',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(width: 16),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'TRANSPORTADORA E FRETE',
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Transportadora: ${carrier?.name ?? 'N/A'}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                    pw.Text(
                      'CNPJ: $carrierCnpj',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                    pw.Text(
                      'Distância: ${provider.distanceKm.toStringAsFixed(1)} km',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                    pw.Text(
                      'Custo do frete: '
                          'R\$ ${provider.shippingCost.toStringAsFixed(2)}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 18),

          // Items Table
          pw.Text(
            'ITENS DO PEDIDO',
            style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: const ['Produto', 'Qtd', 'Valor Unit.', 'Desc.', 'Total'],
            data: items.map((draft) {
              return [
                draft.product.name,
                draft.quantity.toString(),
                'R\$ ${draft.unitPrice.toStringAsFixed(2)}',
                '${draft.discountPercentage.toStringAsFixed(1)}%',
                'R\$ ${draft.netTotal.toStringAsFixed(2)}',
              ];
            }).toList(),
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 10,
            ),
            cellStyle: const pw.TextStyle(fontSize: 9.5),
            cellAlignments: {
              0: pw.Alignment.centerLeft,
              1: pw.Alignment.centerRight,
              2: pw.Alignment.centerRight,
              3: pw.Alignment.centerRight,
              4: pw.Alignment.centerRight,
            },
          ),
          pw.SizedBox(height: 16),

          // Payment & Financial Totals (orderNotes is intentionally omitted)
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'PAGAMENTO',
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      provider.paymentMethod == PaymentMethod.creditCard
                          ? 'Forma: $paymentLabel (${provider.installments}x)'
                          : 'Forma: $paymentLabel',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                    if (provider.paymentNotes.trim().isNotEmpty) ...[
                      pw.SizedBox(height: 8),
                      pw.Text(
                        'Observações de pagamento:',
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        provider.paymentNotes.trim(),
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    ],
                  ],
                ),
              ),
              pw.SizedBox(width: 24),
              pw.SizedBox(
                width: 215,
                child: pw.Column(
                  children: [
                    _pdfTotalRow(
                      'Total Bruto dos Itens:',
                      'R\$ ${provider.grossTotal.toStringAsFixed(2)}',
                    ),
                    _pdfTotalRow(
                      'Total Líquido dos Itens:',
                      'R\$ ${provider.itemsNetTotal.toStringAsFixed(2)}',
                    ),
                    _pdfTotalRow(
                      'Custo do Frete:',
                      'R\$ ${provider.shippingCost.toStringAsFixed(2)}',
                    ),
                    if (provider.paymentMethod == PaymentMethod.creditCard)
                      _pdfTotalRow(
                        'Acréscimo Cartão (4%):',
                        'R\$ ${provider.creditCardSurcharge.toStringAsFixed(2)}'
                        ,
                      ),
                    pw.Divider(),
                    _pdfTotalRow(
                      'Total Final:',
                      'R\$ ${provider.finalOrderTotal.toStringAsFixed(2)}',
                      isBold: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );

    final bytes = await pdf.save();
    final tempDir = await getTemporaryDirectory();
    final fileName = orderId != null
        ? 'comprovante_pedido_$orderId.pdf'
        : 'comprovante_pedido.pdf';
    final file = File('${tempDir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        text: orderId != null
            ? 'Comprovante do Pedido #$orderId'
            : 'Comprovante do Pedido',
      ),
    );
  }

  String _resolveStoreTitle(StoreSettings? settings) {
    if (settings == null) return 'Loja';
    if (settings.storeName.trim().isNotEmpty) return settings.storeName.trim();
    if (settings.corporateName.trim().isNotEmpty) {
      return settings.corporateName.trim();
    }
    return 'Loja';
  }

  String _formatStoreAddress(StoreSettings? settings) {
    if (settings == null) return '';

    final streetAndNumber = [
      settings.street.trim(),
      settings.number.trim(),
    ].where((part) => part.isNotEmpty).join(', ');

    final cityAndState = [
      settings.city.trim(),
      settings.state.trim(),
    ].where((part) => part.isNotEmpty).join('/');

    final cep = settings.cep.trim().isNotEmpty
        ? 'CEP ${settings.cep.trim()}'
        : '';

    final segments = [
      if (streetAndNumber.isNotEmpty) streetAndNumber,
      if (cityAndState.isNotEmpty) cityAndState,
      if (cep.isNotEmpty) cep,
    ];

    return segments.join(' - ');
  }

  Future<Uint8List?> _loadLogoBytes(String? logoPath) async {
    if (logoPath == null || logoPath.trim().isEmpty) return null;
    final trimmed = logoPath.trim();

    try {
      final file = File(trimmed);
      if (await file.exists()) {
        return await file.readAsBytes();
      }
    } catch (_) {
      // Not a valid local file path; try asset bundle below.
    }

    try {
      final byteData = await rootBundle.load(trimmed);
      return byteData.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  pw.Widget _pdfTotalRow(
      String label,
      String value, {
        bool isBold = false,
      }) {
    final style = pw.TextStyle(
      fontSize: isBold ? 11 : 10,
      fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
    );
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: style),
          pw.Text(value, style: style),
        ],
      ),
    );
  }

  String _formatPaymentMethod(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.creditCard:
        return 'Cartão de Crédito';
      case PaymentMethod.cash:
        return 'Dinheiro';
      case PaymentMethod.bankTransfer:
        return 'Transferência (TED/DOC)';
      case PaymentMethod.pix:
        return 'PIX';
    }
  }

  String? _tryReadString(dynamic Function() getter) {
    try {
      final value = getter();
      if (value == null) return null;
      final str = value.toString().trim();
      return str.isEmpty ? null : str;
    } catch (_) {
      return null;
    }
  }
}