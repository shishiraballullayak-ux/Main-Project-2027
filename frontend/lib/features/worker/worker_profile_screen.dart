import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/profile_image.dart';
import '../../core/models/worker_application.dart';
import '../../core/services/customer_api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_ui.dart';
import '../authentication/customer_auth_service.dart';
import '../customer/profile_avatar.dart';
import 'worker_apply_screen.dart';

class WorkerProfileScreen extends StatefulWidget {
  const WorkerProfileScreen({
    required this.worker,
    required this.authService,
    super.key,
  });

  final WorkerApplication worker;
  final CustomerAuthService authService;

  @override
  State<WorkerProfileScreen> createState() => _WorkerProfileScreenState();
}

class _WorkerProfileScreenState extends State<WorkerProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _fields;
  late WorkerApplication _worker;
  String? _image;
  String? _error;
  bool _saving = false;
  Set<String> _states = const {};

  @override
  void initState() {
    super.initState();
    _worker = widget.worker;
    _fields = {
      'name': TextEditingController(text: _worker.name),
      'email': TextEditingController(text: _worker.email),
      'state': TextEditingController(text: _worker.state),
      'district': TextEditingController(text: _worker.district),
      'city': TextEditingController(text: _worker.city),
      'address': TextEditingController(text: _worker.address),
      'pinCode': TextEditingController(text: _worker.pinCode),
    };
    _loadStates();
  }

  Future<void> _loadStates() async {
    try {
      final states = await widget.authService.fetchEnabledStates();
      if (mounted) setState(() => _states = states);
    } on CustomerApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on FormatException {
      if (mounted) {
        setState(() => _error = 'Could not load states. Please retry.');
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _applyForWork() async {
    final result = await Navigator.of(context).push<WorkerApplication>(
      MaterialPageRoute(
        builder: (_) =>
            WorkerApplyScreen(worker: _worker, authService: widget.authService),
      ),
    );
    if (result != null && mounted) setState(() => _worker = result);
  }

  Future<void> _pickImage() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 75,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final image = profileImageDataUrl(bytes);
      if (!mounted) return;
      if (bytes.length > maxProfileImageBytes || image == null) {
        setState(
          () => _error = 'Choose a JPG, PNG, or WebP photo under 700 KB.',
        );
        return;
      }
      setState(() {
        _image = image;
        _error = null;
      });
    } on PlatformException {
      if (mounted) {
        setState(
          () => _error = 'Could not open your photos. Please try again.',
        );
      }
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final result = await widget.authService.updateWorker('profile', {
        for (final entry in _fields.entries) entry.key: entry.value.text.trim(),
        if (_image != null) 'profileImage': _image,
      });
      if (mounted) Navigator.of(context).pop(result);
    } on CustomerApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on FirebaseAuthException {
      if (mounted) {
        setState(
          () => _error = 'Your sign-in could not be refreshed. Please retry.',
        );
      }
    } on FormatException {
      if (mounted) {
        setState(() => _error = 'Invalid server response. Please retry.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _changePhone() async {
    final result = await Navigator.of(context).push<WorkerApplication>(
      MaterialPageRoute(
        builder: (_) => _WorkerPhoneScreen(authService: widget.authService),
      ),
    );
    if (result != null && mounted) setState(() => _worker = result);
  }

  @override
  Widget build(BuildContext context) {
    final locked = _saving || _worker.onHold;
    final request = _worker.workRequest;
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(title: const Text('My profile')),
      body: ResponsivePageBody(
        maxWidth: 620,
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_worker.onHold) ...[
                const AppAlertBanner(
                  message:
                      'Your account is on hold, so changes are not allowed.',
                  tone: AppAlertTone.warning,
                ),
                const SizedBox(height: 16),
              ],
              AppIdCard(
                label: 'WORKER ID',
                idText: _worker.applicationNumber,
                icon: Icons.badge_rounded,
              ),
              const SizedBox(height: 14),
              Text('Worker ID: ${_worker.applicationNumber}'),
              const SizedBox(height: 14),
              AppSectionCard(
                icon: Icons.person_outline_rounded,
                title: 'Personal details',
                children: [
                  Center(
                    child: ProfileAvatar(
                      image: _image ?? _worker.profileImage,
                      size: 88,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: locked ? null : _pickImage,
                        child: const Text('Change photo'),
                      ),
                      if ((_image ?? _worker.profileImage).isNotEmpty)
                        TextButton(
                          onPressed: locked
                              ? null
                              : () => setState(() => _image = ''),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.errorRed,
                          ),
                          child: const Text('Remove photo'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.softGreen,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.verified_user_outlined,
                          color: AppColors.forestGreen,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Mobile number',
                                style: TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 11.5,
                                ),
                              ),
                              Text(
                                _worker.phoneNumber,
                                textDirection: TextDirection.ltr,
                                style: const TextStyle(
                                  color: AppColors.mainText,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: locked ? null : _changePhone,
                          child: const Text('Change'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildField(
                    field: ('name', 'Name', 100),
                    locked: locked,
                  ),
                  _buildField(
                    field: ('email', 'Email (optional)', 254),
                    locked: locked,
                  ),
                ],
              ),
              AppSectionCard(
                icon: Icons.location_on_outlined,
                title: 'Location details',
                children: [
                  _buildField(
                    field: ('state', 'State', 100),
                    locked: locked,
                  ),
                  _buildField(
                    field: ('district', 'District', 100),
                    locked: locked,
                  ),
                  _buildField(
                    field: ('city', 'City', 150),
                    locked: locked,
                  ),
                  _buildField(
                    field: ('address', 'Address', 300),
                    locked: locked,
                  ),
                  _buildField(
                    field: ('pinCode', 'PIN code', 6),
                    locked: locked,
                  ),
                ],
              ),
              AppSectionCard(
                icon: Icons.verified_outlined,
                title: 'Verified work',
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final work in _worker.workTypes)
                        Chip(
                          backgroundColor: AppColors.tintGreen,
                          side: const BorderSide(color: AppColors.border),
                          avatar: const Icon(
                            Icons.verified_rounded,
                            color: AppColors.forestGreen,
                            size: 18,
                          ),
                          label: Text(work),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (request != null) ...[
                    Text(
                      'Waiting for verification: ${request.workTypes.join(', ')}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.mainText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    BookingDetails(request),
                  ] else
                    OutlinedButton(
                      onPressed: locked ? null : _applyForWork,
                      child: const Text('Apply for other works'),
                    ),
                ],
              ),
              if (_error != null) ...[
                AppAlertBanner(message: _error!),
                const SizedBox(height: 14),
              ],
              FilledButton(
                onPressed: locked ? null : _save,
                child: Text(_saving ? 'Saving...' : 'Save profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required (String, String, int) field,
    required bool locked,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: field.$1 == 'state'
          ? DropdownButtonFormField<String>(
              initialValue: _worker.state,
              decoration: const InputDecoration(labelText: 'State'),
              items: [
                for (final state in {_worker.state, ..._states})
                  DropdownMenuItem(value: state, child: Text(state)),
              ],
              onChanged: locked
                  ? null
                  : (state) => _fields['state']!.text = state!,
            )
          : TextFormField(
              controller: _fields[field.$1],
              enabled: !locked,
              maxLength: field.$3,
              keyboardType: field.$1 == 'pinCode'
                  ? TextInputType.number
                  : TextInputType.text,
              decoration: InputDecoration(labelText: field.$2),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (field.$1 == 'email') {
                  return text.isEmpty ||
                          RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text)
                      ? null
                      : 'Enter a valid email address.';
                }
                if (field.$1 == 'pinCode') {
                  return RegExp(r'^\d{6}$').hasMatch(text)
                      ? null
                      : 'Enter a six-digit PIN.';
                }
                return text.isEmpty ? 'This field is required.' : null;
              },
            ),
    );
  }
}

class _WorkerPhoneScreen extends StatefulWidget {
  const _WorkerPhoneScreen({required this.authService});
  final CustomerAuthService authService;

  @override
  State<_WorkerPhoneScreen> createState() => _WorkerPhoneScreenState();
}

class _WorkerPhoneScreenState extends State<_WorkerPhoneScreen> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  String? _verificationId;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _sync() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final worker = await widget.authService.refreshWorkerSession();
      if (mounted) Navigator.of(context).pop(worker);
    } on CustomerApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = '${error.message} Retry syncing your verified number.';
          _busy = false;
        });
      }
    } on FirebaseAuthException {
      if (mounted) {
        setState(() {
          _error = 'Could not refresh sign-in. Retry syncing.';
          _busy = false;
        });
      }
    } on FormatException {
      if (mounted) {
        setState(() {
          _error = 'Invalid server response. Retry syncing.';
          _busy = false;
        });
      }
    }
  }

  bool _verified = false;

  Future<void> _send() async {
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(_phone.text)) {
      setState(() => _error = 'Enter a valid 10-digit Indian mobile number.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    await widget.authService.verifyWorkerPhone(
      phoneNumber: '+91${_phone.text}',
      onCodeSent: (id, _) {
        if (mounted) {
          setState(() {
            _verificationId = id;
            _busy = false;
          });
        }
      },
      onVerificationCompleted: () {
        if (!mounted) return;
        setState(() {
          _verified = true;
          _busy = true;
        });
        _sync();
      },
      onVerificationFailed: (message) {
        if (mounted) {
          setState(() {
            _error = message;
            _busy = false;
          });
        }
      },
    );
  }

  Future<void> _confirm() async {
    if (!RegExp(r'^\d{6}$').hasMatch(_code.text)) {
      setState(() => _error = 'Enter the six-digit verification code.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.authService.updateWorkerPhone(
        PhoneAuthProvider.credential(
          verificationId: _verificationId!,
          smsCode: _code.text,
        ),
      );
      _verified = true;
      await _sync();
    } on CustomerApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _busy = false;
        });
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() {
          _error =
              error.message ?? 'Could not verify the number. Please retry.';
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(title: const Text('Change mobile number')),
      body: ResponsivePageBody(
        maxWidth: 480,
        child: AppSectionCard(
          icon: Icons.phone_android_rounded,
          title: 'Verify new number',
          subtitle: 'Verify your new number. You will use it to sign in.',
          children: [
            TextField(
              controller: _phone,
              enabled: !_busy && !_verified && _verificationId == null,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'New mobile number',
                prefixText: '+91 ',
              ),
            ),
            if (_verificationId != null && !_verified) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _code,
                enabled: !_busy,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Verification code',
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              AppAlertBanner(message: _error!),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy
                  ? null
                  : _verified
                  ? _sync
                  : _verificationId == null
                  ? _send
                  : _confirm,
              child: Text(
                _busy
                    ? 'Please wait...'
                    : _verified
                    ? 'Retry sync'
                    : _verificationId == null
                    ? 'Send OTP'
                    : 'Verify',
              ),
            ),
            if (_verificationId != null && !_verified)
              TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(() {
                        _verificationId = null;
                        _error = null;
                      }),
                child: const Text('Change number or resend'),
              ),
          ],
        ),
      ),
    );
  }
}
