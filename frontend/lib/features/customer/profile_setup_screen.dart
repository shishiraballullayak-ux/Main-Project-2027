import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/api_error_message.dart';
import '../../core/l10n/app_language.dart';
import '../../core/models/customer_account.dart';
import '../../core/models/profile_image.dart';
import '../../core/services/customer_api_client.dart';
import '../../core/services/indian_location_directory.dart';
import '../authentication/customer_auth_service.dart';
import 'profile_avatar.dart';

const _forestGreen = Color(0xFF245C35);
const _secondaryText = Color(0xFF788579);
const _pageBackground = Color(0xFFF7F9F4);

/// First-time profile setup, and the "My profile" editor when [isEditing].
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({
    required this.user,
    required this.account,
    required this.authService,
    required this.onProfileSaved,
    this.isEditing = false,
    this.locationDirectory,
    this.imagePicker,
    super.key,
  });

  final User user;
  final CustomerAccount account;
  final CustomerAuthService authService;
  final ValueChanged<CustomerSession> onProfileSaved;
  final bool isEditing;
  final IndianLocationDirectory? locationDirectory;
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
  late final IndianLocationDirectory _locationDirectory;
  late final ImagePicker _imagePicker;

  List<IndianLocationOption> _states = const [];
  List<IndianLocationOption> _districts = const [];
  List<IndianLocationOption> _localityOptions = const [];
  IndianLocationOption? _selectedState;
  IndianLocationOption? _selectedDistrict;
  late String _savedImage;
  String? _selectedImage;
  bool _removeSavedImage = false;
  bool _isLoadingStates = false;
  bool _isLoadingDistricts = false;
  bool _isLoadingLocalities = false;
  bool _isSaving = false;
  int _districtRequestId = 0;
  int _localityRequestId = 0;
  bool _stateLoadFailed = false;
  bool _districtLoadFailed = false;
  bool _localityLoadFailed = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _locationDirectory = widget.locationDirectory ?? IndianLocationDirectory();
    _imagePicker = widget.imagePicker ?? ImagePicker();
    _savedImage = widget.account.profileImage;
    _nameController.text = widget.account.name;
    _emailController.text = widget.account.email;
    _addressController.text = widget.account.address;
    _locationController.text = widget.account.location;
    _pinCodeController.text = widget.account.pinCode;
    unawaited(_loadStates());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _locationController.dispose();
    _pinCodeController.dispose();
    super.dispose();
  }

  Future<void> _loadStates() async {
    setState(() {
      _isLoadingStates = true;
      _stateLoadFailed = false;
    });
    try {
      final enabled = await widget.authService.fetchEnabledStates();
      final states = [
        for (final state in await _locationDirectory.fetchStates())
          if (enabled.contains(state.name)) state,
      ];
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
    } on IndianLocationException {
      _showStateLoadFailure();
    } on CustomerApiException {
      _showStateLoadFailure();
    } on FormatException {
      _showStateLoadFailure();
    }
  }

  void _showStateLoadFailure() {
    if (!mounted) return;
    setState(() {
      _stateLoadFailed = true;
      _isLoadingStates = false;
    });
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
      _districtLoadFailed = false;
      _localityLoadFailed = false;
      _isLoadingDistricts = true;
      _isLoadingLocalities = false;
      if (!restoreSavedDistrict) _locationController.clear();
    });
    try {
      final districts = await _locationDirectory.fetchDistricts(state.code);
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
    } on IndianLocationException {
      if (!mounted || requestId != _districtRequestId) return;
      setState(() {
        _districtLoadFailed = true;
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
      _localityLoadFailed = false;
      _isLoadingLocalities = true;
      if (!restoreSavedLocation) _locationController.clear();
    });
    try {
      final localities = await _locationDirectory.fetchLocalities(
        stateCode: _selectedState!.code,
        districtCode: district.code,
      );
      if (!mounted || requestId != _localityRequestId) return;
      setState(() {
        _localityOptions = localities;
        _isLoadingLocalities = false;
      });
    } on IndianLocationException {
      if (!mounted || requestId != _localityRequestId) return;
      setState(() {
        _localityLoadFailed = true;
        _isLoadingLocalities = false;
      });
    }
  }

  String _stateLabel(IndianLocationOption state) {
    final translated = context.l10n.stateName('s${state.code}');
    return translated.isEmpty ? state.name : translated;
  }

  Future<void> _pickState() async {
    final selected = await _showLocationPicker(
      title: context.l10n.selectState,
      options: _states,
      labelOf: _stateLabel,
    );
    if (selected != null && mounted) await _selectState(selected);
  }

  Future<void> _pickDistrict() async {
    final selected = await _showLocationPicker(
      title: context.l10n.selectDistrict,
      options: _districts,
    );
    if (selected != null && mounted) await _selectDistrict(selected);
  }

  Future<void> _pickLocality() async {
    final selected = await _showLocationPicker(
      title: context.l10n.selectLocality,
      options: _localityOptions,
      allowCustom: true,
    );
    if (selected != null && mounted) {
      setState(() => _locationController.text = selected.name);
    }
  }

  Future<IndianLocationOption?> _showLocationPicker({
    required String title,
    required List<IndianLocationOption> options,
    String Function(IndianLocationOption)? labelOf,
    bool allowCustom = false,
  }) {
    return showModalBottomSheet<IndianLocationOption>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (context) => SearchableLocationPicker(
        title: title,
        options: options,
        labelOf: labelOf ?? (option) => option.name,
        allowCustom: allowCustom,
      ),
    );
  }

  Future<void> _pickProfilePhoto() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 75,
        maxWidth: 512,
        maxHeight: 512,
      );
      if (!mounted || image == null) return;
      final imageBytes = await image.readAsBytes();
      if (!mounted) return;
      final dataUrl = profileImageDataUrl(imageBytes);
      if (dataUrl == null || imageBytes.lengthInBytes > maxProfileImageBytes) {
        setState(() {
          _errorMessage = dataUrl == null
              ? context.l10n.photoTypeError
              : context.l10n.photoTooLarge;
        });
        return;
      }
      setState(() {
        _selectedImage = dataUrl;
        _removeSavedImage = false;
        _errorMessage = null;
      });
    } on PlatformException {
      if (!mounted) return;
      setState(() {
        _errorMessage = context.l10n.photoAccessUnavailable;
      });
    }
  }

  String get _displayedImage =>
      _selectedImage ?? (_removeSavedImage ? '' : _savedImage);

  void _removePhoto() {
    setState(() {
      _selectedImage = null;
      _removeSavedImage = _savedImage.isNotEmpty;
      _errorMessage = null;
    });
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final session = await widget.authService.saveCustomerProfile(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        address: _addressController.text.trim(),
        state: _selectedState!.name,
        district: _selectedDistrict!.name,
        location: _locationController.text.trim(),
        pinCode: _pinCodeController.text.trim(),
        profileImage: _selectedImage ?? (_removeSavedImage ? '' : null),
      );
      if (!mounted) return;
      if (session.needsProfileSetup) {
        setState(() {
          _errorMessage = context.l10n.completeRequired;
          _isSaving = false;
        });
        return;
      }
      widget.onProfileSaved(session);
      if (!widget.isEditing) return;
      setState(() {
        _isSaving = false;
        _savedImage = session.customer.profileImage;
        _selectedImage = null;
        _removeSavedImage = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.profileSaved)));
    } on CustomerApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = apiErrorMessage(context.l10n, error);
        _isSaving = false;
      });
    } on FirebaseException {
      if (!mounted) return;
      setState(() {
        _errorMessage = context.l10n.signInRefreshFailed;
        _isSaving = false;
      });
    } on FormatException {
      if (!mounted) return;
      setState(() {
        _errorMessage = context.l10n.errorInvalidResponse;
        _isSaving = false;
      });
    }
  }

  String? _requiredField(String? value, String label, int maxLength) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return context.l10n.requiredField(label);
    if (trimmed.length > maxLength) {
      return context.l10n.maxLengthField(label, maxLength);
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return null;
    if (email.length > 254 ||
        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return context.l10n.invalidEmail;
    }
    return null;
  }

  String? _validatePinCode(String? value) {
    if (value == null || !RegExp(r'^\d{6}$').hasMatch(value)) {
      return context.l10n.invalidPin;
    }
    return null;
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
    String? text,
  }) {
    return TextFormField(
      key: ValueKey('$keyPrefix-${value?.code ?? 'empty'}'),
      initialValue: text ?? value?.name ?? '',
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
    final l10n = context.l10n;
    final verifiedPhone = widget.user.phoneNumber ?? widget.account.phoneNumber;
    final location = _locationController.text;
    final selectedState = _selectedState;

    return Scaffold(
      backgroundColor: _pageBackground,
      appBar: AppBar(
        backgroundColor: _pageBackground,
        title: Text(
          widget.isEditing ? l10n.myProfileTitle : l10n.personalDetails,
        ),
        automaticallyImplyLeading: widget.isEditing,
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
                    _AccountNumberHeader(
                      accountNumber: widget.account.accountNumber,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      widget.isEditing ? l10n.editHint : l10n.setupHint,
                      style: const TextStyle(
                        color: _secondaryText,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Center(
                      child: Stack(
                        children: [
                          ProfileAvatar(image: _displayedImage, size: 104),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: IconButton.filled(
                              onPressed: _isSaving ? null : _pickProfilePhoto,
                              tooltip: l10n.choosePhoto,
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
                    Text(
                      l10n.photoOptional,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: _secondaryText,
                        fontSize: 12,
                      ),
                    ),
                    if (_displayedImage.isNotEmpty)
                      Center(
                        child: TextButton.icon(
                          onPressed: _isSaving ? null : _removePhoto,
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: Text(l10n.removePhoto),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFFB3261E),
                          ),
                        ),
                      )
                    else if (_removeSavedImage)
                      Text(
                        l10n.photoWillBeDeleted,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: _secondaryText,
                          fontSize: 12,
                        ),
                      ),
                    const SizedBox(height: 20),
                    _ProfileField(
                      key: const ValueKey('name-field'),
                      controller: _nameController,
                      label: l10n.fullName,
                      icon: Icons.person_outline_rounded,
                      validator: (value) =>
                          _requiredField(value, l10n.nameField, 100),
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 13),
                    _ProfileField(
                      controller: _emailController,
                      label: l10n.emailOptional,
                      icon: Icons.email_outlined,
                      validator: _validateEmail,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 13),
                    InputDecorator(
                      decoration: InputDecoration(
                        labelText: l10n.verifiedMobile,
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
                            ? l10n.verifiedUnavailable
                            : verifiedPhone,
                        textDirection: verifiedPhone.isEmpty
                            ? null
                            : TextDirection.ltr,
                        style: const TextStyle(
                          color: Color(0xFF18251B),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 13),
                    _buildLocationSelector(
                      label: l10n.stateLabel,
                      keyPrefix: 'state',
                      value: selectedState,
                      text: selectedState == null
                          ? null
                          : _stateLabel(selectedState),
                      enabled: !_isLoadingStates && _states.isNotEmpty,
                      isLoading: _isLoadingStates,
                      validator: (_) => _selectedState == null
                          ? l10n.requiredField(l10n.stateField)
                          : null,
                      onTap: _pickState,
                    ),
                    if (_stateLoadFailed) ...[
                      const SizedBox(height: 6),
                      _LocationDataError(
                        message: l10n.locationLoadError,
                        onRetry: _loadStates,
                      ),
                    ],
                    const SizedBox(height: 13),
                    _buildLocationSelector(
                      label: l10n.districtLabel,
                      keyPrefix: 'district',
                      value: _selectedDistrict,
                      enabled:
                          _selectedState != null &&
                          !_isLoadingDistricts &&
                          _districts.isNotEmpty,
                      isLoading: _isLoadingDistricts,
                      icon: Icons.location_city_outlined,
                      validator: (_) => _selectedDistrict == null
                          ? l10n.requiredField(l10n.districtLabel)
                          : null,
                      onTap: _pickDistrict,
                    ),
                    if (_districtLoadFailed) ...[
                      const SizedBox(height: 6),
                      _LocationDataError(
                        message: l10n.locationLoadError,
                        onRetry: _selectedState == null
                            ? null
                            : () => _selectState(_selectedState!),
                      ),
                    ],
                    const SizedBox(height: 13),
                    _buildLocationSelector(
                      label: l10n.localityLabel,
                      keyPrefix: 'locality',
                      value: location.isEmpty
                          ? null
                          : IndianLocationOption(
                              code: location,
                              name: location,
                            ),
                      enabled:
                          _selectedDistrict != null && !_isLoadingLocalities,
                      isLoading: _isLoadingLocalities,
                      icon: Icons.place_outlined,
                      validator: (_) => _requiredField(
                        _locationController.text,
                        l10n.localityLabel,
                        150,
                      ),
                      onTap: _pickLocality,
                    ),
                    if (_localityLoadFailed) ...[
                      const SizedBox(height: 6),
                      _LocationDataError(
                        message: l10n.locationLoadError,
                        onRetry: _selectedDistrict == null
                            ? null
                            : () => _selectDistrict(
                                _selectedDistrict!,
                                restoreSavedLocation: true,
                              ),
                      ),
                    ],
                    const SizedBox(height: 5),
                    Text(
                      l10n.locationSource,
                      style: const TextStyle(
                        color: _secondaryText,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 13),
                    _ProfileField(
                      key: const ValueKey('address-line-field'),
                      controller: _addressController,
                      label: l10n.addressLabel,
                      icon: Icons.home_outlined,
                      validator: (value) =>
                          _requiredField(value, l10n.addressField, 300),
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    const SizedBox(height: 13),
                    _ProfileField(
                      key: const ValueKey('pin-code-field'),
                      controller: _pinCodeController,
                      label: l10n.pinCode,
                      icon: Icons.markunread_mailbox_outlined,
                      validator: _validatePinCode,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 14),
                      _InlineError(message: _errorMessage!),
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
                            : Text(
                                widget.isEditing
                                    ? l10n.save
                                    : l10n.saveAndContinue,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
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

class SearchableLocationPicker extends StatefulWidget {
  const SearchableLocationPicker({
    required this.title,
    required this.options,
    required this.labelOf,
    required this.allowCustom,
    super.key,
  });

  final String title;
  final List<IndianLocationOption> options;
  final String Function(IndianLocationOption) labelOf;
  final bool allowCustom;

  @override
  State<SearchableLocationPicker> createState() =>
      _SearchableLocationPickerState();
}

class _SearchableLocationPickerState extends State<SearchableLocationPicker> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final typed = _searchController.text.trim();
    final query = typed.toLowerCase();
    // Search matches both the translated label and the English name.
    final filtered = widget.options
        .where(
          (option) =>
              option.name.toLowerCase().contains(query) ||
              widget.labelOf(option).toLowerCase().contains(query),
        )
        .toList();
    final offerTyped =
        widget.allowCustom &&
        typed.isNotEmpty &&
        !filtered.any((option) => option.name.toLowerCase() == query);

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
                  hintText: l10n.search,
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
              if (offerTyped)
                ListTile(
                  leading: const Icon(Icons.edit_location_alt_outlined),
                  title: Text(l10n.useTyped(typed)),
                  subtitle: Text(l10n.notInList),
                  onTap: () =>
                      Navigator.of(context)
                          .pop(IndianLocationOption(code: typed, name: typed)),
                ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(child: Text(l10n.noMatches))
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final option = filtered[index];
                          final type = switch (option.type) {
                            LocalityType.city => l10n.cityTown,
                            LocalityType.village => l10n.villagePanchayat,
                            LocalityType.hamlet => l10n.hamletLocality,
                            null => null,
                          };
                          return ListTile(
                            title: Text(widget.labelOf(option)),
                            subtitle: type == null ? null : Text(type),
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
          TextButton(onPressed: onRetry, child: Text(context.l10n.retry)),
      ],
    );
  }
}

class _AccountNumberHeader extends StatelessWidget {
  const _AccountNumberHeader({required this.accountNumber});

  final String accountNumber;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: _forestGreen,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(
            context.l10n.accountNumberLabel,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          SelectableText(
            accountNumber,
            textDirection: TextDirection.ltr,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.65,
            ),
          ),
        ],
      ),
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
