import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/customer_account.dart';
import '../../core/services/customer_api_client.dart';
import '../../core/services/indian_location_api_client.dart';
import '../authentication/customer_auth_service.dart';

const _forestGreen = Color(0xFF245C35);
const _secondaryText = Color(0xFF788579);
const _pageBackground = Color(0xFFF7F9F4);

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({
    required this.user,
    required this.account,
    required this.authService,
    required this.onProfileSaved,
    this.locationApiClient,
    this.imagePicker,
    super.key,
  });

  final User user;
  final CustomerAccount account;
  final CustomerAuthService authService;
  final ValueChanged<CustomerSession> onProfileSaved;
  final IndianLocationApiClient? locationApiClient;
  final ImagePicker? imagePicker;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _locationController = TextEditingController();
  final _pinCodeController = TextEditingController();
  final _locationFocusNode = FocusNode();
  late final IndianLocationApiClient _locationApiClient;
  late final ImagePicker _imagePicker;

  List<IndianLocationOption> _states = const [];
  List<IndianLocationOption> _districts = const [];
  List<IndianLocationOption> _localityOptions = const [];
  IndianLocationOption? _selectedState;
  IndianLocationOption? _selectedDistrict;
  XFile? _selectedImage;
  Uint8List? _selectedImageBytes;
  bool _isLoadingStates = false;
  bool _isLoadingDistricts = false;
  bool _isLoadingLocalities = false;
  bool _showLocalitySuggestions = false;
  bool _isSaving = false;
  bool _photoUploadFailed = false;
  int _districtRequestId = 0;
  int _localityRequestId = 0;
  String? _stateError;
  String? _districtError;
  String? _localityError;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _locationApiClient = widget.locationApiClient ?? IndianLocationApiClient();
    _imagePicker = widget.imagePicker ?? ImagePicker();
    _nameController.text = widget.account.name;
    _emailController.text = widget.account.email;
    _addressController.text = widget.account.address;
    _locationController.text = widget.account.location;
    _pinCodeController.text = widget.account.pinCode;
    _locationFocusNode.addListener(_handleLocationFocusChange);
    unawaited(_loadStates());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _locationController.dispose();
    _pinCodeController.dispose();
    _locationFocusNode
      ..removeListener(_handleLocationFocusChange)
      ..dispose();
    super.dispose();
  }

  void _handleLocationFocusChange() {
    if (!_locationFocusNode.hasFocus && _showLocalitySuggestions && mounted) {
      setState(() => _showLocalitySuggestions = false);
    }
  }

  Future<void> _loadStates() async {
    setState(() {
      _isLoadingStates = true;
      _stateError = null;
    });
    try {
      final states = await _locationApiClient.fetchStates();
      if (!mounted) return;
      setState(() {
        _states = states;
        _isLoadingStates = false;
      });
      final savedStateName = widget.account.state.trim().toLowerCase();
      final savedState = states.where(
        (option) => option.name.toLowerCase() == savedStateName,
      );
      if (savedState.isNotEmpty) {
        await _selectState(savedState.first, restoreSavedDistrict: true);
      }
    } on IndianLocationApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _stateError = error.message;
        _isLoadingStates = false;
      });
    }
  }

  Future<void> _selectState(
    IndianLocationOption state, {
    bool restoreSavedDistrict = false,
  }) async {
    final requestId = ++_districtRequestId;
    _localityRequestId++;
    setState(() {
      _selectedState = state;
      _selectedDistrict = null;
      _districts = const [];
      _localityOptions = const [];
      _districtError = null;
      _localityError = null;
      _isLoadingDistricts = true;
      _isLoadingLocalities = false;
      _showLocalitySuggestions = false;
      if (!restoreSavedDistrict) _locationController.clear();
    });
    try {
      final districts = await _locationApiClient.fetchDistricts(state.code);
      if (!mounted || requestId != _districtRequestId) return;
      setState(() {
        _districts = districts;
        _isLoadingDistricts = false;
      });
      if (restoreSavedDistrict) {
        final savedDistrictName = widget.account.district.trim().toLowerCase();
        final savedDistrict = districts.where(
          (option) => option.name.toLowerCase() == savedDistrictName,
        );
        if (savedDistrict.isNotEmpty) {
          await _selectDistrict(
            savedDistrict.first,
            restoreSavedLocation: true,
          );
        }
      }
    } on IndianLocationApiException catch (error) {
      if (!mounted || requestId != _districtRequestId) return;
      setState(() {
        _districtError = error.message;
        _isLoadingDistricts = false;
      });
    }
  }

  Future<void> _selectDistrict(
    IndianLocationOption district, {
    bool restoreSavedLocation = false,
  }) async {
    final requestId = ++_localityRequestId;
    setState(() {
      _selectedDistrict = district;
      _localityOptions = const [];
      _localityError = null;
      _isLoadingLocalities = true;
      _showLocalitySuggestions = false;
      if (!restoreSavedLocation) _locationController.clear();
    });
    try {
      final localities = await _locationApiClient.fetchLocalities(
        district.code,
      );
      if (!mounted || requestId != _localityRequestId) return;
      setState(() {
        _localityOptions = localities;
        _isLoadingLocalities = false;
      });
    } on IndianLocationApiException catch (error) {
      if (!mounted || requestId != _localityRequestId) return;
      setState(() {
        _localityError = error.message;
        _isLoadingLocalities = false;
      });
    }
  }

  Future<void> _pickState() async {
    final selected = await _showLocationPicker(
      title: 'Select state or union territory',
      options: _states,
    );
    if (selected != null && mounted) await _selectState(selected);
  }

  Future<void> _pickDistrict() async {
    final selected = await _showLocationPicker(
      title: 'Select district',
      options: _districts,
    );
    if (selected != null && mounted) await _selectDistrict(selected);
  }

  Future<IndianLocationOption?> _showLocationPicker({
    required String title,
    required List<IndianLocationOption> options,
  }) {
    return showModalBottomSheet<IndianLocationOption>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (context) =>
          _SearchableLocationPicker(title: title, options: options),
    );
  }

  Future<void> _pickProfilePhoto() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
      );
      if (!mounted || image == null) return;
      final imageBytes = await image.readAsBytes();
      if (imageBytes.lengthInBytes > 5 * 1024 * 1024) {
        setState(() {
          _selectedImage = null;
          _selectedImageBytes = null;
          _errorMessage = 'Choose a profile photo smaller than 5 MB.';
        });
        return;
      }
      setState(() {
        _selectedImage = image;
        _selectedImageBytes = imageBytes;
        _photoUploadFailed = false;
        _errorMessage = null;
      });
    } on PlatformException {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Photo access is unavailable. You can continue without a photo.';
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _photoUploadFailed = false;
      _errorMessage = null;
    });

    try {
      String? profileImage;
      if (_selectedImage != null) {
        profileImage = await widget.authService.uploadProfileImage(
          _selectedImage!,
        );
      }
      final session = await widget.authService.saveCustomerProfile(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        address: _addressController.text.trim(),
        state: _selectedState!.name,
        district: _selectedDistrict!.name,
        location: _locationController.text.trim(),
        pinCode: _pinCodeController.text.trim(),
        profileImage: profileImage,
      );
      if (!mounted) return;
      if (session.needsProfileSetup) {
        setState(() {
          _errorMessage =
              'Please complete each required field before continuing.';
          _isSaving = false;
        });
        return;
      }
      widget.onProfileSaved(session);
    } on CustomerApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.message;
        _isSaving = false;
      });
    } on FirebaseException {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Your photo could not be uploaded. Retry or continue without it.';
        _photoUploadFailed = true;
        _isSaving = false;
      });
    } on FormatException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.message;
        _isSaving = false;
      });
    }
  }

  Future<void> _continueWithoutPhoto() async {
    setState(() {
      _selectedImage = null;
      _selectedImageBytes = null;
      _photoUploadFailed = false;
      _errorMessage = null;
    });
    await _saveProfile();
  }

  String? _requiredField(String? value, String label, int maxLength) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return '$label is required.';
    if (trimmed.length > maxLength) {
      return '$label must be $maxLength characters or fewer.';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return null;
    if (email.length > 254 ||
        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  String? _validatePinCode(String? value) {
    if (value == null || !RegExp(r'^\d{6}$').hasMatch(value)) {
      return 'PIN code must contain exactly 6 digits.';
    }
    return null;
  }

  List<IndianLocationOption> get _matchingLocalities {
    final query = _locationController.text.trim().toLowerCase();
    return _localityOptions
        .where(
          (option) =>
              query.isEmpty || option.name.toLowerCase().contains(query),
        )
        .take(8)
        .toList();
  }

  Widget _buildLocationSelector({
    required String label,
    required String keyPrefix,
    required IndianLocationOption? value,
    required bool enabled,
    required bool isLoading,
    required FormFieldValidator<String> validator,
    required VoidCallback onTap,
    IconData icon = Icons.map_outlined,
  }) {
    return TextFormField(
      key: ValueKey('$keyPrefix-${value?.code ?? 'empty'}'),
      initialValue: value?.name ?? '',
      readOnly: true,
      enabled: enabled,
      validator: validator,
      onTap: onTap,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: _forestGreen),
        suffixIcon: isLoading
            ? const Padding(
                padding: EdgeInsets.all(14),
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            : const Icon(Icons.search_rounded),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final verifiedPhone = widget.user.phoneNumber ?? widget.account.phoneNumber;
    final localitySuggestions = _showLocalitySuggestions
        ? _matchingLocalities
        : const <IndianLocationOption>[];

    return Scaffold(
      backgroundColor: _pageBackground,
      appBar: AppBar(
        backgroundColor: _pageBackground,
        title: const Text('Personal details'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 30),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Add your contact and address details to finish setting '
                      'up your customer account.',
                      style: TextStyle(
                        color: _secondaryText,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Center(
                      child: Stack(
                        children: [
                          _ProfilePhoto(
                            selectedImageBytes: _selectedImageBytes,
                            imageUrl: widget.account.profileImage,
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: IconButton.filled(
                              onPressed: _isSaving ? null : _pickProfilePhoto,
                              tooltip: 'Choose profile photo',
                              style: IconButton.styleFrom(
                                backgroundColor: _forestGreen,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(38, 38),
                              ),
                              icon: const Icon(
                                Icons.camera_alt_rounded,
                                size: 19,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Profile photo (optional)',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _secondaryText, fontSize: 12),
                    ),
                    const SizedBox(height: 20),
                    _ProfileField(
                      key: const ValueKey('name-field'),
                      controller: _nameController,
                      label: 'Full name',
                      icon: Icons.person_outline_rounded,
                      validator: (value) => _requiredField(value, 'Name', 100),
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 13),
                    _ProfileField(
                      controller: _emailController,
                      label: 'Email address (optional)',
                      icon: Icons.email_outlined,
                      validator: _validateEmail,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 13),
                    InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Verified mobile number',
                        prefixIcon: const Icon(
                          Icons.verified_user_outlined,
                          color: _forestGreen,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFEAF1DF),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      child: Text(
                        verifiedPhone.isEmpty
                            ? 'Verified number unavailable'
                            : verifiedPhone,
                        style: const TextStyle(
                          color: Color(0xFF18251B),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 13),
                    _buildLocationSelector(
                      label: 'State / Union Territory',
                      keyPrefix: 'state',
                      value: _selectedState,
                      enabled: !_isLoadingStates && _states.isNotEmpty,
                      isLoading: _isLoadingStates,
                      validator: (_) =>
                          _selectedState == null ? 'State is required.' : null,
                      onTap: _pickState,
                    ),
                    if (_stateError != null) ...[
                      const SizedBox(height: 6),
                      _LocationDataError(
                        message: _stateError!,
                        onRetry: _loadStates,
                      ),
                    ],
                    const SizedBox(height: 13),
                    _buildLocationSelector(
                      label: 'District',
                      keyPrefix: 'district',
                      value: _selectedDistrict,
                      enabled:
                          _selectedState != null &&
                          !_isLoadingDistricts &&
                          _districts.isNotEmpty,
                      isLoading: _isLoadingDistricts,
                      icon: Icons.location_city_outlined,
                      validator: (_) => _selectedDistrict == null
                          ? 'District is required.'
                          : null,
                      onTap: _pickDistrict,
                    ),
                    if (_districtError != null) ...[
                      const SizedBox(height: 6),
                      _LocationDataError(
                        message: _districtError!,
                        onRetry: _selectedState == null
                            ? null
                            : () => _selectState(_selectedState!),
                      ),
                    ],
                    const SizedBox(height: 13),
                    TextFormField(
                      key: const ValueKey('locality-field'),
                      controller: _locationController,
                      focusNode: _locationFocusNode,
                      enabled: _selectedDistrict != null,
                      validator: (value) =>
                          _requiredField(value, 'City / Town / Panchayat', 150),
                      onTap: () =>
                          setState(() => _showLocalitySuggestions = true),
                      onChanged: (_) =>
                          setState(() => _showLocalitySuggestions = true),
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: 'City / Town / Panchayat',
                        helperText: _selectedDistrict == null
                            ? 'Select a district first.'
                            : 'Choose a suggestion or enter your locality.',
                        prefixIcon: const Icon(
                          Icons.place_outlined,
                          color: _forestGreen,
                        ),
                        suffixIcon: _isLoadingLocalities
                            ? const Padding(
                                padding: EdgeInsets.all(14),
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                    if (localitySuggestions.isNotEmpty)
                      _LocalitySuggestions(
                        options: localitySuggestions,
                        onSelected: (option) {
                          _locationController.text = option.name;
                          setState(() => _showLocalitySuggestions = false);
                          _locationFocusNode.unfocus();
                        },
                      ),
                    if (_localityError != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Locality suggestions are unavailable. You can still '
                        'enter your city, town, or panchayat manually.',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: _secondaryText),
                      ),
                    ],
                    const SizedBox(height: 5),
                    const Text(
                      'Suggestions: Government of India Local Government '
                      'Directory (LGD); locality entry can be edited.',
                      style: TextStyle(
                        color: _secondaryText,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 13),
                    _ProfileField(
                      key: const ValueKey('pin-code-field'),
                      controller: _pinCodeController,
                      label: 'PIN code',
                      icon: Icons.markunread_mailbox_outlined,
                      validator: _validatePinCode,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                    ),
                    const SizedBox(height: 13),
                    _ProfileField(
                      key: const ValueKey('address-line-field'),
                      controller: _addressController,
                      label: 'Address line',
                      icon: Icons.home_outlined,
                      validator: (value) =>
                          _requiredField(value, 'Address line', 300),
                      maxLines: 2,
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 14),
                      _InlineError(message: _errorMessage!),
                      if (_photoUploadFailed)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _isSaving ? null : _continueWithoutPhoto,
                            child: const Text('Continue without photo'),
                          ),
                        ),
                    ],
                    const SizedBox(height: 22),
                    SizedBox(
                      height: 54,
                      child: FilledButton(
                        onPressed: _isSaving ? null : _saveProfile,
                        style: FilledButton.styleFrom(
                          backgroundColor: _forestGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                width: 21,
                                height: 21,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Save and continue',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Account ${widget.account.accountNumber}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: _secondaryText,
                        fontSize: 12,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchableLocationPicker extends StatefulWidget {
  const _SearchableLocationPicker({required this.title, required this.options});

  final String title;
  final List<IndianLocationOption> options;

  @override
  State<_SearchableLocationPicker> createState() =>
      _SearchableLocationPickerState();
}

class _SearchableLocationPickerState extends State<_SearchableLocationPicker> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = widget.options
        .where((option) => option.name.toLowerCase().contains(query))
        .toList();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          18,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 16,
        ),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.65,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF18251B),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: const Color(0xFFF7F9F4),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: filtered.isEmpty
                    ? const Center(child: Text('No matches found.'))
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final option = filtered[index];
                          return ListTile(
                            title: Text(option.name),
                            onTap: () => Navigator.of(context).pop(option),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocalitySuggestions extends StatelessWidget {
  const _LocalitySuggestions({required this.options, required this.onSelected});

  final List<IndianLocationOption> options;
  final ValueChanged<IndianLocationOption> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFFE4EAE0)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (final option in options)
              ListTile(
                dense: true,
                title: Text(option.name),
                onTap: () => onSelected(option),
              ),
          ],
        ),
      ),
    );
  }
}

class _LocationDataError extends StatelessWidget {
  const _LocationDataError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            message,
            style: const TextStyle(
              color: Color(0xFFB3261E),
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ),
        if (onRetry != null)
          TextButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    );
  }
}

class _ProfilePhoto extends StatelessWidget {
  const _ProfilePhoto({
    required this.selectedImageBytes,
    required this.imageUrl,
  });

  final Uint8List? selectedImageBytes;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    Widget image;
    if (selectedImageBytes != null) {
      image = Image.memory(selectedImageBytes!, fit: BoxFit.cover);
    } else if (imageUrl.isNotEmpty) {
      image = Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            const Icon(Icons.person_rounded, color: _forestGreen, size: 40),
      );
    } else {
      image = const Icon(Icons.person_rounded, color: _forestGreen, size: 40);
    }
    return Container(
      width: 104,
      height: 104,
      decoration: BoxDecoration(
        color: const Color(0xFFEAF1DF),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: [
          BoxShadow(
            color: _forestGreen.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: image,
    );
  }
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    required this.validator,
    this.keyboardType,
    this.inputFormatters,
    this.maxLines = 1,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final FormFieldValidator<String> validator;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: key,
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      textCapitalization: textCapitalization,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: _forestGreen),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE4EAE0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE4EAE0)),
        ),
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: const TextStyle(color: Color(0xFFB3261E), height: 1.4),
    );
  }
}
