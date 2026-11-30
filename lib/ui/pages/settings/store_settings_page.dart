import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../entities/store_settings.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../database/image_picker_datasource.dart';
import 'provider/store_settings_provider.dart';

/// Store configuration screen for editing business profile, address,
/// coordinates, and logo with CNPJ, CEP, and geocoding lookups.
class StoreSettingsPage extends StatefulWidget {
  /// Creates a [StoreSettingsPage].
  const StoreSettingsPage({super.key});

  @override
  State<StoreSettingsPage> createState() => _StoreSettingsPageState();
}

class _StoreSettingsPageState extends State<StoreSettingsPage> {
  static const double _logoAvatarRadius = 50;
  static const double _logoBadgeRadius = 18;

  final _formKey = GlobalKey<FormState>();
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

  late final ImageFileRepository _imageRepository;
  late final List<TextEditingController> _addressControllers;

  bool _isEditing = false;
  String _logoPath = '';

  @override
  void initState() {
    super.initState();
    _imageRepository = ImageFileRepository();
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
      if (!mounted) return;
      final provider = context.read<StoreSettingsProvider>();
      await provider.loadStoreSettings();
      if (!mounted) return;
      _populateFields(provider.settings);
    });
  }

  void _onAddressChanged() {
    if (!_isEditing) return;
    if (_latController.text.isNotEmpty || _lngController.text.isNotEmpty) {
      _latController.text = '0.0';
      _lngController.text = '0.0';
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
    if (settings == null) return;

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

  @override
  void dispose() {
    for (final controller in _addressControllers) {
      controller.removeListener(_onAddressChanged);
    }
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

  void _showSnackBar(ScaffoldMessengerState messenger, String message) {
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  double _parseCoordinate(String rawText) {
    final normalized = rawText.trim().replaceAll(',', '.');
    return double.tryParse(normalized) ?? 0.0;
  }

  Future<void> _fetchCnpjData() async {
    final loc = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final cnpj = _cnpjController.text.trim();

    if (cnpj.isEmpty) {
      _showSnackBar(messenger, loc.pleaseEnterCnpjFirst);
      return;
    }

    final provider = context.read<StoreSettingsProvider>();
    final data = await provider.fetchCnpj(cnpj);

    if (!mounted) return;

    if (data != null) {
      final fantasyName = (data['nome_fantasia'] as String?)?.trim() ?? '';
      final corporateName = (data['razao_social'] as String?)?.trim() ?? '';

      if (fantasyName.isNotEmpty) {
        _storeNameController.text = fantasyName;
      } else if (corporateName.isNotEmpty) {
        _storeNameController.text = corporateName;
      }
      if (corporateName.isNotEmpty) {
        _corporateNameController.text = corporateName;
      }
      _showSnackBar(messenger, loc.cnpjFetchedSuccess);
    } else if (provider.errorMessage != null) {
      _showSnackBar(messenger, provider.errorMessage!);
    }
  }

  Future<void> _fetchCepData() async {
    final loc = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final cep = _cepController.text.trim();

    if (cep.isEmpty) {
      _showSnackBar(messenger, loc.pleaseEnterCepFirst);
      return;
    }

    final provider = context.read<StoreSettingsProvider>();
    final data = await provider.fetchCep(cep);

    if (!mounted) return;

    if (data != null) {
      _stateController.text = (data['state'] as String?) ?? '';
      _cityController.text = (data['city'] as String?) ?? '';
      _streetController.text = (data['street'] as String?) ?? '';
      _showSnackBar(messenger, loc.addressFetchedSuccess);
    } else if (provider.errorMessage != null) {
      _showSnackBar(messenger, provider.errorMessage!);
    }
  }

  Future<void> _fetchCoordinatesData() async {
    if (!_isAddressComplete) return;

    final loc = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final provider = context.read<StoreSettingsProvider>();
    final coords = await provider.fetchCoordinates(
      street: _streetController.text.trim(),
      number: _numberController.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      cep: _cepController.text.trim(),
    );

    if (!mounted) return;

    if (coords != null) {
      final lat = coords['latitude'] ?? 0.0;
      final lng = coords['longitude'] ?? 0.0;
      _latController.text = lat.toString();
      _lngController.text = lng.toString();
      _showSnackBar(messenger, loc.coordinatesFetchedSuccess);
    } else if (provider.errorMessage != null) {
      _showSnackBar(messenger, provider.errorMessage!);
    }
  }

  Future<void> _handleImageSelection(
      BuildContext sheetContext,
      Future<String?> Function() pickAction,
      ) async {
    Navigator.of(sheetContext).pop();
    final path = await pickAction();
    if (path != null && mounted) {
      setState(() => _logoPath = path);
    }
  }

  Future<void> _pickImage() async {
    final loc = AppLocalizations.of(context)!;

    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafetyImageSourceDialog(
        takePhotoLabel: loc.takePhotoOption,
        chooseFromGalleryLabel: loc.chooseFromGalleryOption,
        onCameraSelected: () => unawaited(
          _handleImageSelection(
            sheetContext,
            _imageRepository.pickImageFromCamera,
          ),
        ),
        onGallerySelected: () => unawaited(
          _handleImageSelection(
            sheetContext,
            _imageRepository.pickImageFromGallery,
          ),
        ),
      ),
    );
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    final loc = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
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
      latitude: _parseCoordinate(_latController.text),
      longitude: _parseCoordinate(_lngController.text),
    );

    final success = await provider.saveStoreSettings(updatedSettings);

    if (!mounted) return;

    if (success) {
      setState(() => _isEditing = false);
      _showSnackBar(messenger, loc.storeSettingsSaved);
    } else if (provider.errorMessage != null) {
      _showSnackBar(messenger, provider.errorMessage!);
    }
  }

  void _toggleEditMode(StoreSettings? settings) {
    setState(() {
      if (_isEditing) {
        _populateFields(settings);
        _isEditing = false;
      } else {
        _isEditing = true;
      }
    });
  }

  Widget _buildLogoAvatar(BuildContext context) {
    final theme = Theme.of(context);
    final hasLogo =
        _logoPath.trim().isNotEmpty && File(_logoPath).existsSync();

    return Center(
      child: Stack(
        children: [
          CircleAvatar(
            radius: _logoAvatarRadius,
            backgroundColor: Colors.grey.shade300,
            backgroundImage: hasLogo ? FileImage(File(_logoPath)) : null,
            child: !hasLogo
                ? const Icon(Icons.store, size: 50, color: Colors.grey)
                : null,
          ),
          if (_isEditing)
            Positioned(
              bottom: 0,
              right: 0,
              child: CircleAvatar(
                backgroundColor: theme.primaryColor,
                radius: _logoBadgeRadius,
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

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Consumer<StoreSettingsProvider>(
      builder: (context, provider, _) {
        final settings = provider.settings;

        return Scaffold(
          appBar: AppBar(
            title: Text(loc.storeSettingsTitle),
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
                  _buildLogoAvatar(context),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: _buildFormField(
                          controller: _cnpjController,
                          label: loc.cnpjLabel,
                          icon: Icons.badge,
                          keyboardType: TextInputType.number,
                          validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? loc.cnpjRequired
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
                          tooltip: loc.fetchCnpjTooltip,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildFormField(
                    controller: _storeNameController,
                    label: loc.storeNameLabel,
                    icon: Icons.storefront,
                    validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? loc.storeNameRequired
                        : null,
                  ),
                  const SizedBox(height: 12),
                  _buildFormField(
                    controller: _corporateNameController,
                    label: loc.corporateNameLabel,
                    icon: Icons.business,
                    validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? loc.corporateNameRequired
                        : null,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    loc.storeAddressSection,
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
                          keyboardType: TextInputType.number,
                          validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? loc.cepRequired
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
                          tooltip: loc.fetchCepTooltip,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildFormField(
                    controller: _streetController,
                    label: loc.streetLabel,
                    icon: Icons.streetview,
                    validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? loc.streetRequired
                        : null,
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
                          validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? loc.numberRequired
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 3,
                        child: _buildFormField(
                          controller: _cityController,
                          label: loc.cityLabel,
                          icon: Icons.location_city,
                          validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? loc.cityRequired
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildFormField(
                    controller: _stateController,
                    label: loc.stateLabel,
                    icon: Icons.map,
                    validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? loc.stateRequired
                        : null,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    loc.storeCoordinatesSection,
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
                          keyboardType:
                          const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                          validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? loc.latitudeRequired
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildFormField(
                          controller: _lngController,
                          label: loc.longitudeLabel,
                          icon: Icons.explore,
                          keyboardType:
                          const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                          validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? loc.longitudeRequired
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
                      label: Text(loc.fetchCoordinatesButton),
                    ),
                ],
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _toggleEditMode(settings),
            child: Icon(_isEditing ? Icons.close : Icons.edit),
          ),
        );
      },
    );
  }
}

/// Modal bottom sheet prompting the user to pick a logo image from camera or
/// gallery.
class SafetyImageSourceDialog extends StatelessWidget {
  /// Label for the camera option.
  final String takePhotoLabel;

  /// Label for the gallery option.
  final String chooseFromGalleryLabel;

  /// Callback triggered when camera capture is selected.
  final VoidCallback onCameraSelected;

  /// Callback triggered when gallery selection is chosen.
  final VoidCallback onGallerySelected;

  /// Creates a [SafetyImageSourceDialog].
  const SafetyImageSourceDialog({
    super.key,
    required this.takePhotoLabel,
    required this.chooseFromGalleryLabel,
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
            title: Text(takePhotoLabel),
            onTap: onCameraSelected,
          ),
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: Text(chooseFromGalleryLabel),
            onTap: onGallerySelected,
          ),
        ],
      ),
    );
  }
}