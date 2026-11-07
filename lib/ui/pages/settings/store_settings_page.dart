import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../entities/store_settings.dart';
import '../../../database/image_picker_datasource.dart';
import 'provider/store_settings_provider.dart';

class StoreSettingsPage extends StatefulWidget {
  const StoreSettingsPage({super.key});

  @override
  State<StoreSettingsPage> createState() => _StoreSettingsPageState();
}

class _StoreSettingsPageState extends State<StoreSettingsPage> {
  final _formKey = GlobalKey<FormState>();

  bool _isEditing = false;
  late final ImageFileRepository _imageRepository;

  // Controllers
  final _storeNameController = TextEditingController();
  final _corporateNameController = TextEditingController();
  final _cnpjController = TextEditingController();
  final _stateController = TextEditingController();
  final _cityController = TextEditingController();
  final _cepController = TextEditingController();
  final _streetController = TextEditingController();
  final _numberController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();

  String _logoPath = '';

  @override
  void initState() {
    super.initState();
    _imageRepository = ImageFileRepository();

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
      final provider = context.read<StoreSettingsProvider>();
      await provider.loadStoreSettings();
      _populateFields(provider.settings);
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

  void _populateFields(StoreSettings? settings) {
    if (settings != null) {
      _storeNameController.text = settings.storeName;
      _corporateNameController.text = settings.corporateName;
      _cnpjController.text = settings.cnpj;
      _stateController.text = settings.state;
      _cityController.text = settings.city;
      _cepController.text = settings.cep;
      _streetController.text = settings.street;
      _numberController.text = settings.number;
      _latController.text = settings.latitude.toString();
      _lngController.text = settings.longitude.toString();
      setState(() {
        _logoPath = settings.logoPath;
      });
    }
  }

  @override
  void dispose() {
    _storeNameController.dispose();
    _corporateNameController.dispose();
    _cnpjController.dispose();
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

    final provider = context.read<StoreSettingsProvider>();
    final data = await provider.fetchCnpj(cnpj);

    if (data != null) {
      setState(() {
        if (data['nome_fantasia'] != null &&
            (data['nome_fantasia'] as String).isNotEmpty) {
          _storeNameController.text = data['nome_fantasia'];
        } else if (data['razao_social'] != null) {
          _storeNameController.text = data['razao_social'];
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

    final provider = context.read<StoreSettingsProvider>();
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

    final provider = context.read<StoreSettingsProvider>();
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

  Future<void> _pickImage() async {
    await showModalBottomSheet(
      context: context,
      builder: (_) => SafetyImageSourceDialog(
        onCameraSelected: () async {
          Navigator.pop(context);
          final path = await _imageRepository.pickImageFromCamera();
          if (path != null) setState(() => _logoPath = path);
        },
        onGallerySelected: () async {
          Navigator.pop(context);
          final path = await _imageRepository.pickImageFromGallery();
          if (path != null) setState(() => _logoPath = path);
        },
      ),
    );
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<StoreSettingsProvider>();
    final currentSettings = provider.settings;

    final updatedSettings = StoreSettings(
      id: currentSettings?.id,
      storeName: _storeNameController.text.trim(),
      corporateName: _corporateNameController.text.trim(),
      cnpj: _cnpjController.text.trim(),
      logoPath: _logoPath,
      state: _stateController.text.trim(),
      city: _cityController.text.trim(),
      cep: _cepController.text.trim(),
      street: _streetController.text.trim(),
      number: _numberController.text.trim(),
      latitude: double.tryParse(_latController.text) ?? 0.0,
      longitude: double.tryParse(_lngController.text) ?? 0.0,
    );

    final success = await provider.saveStoreSettings(updatedSettings);

    if (success && mounted) {
      setState(() => _isEditing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Store settings saved successfully!')),
      );
    } else if (mounted && provider.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StoreSettingsProvider>(
      builder: (context, provider, _) {
        final settings = provider.settings;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Store Settings'),
            actions: [
              if (_isEditing)
                IconButton(
                  icon: const Icon(Icons.check),
                  onPressed: provider.isLoading ? null : _saveSettings,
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
                        Center(
                          child: Stack(
                            children: [
                              CircleAvatar(
                                radius: 50,
                                backgroundColor: Colors.grey.shade300,
                                backgroundImage: _logoPath.isNotEmpty
                                    ? FileImage(File(_logoPath))
                                    : null,
                                child: _logoPath.isEmpty
                                    ? const Icon(
                                        Icons.store,
                                        size: 50,
                                        color: Colors.grey,
                                      )
                                    : null,
                              ),
                              if (_isEditing)
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: CircleAvatar(
                                    backgroundColor: Theme.of(
                                      context,
                                    ).primaryColor,
                                    radius: 18,
                                    child: IconButton(
                                      icon: const Icon(
                                        Icons.camera_alt,
                                        size: 18,
                                        color: Colors.white,
                                      ),
                                      onPressed: _pickImage,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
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
                          controller: _storeNameController,
                          label: 'Store Name',
                          icon: Icons.storefront,
                          validator: (value) => value == null || value.isEmpty
                              ? 'Store name is required'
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
                        const SizedBox(height: 24),
                        const Text(
                          'Store Address',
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
                                controller: _cepController,
                                label: 'CEP',
                                icon: Icons.location_on,
                                validator: (value) =>
                                    value == null || value.isEmpty
                                    ? 'CEP is required'
                                    : null,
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
                          validator: (value) => value == null || value.isEmpty
                              ? 'Street is required'
                              : null,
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
                                validator: (value) =>
                                    value == null || value.isEmpty
                                    ? 'Number is required'
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 3,
                              child: _buildFormField(
                                controller: _cityController,
                                label: 'City',
                                icon: Icons.location_city,
                                validator: (value) =>
                                    value == null || value.isEmpty
                                    ? 'City is required'
                                    : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildFormField(
                          controller: _stateController,
                          label: 'State',
                          icon: Icons.map,
                          validator: (value) => value == null || value.isEmpty
                              ? 'State is required'
                              : null,
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Store Coordinates',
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
                                validator: (value) =>
                                    value == null || value.isEmpty
                                    ? 'Latitude required'
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildFormField(
                                controller: _lngController,
                                label: 'Longitude',
                                icon: Icons.explore,
                                validator: (value) =>
                                    value == null || value.isEmpty
                                    ? 'Longitude required'
                                    : null,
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
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              setState(() {
                if (_isEditing) {
                  _populateFields(settings);
                  _isEditing = false;
                } else {
                  _isEditing = true;
                }
              });
            },
            child: Icon(_isEditing ? Icons.close : Icons.edit),
          ),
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

class SafetyImageSourceDialog extends StatelessWidget {
  final VoidCallback onCameraSelected;
  final VoidCallback onGallerySelected;

  const SafetyImageSourceDialog({
    super.key,
    required this.onCameraSelected,
    required this.onGallerySelected,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Wrap(
        children: [
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: const Text('Take a photo'),
            onTap: onCameraSelected,
          ),
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text('Choose from gallery'),
            onTap: onGallerySelected,
          ),
        ],
      ),
    );
  }
}
