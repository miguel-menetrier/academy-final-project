import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../entities/client.dart';
import '../../../../l10n/app_localizations.dart';
import 'provider/clients_details_provider.dart';

/// Detail and form screen for viewing, creating, editing, or deleting a
/// [Client], including CNPJ, CEP, and address geocoding lookups.
class ClientDetailPage extends StatefulWidget {
  /// Identifier of an existing client to view/edit, or `null` when creating
  /// a new client.
  final int? clientId;

  /// Creates a [ClientDetailPage] for the optional [clientId].
  const ClientDetailPage({super.key, this.clientId});

  @override
  State<ClientDetailPage> createState() => _ClientDetailPageState();
}

class _ClientDetailPageState extends State<ClientDetailPage> {
  static const List<String> _businessTypes = ['Gym', 'School', 'Other'];
  static final RegExp _emailRegex = RegExp(
    r'^[\w\-.]+@([\w\-]+\.)+[\w\-]{2,4}$',
  );

  final _formKey = GlobalKey<FormState>();

  late bool _isEditing;
  late final List<TextEditingController> _addressControllers;

  final _nameController = TextEditingController();
  final _corporateNameController = TextEditingController();
  final _cnpjController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _stateController = TextEditingController();
  final _cityController = TextEditingController();
  final _cepController = TextEditingController();
  final _streetController = TextEditingController();
  final _numberController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();

  String? _selectedBusinessType;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.clientId == null;
    _addressControllers = [
      _streetController,
      _numberController,
      _cityController,
      _stateController,
      _cepController,
    ];

