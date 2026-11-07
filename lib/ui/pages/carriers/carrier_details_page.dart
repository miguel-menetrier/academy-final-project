import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../entities/carrier.dart';
import 'provider/carrier_details_provider.dart';

class CarrierDetailPage extends StatefulWidget {
  final int? carrierId;

  const CarrierDetailPage({super.key, this.carrierId});

  @override
  State<CarrierDetailPage> createState() => _CarrierDetailPageState();
}

class _CarrierDetailPageState extends State<CarrierDetailPage> {
  final _formKey = GlobalKey<FormState>();

  late bool _isEditing;

  // Controllers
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
    final cnpj = _cnpjController.text.trim();
    if (cnpj.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a CNPJ first.')),
      );
      return;
    }

    final provider = context.read<CarrierDetailProvider>();
    final data = await provider.fetchCnpj(cnpj);

    if (data != null) {
      setState(() {
        if (data['nome_fantasia'] != null &&
            (data['nome_fantasia'] as String).isNotEmpty) {
          _nameController.text = data['nome_fantasia'];
        } else if (data['razao_social'] != null) {
          _nameController.text = data['razao_social'];
        }
        if (data['razao_social'] != null) {
          _corporateNameController.text = data['razao_social'];
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Company data fetched successfully!')),
      );
    } else if (provider.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
    }
  }

  Future<void> _saveCarrier() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<CarrierDetailProvider>();
    final existingCarrier = provider.carrier;

    final carrierToSave = Carrier(
      id: widget.carrierId ?? existingCarrier?.id,
      name: _nameController.text.trim(),
      corporateName: _corporateNameController.text.trim(),
      cnpj: _cnpjController.text.trim(),
      email: _emailController.text.trim().isEmpty
          ? null
          : _emailController.text.trim(),
      phone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      costPerKm: double.tryParse(_costPerKmController.text) ?? 0.0,
      minimumPrice: double.tryParse(_minimumPriceController.text) ?? 0.0,
      isDeleted: existingCarrier?.isDeleted ?? 0,
    );

    final success = await provider.saveCarrier(carrierToSave);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Carrier saved successfully!')),
      );
      Navigator.pop(context);
    } else if (mounted && provider.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
    }
  }

  Future<void> _deleteCarrier() async {
    if (widget.carrierId == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Carrier'),
        content: const Text('Are you sure you want to delete this carrier?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final provider = context.read<CarrierDetailProvider>();
      final success = await provider.deleteCarrier(widget.carrierId!);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Carrier deleted successfully!')),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CarrierDetailProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.carrierId == null ? 'New Carrier' : 'Carrier Details',
            ),
            actions: [
              if (_isEditing)
                IconButton(
                  icon: const Icon(Icons.check),
                  onPressed: provider.isLoading ? null : _saveCarrier,
                ),
              if (widget.carrierId != null && !_isEditing)
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: provider.isLoading ? null : _deleteCarrier,
                ),
            ],
          ),
          body: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // CNPJ & Fetch Button
                        Row(
                          children: [
                            Expanded(
                              child: _buildFormField(
                                controller: _cnpjController,
                                label: 'CNPJ',
                                icon: Icons.badge,
                                validator: (value) =>
                                    value == null || value.isEmpty
                                    ? 'CNPJ is required'
                                    : null,
                              ),
                            ),
                            if (_isEditing) ...[
                              const SizedBox(width: 8),
                              IconButton.filledTonal(
                                onPressed: provider.isFetchingCnpj
                                    ? null
                                    : _fetchCnpjData,
                                icon: provider.isFetchingCnpj
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.search),
                                tooltip: 'Fetch CNPJ Data',
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 12),

                        _buildFormField(
                          controller: _nameController,
                          label: 'Carrier Name',
                          icon: Icons.local_shipping,
                          validator: (value) => value == null || value.isEmpty
                              ? 'Carrier name is required'
                              : null,
                        ),
                        const SizedBox(height: 12),

                        _buildFormField(
                          controller: _corporateNameController,
                          label: 'Corporate Name',
                          icon: Icons.business,
                          validator: (value) => value == null || value.isEmpty
                              ? 'Corporate name is required'
                              : null,
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              child: _buildFormField(
                                controller: _phoneController,
                                label: 'Phone',
                                icon: Icons.phone,
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter an phone number';
                                  }
                                  if (value.length < 11) {
                                    return 'Please enter a valid phone number';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildFormField(
                                controller: _emailController,
                                label: 'Email',
                                icon: Icons.email,
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter an email';
                                  }

                                  final emailRegex = RegExp(
                                    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                                  );
                                  if (!emailRegex.hasMatch(value.trim())) {
                                    return 'Please enter a valid email';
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
                                label: 'Cost per KM (R\$)',
                                icon: Icons.monetization_on,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Required';
                                  }
                                  if (double.tryParse(value) == null ||
                                      double.parse(value) < 0) {
                                    return 'Invalid value';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildFormField(
                                controller: _minimumPriceController,
                                label: 'Minimum Price (R\$)',
                                icon: Icons.price_check,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Required';
                                  }
                                  if (double.tryParse(value) == null ||
                                      double.parse(value) < 0) {
                                    return 'Invalid value';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
          floatingActionButton: widget.carrierId != null
              ? FloatingActionButton(
                  onPressed: () {
                    setState(() {
                      if (_isEditing) {
                        _populateFields(provider.carrier);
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
      },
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
