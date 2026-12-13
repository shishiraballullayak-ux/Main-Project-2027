import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/customer_account.dart';
import '../../core/services/customer_api_client.dart';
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
    super.key,
  });

  final User user;
  final CustomerAccount account;
  final CustomerAuthService authService;
  final ValueChanged<CustomerSession> onProfileSaved;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _stateController = TextEditingController();
  final _districtController = TextEditingController();
  final _locationController = TextEditingController();
  final _imagePicker = ImagePicker();
  XFile? _selectedImage;
  Uint8List? _selectedImageBytes;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.account.name;
    _addressController.text = widget.account.address;
    _stateController.text = widget.account.state;
    _districtController.text = widget.account.district;
    _locationController.text = widget.account.location;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _stateController.dispose();
    _districtController.dispose();
    _locationController.dispose();
    super.dispose();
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
        address: _addressController.text.trim(),
        state: _stateController.text.trim(),
        district: _districtController.text.trim(),
        location: _locationController.text.trim(),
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

  String? _requiredField(String? value, String label, int maxLength) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return '$label is required.';
    if (trimmed.length > maxLength) {
      return '$label must be $maxLength characters or fewer.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBackground,
      appBar: AppBar(
        backgroundColor: _pageBackground,
        title: const Text('Complete your profile'),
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
                      'A few details help us connect you with the right local workers.',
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
                      controller: _nameController,
                      label: 'Full name',
                      icon: Icons.person_outline_rounded,
                      validator: (value) => _requiredField(value, 'Name', 100),
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 13),
                    _ProfileField(
                      controller: _addressController,
                      label: 'Address',
                      icon: Icons.home_outlined,
                      validator: (value) =>
                          _requiredField(value, 'Address', 300),
                      maxLines: 2,
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    const SizedBox(height: 13),
                    _ProfileField(
                      controller: _stateController,
                      label: 'State',
                      icon: Icons.map_outlined,
                      validator: (value) => _requiredField(value, 'State', 100),
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 13),
                    _ProfileField(
                      controller: _districtController,
                      label: 'District',
                      icon: Icons.location_city_outlined,
                      validator: (value) =>
                          _requiredField(value, 'District', 100),
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 13),
                    _ProfileField(
                      controller: _locationController,
                      label: 'Village / locality',
                      icon: Icons.place_outlined,
                      validator: (value) =>
                          _requiredField(value, 'Location', 150),
                      textCapitalization: TextCapitalization.words,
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
    required this.controller,
    required this.label,
    required this.icon,
    required this.validator,
    this.maxLines = 1,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final FormFieldValidator<String> validator;
  final int maxLines;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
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