    for (final controller in _addressControllers) {
      controller.addListener(_onAddressChanged);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<ClientDetailProvider>();
      if (widget.clientId != null) {
        await provider.loadClient(widget.clientId!);
        if (!mounted) return;
        _populateFields(provider.client);
      } else {
        provider.clearClient();
        _latController.text = '0.0';
        _lngController.text = '0.0';
        setState(() {
          _selectedBusinessType = 'Other';
        });
      }
    });
  }

  void _onAddressChanged() {
    if (_isEditing &&
        (_latController.text.isNotEmpty || _lngController.text.isNotEmpty)) {
      _latController.text = '0.0';
      _lngController.text = '0.0';
      if (mounted) {
        setState(() {});
      }
    }
  }

  bool get _isAddressComplete {
    return _streetController.text.trim().isNotEmpty &&
        _numberController.text.trim().isNotEmpty &&
        _cityController.text.trim().isNotEmpty &&
        _stateController.text.trim().isNotEmpty &&
        _cepController.text.trim().isNotEmpty;
  }

  String _businessTypeLabel(AppLocalizations loc, String type) {
    switch (type) {
      case 'Gym':
        return loc.businessTypeGym;
      case 'School':
        return loc.businessTypeSchool;
      case 'Other':
      default:
        return loc.businessTypeOther;
    }
  }

  void _populateFields(Client? client) {
    if (client == null) return;

    _nameController.text = client.name;
    _corporateNameController.text = client.corporateName;
    _cnpjController.text = client.cnpj;
    _phoneController.text = client.phone ?? '';
    _emailController.text = client.email ?? '';
    _stateController.text = client.state ?? '';
    _cityController.text = client.city ?? '';
    _cepController.text = client.cep ?? '';
    _streetController.text = client.street ?? '';
    _numberController.text = client.number ?? '';
    _latController.text = client.latitude.toString();
    _lngController.text = client.longitude.toString();
    setState(() {
      _selectedBusinessType = _businessTypes.contains(client.type)
          ? client.type
          : 'Other';
    });
  }

  @override
  void dispose() {
    for (final controller in _addressControllers) {
      controller.removeListener(_onAddressChanged);
    }
    _nameController.dispose();
    _corporateNameController.dispose();
    _cnpjController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _stateController.dispose();
    _cityController.dispose();
    _cepController.dispose();
    _streetController.dispose();
    _numberController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  String? _optionalTrimmed(TextEditingController controller) {
    final trimmed = controller.text.trim();
    return trimmed.isEmpty ? null : trimmed;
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

    final provider = context.read<ClientDetailProvider>();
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

  Future<void> _fetchCepData() async {
    final loc = AppLocalizations.of(context)!;
    final cep = _cepController.text.trim();
    if (cep.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(loc.pleaseEnterCepFirst)));
      return;
    }

    final provider = context.read<ClientDetailProvider>();
    final data = await provider.fetchCep(cep);

    if (!mounted) return;

    if (data != null) {
      setState(() {
        _stateController.text = (data['state'] as String?) ?? '';
        _cityController.text = (data['city'] as String?) ?? '';
        _streetController.text = (data['street'] as String?) ?? '';
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(loc.addressFetchedSuccess)));
    } else if (provider.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
    }
  }

  Future<void> _fetchCoordinatesData() async {
    if (!_isAddressComplete) return;

    final loc = AppLocalizations.of(context)!;
    final provider = context.read<ClientDetailProvider>();
    final coords = await provider.fetchCoordinates(
      street: _streetController.text.trim(),
      number: _numberController.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      cep: _cepController.text.trim(),
    );

    if (!mounted) return;

    if (coords != null) {
      setState(() {
        _latController.text = (coords['latitude'] ?? 0.0).toString();
        _lngController.text = (coords['longitude'] ?? 0.0).toString();
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(loc.coordinatesFetchedSuccess)));
    } else if (provider.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
    }
  }

  Future<void> _saveClient() async {
    if (!_formKey.currentState!.validate()) return;

    final loc = AppLocalizations.of(context)!;
    final provider = context.read<ClientDetailProvider>();
    final existingClient = provider.client;

    final clientToSave = Client(
      id: widget.clientId ?? existingClient?.id,
      name: _nameController.text.trim(),
      cnpj: _cnpjController.text.trim(),
      corporateName: _corporateNameController.text.trim(),
      phone: _optionalTrimmed(_phoneController),
      email: _optionalTrimmed(_emailController),
      type: _selectedBusinessType,
      state: _optionalTrimmed(_stateController),
      city: _optionalTrimmed(_cityController),
      cep: _optionalTrimmed(_cepController),
      street: _optionalTrimmed(_streetController),
      number: _optionalTrimmed(_numberController),
      latitude:
      double.tryParse(_latController.text.trim().replaceAll(',', '.')) ??
          0.0,
      longitude:
      double.tryParse(_lngController.text.trim().replaceAll(',', '.')) ??
          0.0,
      isDeleted: existingClient?.isDeleted ?? 0,
    );

    final success = await provider.saveClient(clientToSave);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(loc.clientSavedSuccess)));
      Navigator.pop(context, true);
    } else if (provider.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
    }
  }

  Future<void> _deleteClient() async {
    if (widget.clientId == null) return;

    final loc = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(loc.deleteClientTitle),
        content: Text(loc.deleteClientConfirmation),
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
      final provider = context.read<ClientDetailProvider>();
      final success = await provider.deleteClient(widget.clientId!);
      if (success && mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(loc.clientDeletedSuccess)));
        Navigator.pop(context, true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.clientId == null ? loc.newClientTitle : loc.clientDetailsTitle,
        ),
        actions: [
          if (_isEditing)
            Selector<ClientDetailProvider, bool>(
              selector: (_, p) => p.isLoading,
              builder: (_, isLoading, _) => IconButton(
                icon: const Icon(Icons.check),
                onPressed: isLoading ? null : _saveClient,
              ),
            ),
          if (widget.clientId != null && !_isEditing)
            Selector<ClientDetailProvider, bool>(
              selector: (_, p) => p.isLoading,
              builder: (_, isLoading, _) => IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: isLoading ? null : _deleteClient,
              ),
            ),
        ],
      ),
      body: Selector<ClientDetailProvider, bool>(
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
                      Selector<ClientDetailProvider, bool>(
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
                  label: loc.clientNameLabel,
                  icon: Icons.person,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? loc.clientNameRequired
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
                DropdownButtonFormField<String>(
                  initialValue: _selectedBusinessType,
                  decoration: InputDecoration(
                    labelText: loc.businessTypeLabel,
                    prefixIcon: const Icon(Icons.category),
                    border: const OutlineInputBorder(),
                    disabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  items: _businessTypes.map((type) {
                    return DropdownMenuItem<String>(
                      value: type,
                      child: Text(_businessTypeLabel(loc, type)),
                    );
                  }).toList(),
                  onChanged: _isEditing
                      ? (newValue) {
                    setState(() {
                      _selectedBusinessType = newValue;
                    });
                  }
                      : null,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? loc.pleaseSelectBusinessType
                      : null,
                ),
                const SizedBox(height: 24),
                Text(
                  loc.addressInformationSection,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildFormField(
                        controller: _cepController,
                        label: loc.cepLabel,
                        icon: Icons.location_on,
                      ),
                    ),
                    if (_isEditing) ...[
                      const SizedBox(width: 8),
                      Selector<ClientDetailProvider, bool>(
                        selector: (_, p) => p.isFetchingCep,
                        builder: (_, isFetchingCep, _) =>
                            IconButton.filledTonal(
                              onPressed: isFetchingCep ? null : _fetchCepData,
                              icon: isFetchingCep
                                  ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                                  : const Icon(Icons.search),
                              tooltip: loc.fetchCepTooltip,
                            ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                _buildFormField(
                  controller: _streetController,
                  label: loc.streetLabel,
                  icon: Icons.streetview,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: _buildFormField(
                        controller: _numberController,
                        label: loc.numberLabel,
                        icon: Icons.tag,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: _buildFormField(
                        controller: _cityController,
                        label: loc.cityLabel,
                        icon: Icons.location_city,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildFormField(
                  controller: _stateController,
                  label: loc.stateLabel,
                  icon: Icons.map,
                ),
                const SizedBox(height: 24),
                Text(
                  loc.coordinatesSection,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildFormField(
                        controller: _latController,
                        label: loc.latitudeLabel,
                        icon: Icons.explore,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildFormField(
                        controller: _lngController,
                        label: loc.longitudeLabel,
                        icon: Icons.explore,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_isEditing)
                  Selector<ClientDetailProvider, bool>(
                    selector: (_, p) => p.isFetchingCoordinates,
                    builder: (_, isFetchingCoordinates, _) =>
                        ElevatedButton.icon(
                          onPressed:
                          (_isAddressComplete && !isFetchingCoordinates)
                              ? _fetchCoordinatesData
                              : null,
                          icon: isFetchingCoordinates
                              ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                              : const Icon(Icons.gps_fixed),
                          label: Text(loc.fetchCoordinatesButton),
                        ),
                  ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: widget.clientId != null
          ? FloatingActionButton(
        onPressed: () {
          setState(() {
            if (_isEditing) {
              _populateFields(
                context.read<ClientDetailProvider>().client,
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
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      enabled: _isEditing,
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