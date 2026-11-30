import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../entities/carrier.dart';
import '../../../../l10n/app_localizations.dart';
import 'provider/carrier_details_provider.dart';

/// Detail and form screen for viewing, creating, editing, or deleting a
/// [Carrier].
class CarrierDetailPage extends StatefulWidget {
  /// Identifier of an existing carrier to view/edit, or `null` when creating
  /// a new carrier.
  final int? carrierId;

  /// Creates a [CarrierDetailPage] for the optional [carrierId].
  const CarrierDetailPage({super.key, this.carrierId});

  @override
  State<CarrierDetailPage> createState() => _CarrierDetailPageState();
}

class _CarrierDetailPageState extends State<CarrierDetailPage> {
  static final RegExp _emailRegex = RegExp(
    r'^[\w\-.]+@([\w\-]+\.)+[\w\-]{2,4}$',
  );

  final _formKey = GlobalKey<FormState>();

  late bool _isEditing;

  final _nameController = TextEditingController();
  final _corporateNameController = TextEditingController();
  final _cnpjController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _costPerKmController = TextEditingController();
  final _minimumPriceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _isEditing = widget.carrierId == null;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<CarrierDetailProvider>();
      if (widget.carrierId != null) {
        await provider.loadCarrier(widget.carrierId!);
        if (!mounted) return;
        _populateFields(provider.carrier);
      } else {
        provider.clearCarrier();
      }
    });
  }

  void _populateFields(Carrier? carrier) {
    if (carrier != null) {
      _nameController.text = carrier.name;
      _corporateNameController.text = carrier.corporateName;
      _cnpjController.text = carrier.cnpj;
      _emailController.text = carrier.email ?? '';
      _phoneController.text = carrier.phone ?? '';
      _costPerKmController.text = carrier.costPerKm.toString();
      _minimumPriceController.text = carrier.minimumPrice.toString();
      setState(() {});
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _corporateNameController.dispose();
    _cnpjController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _costPerKmController.dispose();
    _minimumPriceController.dispose();
    super.dispose();
  }

  Future<void> _fetchCnpjData() async {
    final loc = AppLocalizations.of(context)!;
    final cnpj = _cnpjController.text.trim();
    if (cnpj.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(loc.pleaseEnterCnpjFirst)));
      return;
    }

    final provider = context.read<CarrierDetailProvider>();
    final data = await provider.fetchCnpj(cnpj);

    if (!mounted) return;

    if (data != null) {
      setState(() {
        final fantasyName = data['nome_fantasia'] as String?;
        final corporateName = data['razao_social'] as String?;

        if (fantasyName != null && fantasyName.isNotEmpty) {
          _nameController.text = fantasyName;
        } else if (corporateName != null) {
          _nameController.text = corporateName;
        }
        if (corporateName != null) {
          _corporateNameController.text = corporateName;
        }
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(loc.cnpjFetchedSuccess)));
    } else if (provider.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
    }
  }

  Future<void> _saveCarrier() async {
    if (!_formKey.currentState!.validate()) return;

    final loc = AppLocalizations.of(context)!;
    final provider = context.read<CarrierDetailProvider>();
    final existingCarrier = provider.carrier;
    final trimmedEmail = _emailController.text.trim();
    final trimmedPhone = _phoneController.text.trim();

    final carrierToSave = Carrier(
      id: widget.carrierId ?? existingCarrier?.id,
      name: _nameController.text.trim(),
      corporateName: _corporateNameController.text.trim(),
      cnpj: _cnpjController.text.trim(),
      email: trimmedEmail.isEmpty ? null : trimmedEmail,
      phone: trimmedPhone.isEmpty ? null : trimmedPhone,
      costPerKm: double.tryParse(_costPerKmController.text.trim()) ?? 0.0,
      minimumPrice: double.tryParse(_minimumPriceController.text.trim()) ?? 0.0,
      isDeleted: existingCarrier?.isDeleted ?? 0,
    );

    final success = await provider.saveCarrier(carrierToSave);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(loc.carrierSavedSuccess)));
      Navigator.pop(context, true);
    } else if (provider.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
    }
  }

  Future<void> _deleteCarrier() async {
    if (widget.carrierId == null) return;

    final loc = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(loc.deleteCarrierTitle),
        content: Text(loc.deleteCarrierConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(loc.cancelAction),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(loc.deleteAction),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final provider = context.read<CarrierDetailProvider>();
      final success = await provider.deleteCarrier(widget.carrierId!);
      if (success && mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(loc.carrierDeletedSuccess)));
        Navigator.pop(context, true);
      }
    }
  }

  String? _validateNonNegativeDecimal(String? value, AppLocalizations loc) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return loc.requiredField;
    }
    final parsed = double.tryParse(trimmed.replaceAll(',', '.'));
    if (parsed == null || parsed < 0) {
      return loc.invalidValue;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.carrierId == null
              ? loc.newCarrierTitle
              : loc.carrierDetailsTitle,
        ),
        actions: [
          if (_isEditing)
            Selector<CarrierDetailProvider, bool>(
              selector: (_, p) => p.isLoading,
              builder: (_, isLoading, _) => IconButton(
                icon: const Icon(Icons.check),
                onPressed: isLoading ? null : _saveCarrier,
              ),
            ),
          if (widget.carrierId != null && !_isEditing)
            Selector<CarrierDetailProvider, bool>(
              selector: (_, p) => p.isLoading,
              builder: (_, isLoading, _) => IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: isLoading ? null : _deleteCarrier,
              ),
            ),
        ],
      ),
      body: Selector<CarrierDetailProvider, bool>(
        selector: (_, p) => p.isLoading,
        builder: (context, isLoading, formChild) {
          if (isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return formChild!;
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildFormField(
                        controller: _cnpjController,
                        label: loc.cnpjLabel,
                        icon: Icons.badge,
                        validator: (value) =>
                        value == null || value.trim().isEmpty
                            ? loc.cnpjRequired
                            : null,
                      ),
                    ),
                    if (_isEditing) ...[
                      const SizedBox(width: 8),
                      Selector<CarrierDetailProvider, bool>(
                        selector: (_, p) => p.isFetchingCnpj,
                        builder: (_, isFetchingCnpj, _) =>
                            IconButton.filledTonal(
                              onPressed: isFetchingCnpj ? null : _fetchCnpjData,
                              icon: isFetchingCnpj
                                  ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                                  : const Icon(Icons.search),
                              tooltip: loc.fetchCnpjTooltip,
                            ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                _buildFormField(
                  controller: _nameController,
                  label: loc.carrierNameLabel,
                  icon: Icons.local_shipping,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? loc.carrierNameRequired
                      : null,
                ),
                const SizedBox(height: 12),
                _buildFormField(
                  controller: _corporateNameController,
                  label: loc.corporateNameLabel,
                  icon: Icons.business,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? loc.corporateNameRequired
                      : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildFormField(
                        controller: _phoneController,
                        label: loc.phoneLabel,
                        icon: Icons.phone,
                        validator: (value) {
                          final trimmed = value?.trim() ?? '';
                          if (trimmed.isEmpty) {
                            return loc.pleaseEnterPhoneNumber;
                          }
                          if (trimmed.length < 11) {
                            return loc.pleaseEnterValidPhoneNumber;
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildFormField(
                        controller: _emailController,
                        label: loc.emailLabel,
                        icon: Icons.email,
                        validator: (value) {
                          final trimmed = value?.trim() ?? '';
                          if (trimmed.isEmpty) {
                            return loc.pleaseEnterEmail;
                          }
                          if (!_emailRegex.hasMatch(trimmed)) {
                            return loc.pleaseEnterValidEmail;
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildFormField(
                        controller: _costPerKmController,
                        label: loc.costPerKmLabel,
                        icon: Icons.monetization_on,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (value) =>
                            _validateNonNegativeDecimal(value, loc),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildFormField(
                        controller: _minimumPriceController,
                        label: loc.minimumPriceLabel,
                        icon: Icons.price_check,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (value) =>
                            _validateNonNegativeDecimal(value, loc),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: widget.carrierId != null
          ? FloatingActionButton(
        onPressed: () {
          setState(() {
            if (_isEditing) {
              _populateFields(
                context.read<CarrierDetailProvider>().carrier,
              );
              _isEditing = false;
            } else {
              _isEditing = true;
            }
          });
        },
        child: Icon(_isEditing ? Icons.close : Icons.edit),
      )
          : null,
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      enabled: _isEditing,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
        disabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      validator: validator,
    );
  }
}