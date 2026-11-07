import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../entities/client.dart';
import 'provider/clients_details_provider.dart';

class ClientDetailPage extends StatefulWidget {
  final int? clientId;

  const ClientDetailPage({super.key, this.clientId});

  @override
  State<ClientDetailPage> createState() => _ClientDetailPageState();
}

class _ClientDetailPageState extends State<ClientDetailPage> {
  final _formKey = GlobalKey<FormState>();

  late bool _isEditing;

  // Controllers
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
  final List<String> _businessTypes = ['Gym', 'School', 'Other'];

  @override
  void initState() {
    super.initState();
    _isEditing = widget.clientId == null;

    final addressControllers = [
      _streetController,
      _numberController,
      _cityController,
      _stateController,
      _cepController,
    ];
    for (var controller in addressControllers) {
      controller.addListener(_onAddressChanged);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<ClientDetailProvider>();
      if (widget.clientId != null) {
        await provider.loadClient(widget.clientId!);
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
    if (_isEditing) {
      if (_latController.text.isNotEmpty || _lngController.text.isNotEmpty) {
        setState(() {
          _latController.text = '0.0';
          _lngController.text = '0.0';
        });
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

  void _populateFields(Client? client) {
    if (client != null) {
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
  }

  @override
  void dispose() {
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

  Future<void> _fetchCnpjData() async {
    final cnpj = _cnpjController.text.trim();
    if (cnpj.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a CNPJ first.')),
      );
      return;
    }

    final provider = context.read<ClientDetailProvider>();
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

  Future<void> _fetchCepData() async {
    final cep = _cepController.text.trim();
    if (cep.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a CEP first.')),
      );
      return;
    }

    final provider = context.read<ClientDetailProvider>();
    final data = await provider.fetchCep(cep);

    if (data != null) {
      setState(() {
        _stateController.text = data['state'] ?? '';
        _cityController.text = data['city'] ?? '';
        _streetController.text = data['street'] ?? '';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Address fetched successfully!')),
      );
    } else if (provider.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
    }
  }

  Future<void> _fetchCoordinatesData() async {
    if (!_isAddressComplete) return;

    final provider = context.read<ClientDetailProvider>();
    final coords = await provider.fetchCoordinates(
      street: _streetController.text.trim(),
      number: _numberController.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      cep: _cepController.text.trim(),
    );

    if (coords != null) {
      setState(() {
        _latController.text = (coords['latitude'] ?? 0.0).toString();
        _lngController.text = (coords['longitude'] ?? 0.0).toString();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Coordinates fetched successfully!')),
      );
    } else if (provider.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
    }
  }

  Future<void> _saveClient() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ClientDetailProvider>();
    final existingClient = provider.client;

    final clientToSave = Client(
      id: widget.clientId ?? existingClient?.id,
      name: _nameController.text.trim(),
      cnpj: _cnpjController.text.trim(),
      corporateName: _corporateNameController.text.trim(),
      phone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      email: _emailController.text.trim().isEmpty
          ? null
          : _emailController.text.trim(),
      type: _selectedBusinessType,
      state: _stateController.text.trim().isEmpty
          ? null
          : _stateController.text.trim(),
      city: _cityController.text.trim().isEmpty
          ? null
          : _cityController.text.trim(),
      cep: _cepController.text.trim().isEmpty
          ? null
          : _cepController.text.trim(),
      street: _streetController.text.trim().isEmpty
          ? null
          : _streetController.text.trim(),
      number: _numberController.text.trim().isEmpty
          ? null
          : _numberController.text.trim(),
      latitude: double.tryParse(_latController.text) ?? 0.0,
      longitude: double.tryParse(_lngController.text) ?? 0.0,
      isDeleted: existingClient?.isDeleted ?? 0,
    );

    final success = await provider.saveClient(clientToSave);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Client saved successfully!')),
      );
      Navigator.pop(context);
    } else if (mounted && provider.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
    }
  }

  Future<void> _deleteClient() async {
    if (widget.clientId == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Client'),
        content: const Text('Are you sure you want to delete this client?'),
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
      final provider = context.read<ClientDetailProvider>();
      final success = await provider.deleteClient(widget.clientId!);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Client deleted successfully!')),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ClientDetailProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.clientId == null ? 'New Client' : 'Client Details',
            ),
            actions: [
              if (_isEditing)
                IconButton(
                  icon: const Icon(Icons.check),
                  onPressed: provider.isLoading ? null : _saveClient,
                ),
              if (widget.clientId != null && !_isEditing)
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: provider.isLoading ? null : _deleteClient,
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
                          label: 'Client Name',
                          icon: Icons.person,
                          validator: (value) => value == null || value.isEmpty
                              ? 'Client name is required'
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

                        // Business Type Dropdown
                        DropdownButtonFormField<String>(
                          initialValue: _selectedBusinessType,
                          decoration: InputDecoration(
                            labelText: 'Business Type',
                            prefixIcon: const Icon(Icons.category),
                            border: const OutlineInputBorder(),
                            disabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                              ),
                            ),
                          ),
                          items: _businessTypes.map((String type) {
                            return DropdownMenuItem<String>(
                              value: type,
                              child: Text(type),
                            );
                          }).toList(),
                          onChanged: _isEditing
                              ? (String? newValue) {
                                  setState(() {
                                    _selectedBusinessType = newValue;
                                  });
                                }
                              : null,
                          validator: (value) => value == null || value.isEmpty
                              ? 'Please select a business type'
                              : null,
                        ),
                        const SizedBox(height: 24),

                        // Address Section Header
                        const Text(
                          'Address Information',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // CEP & Fetch Button
                        Row(
                          children: [
                            Expanded(
                              child: _buildFormField(
                                controller: _cepController,
                                label: 'CEP',
                                icon: Icons.location_on,
                              ),
                            ),
                            if (_isEditing) ...[
                              const SizedBox(width: 8),
                              IconButton.filledTonal(
                                onPressed: provider.isFetchingCep
                                    ? null
                                    : _fetchCepData,
                                icon: provider.isFetchingCep
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.search),
                                tooltip: 'Fetch Address by CEP',
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 12),

                        _buildFormField(
                          controller: _streetController,
                          label: 'Street',
                          icon: Icons.streetview,
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: _buildFormField(
                                controller: _numberController,
                                label: 'Number',
                                icon: Icons.tag,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 3,
                              child: _buildFormField(
                                controller: _cityController,
                                label: 'City',
                                icon: Icons.location_city,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        _buildFormField(
                          controller: _stateController,
                          label: 'State',
                          icon: Icons.map,
                        ),
                        const SizedBox(height: 24),

                        // Coordinates Section Header
                        const Text(
                          'Coordinates',
                          style: TextStyle(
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
                                label: 'Latitude',
                                icon: Icons.explore,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildFormField(
                                controller: _lngController,
                                label: 'Longitude',
                                icon: Icons.explore,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        if (_isEditing)
                          ElevatedButton.icon(
                            onPressed:
                                (_isAddressComplete &&
                                    !provider.isFetchingCoordinates)
                                ? _fetchCoordinatesData
                                : null,
                            icon: provider.isFetchingCoordinates
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.gps_fixed),
                            label: const Text('Fetch Coordinates'),
                          ),
                      ],
                    ),
                  ),
                ),
          floatingActionButton: widget.clientId != null
              ? FloatingActionButton(
                  onPressed: () {
                    setState(() {
                      if (_isEditing) {
                        _populateFields(provider.client);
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
