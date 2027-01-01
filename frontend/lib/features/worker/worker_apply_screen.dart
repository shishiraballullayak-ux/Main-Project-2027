import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/worker_application.dart';
import '../../core/services/customer_api_client.dart';
import '../../core/services/indian_location_directory.dart';
import '../../core/services/worker_api_client.dart';
import '../authentication/customer_auth_service.dart';
import '../customer/profile_setup_screen.dart' show SearchableLocationPicker;

const _forestGreen = Color(0xFF245C35);
const _background = Color(0xFFF7F9F4);
const _mainText = Color(0xFF18251B);
const _errorRed = Color(0xFFB3261E);

class WorkerApplyScreen extends StatefulWidget {
  const WorkerApplyScreen({
    this.apiClient,
    this.locationDirectory,
    this.worker,
    this.authService,
    super.key,
  }) : assert(worker == null || authService != null);

  final WorkerApiClient? apiClient;
  final IndianLocationDirectory? locationDirectory;

  /// Set when an approved worker applies to be verified for more works.
  final WorkerApplication? worker;
  final CustomerAuthService? authService;

  @override
  State<WorkerApplyScreen> createState() => _WorkerApplyScreenState();
}

class _WorkerApplyScreenState extends State<WorkerApplyScreen> {
  late final _api = widget.apiClient ?? WorkerApiClient();
  late final _locations = widget.locationDirectory ?? IndianLocationDirectory();
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _age = TextEditingController();
  late final _pinCode = TextEditingController(text: widget.worker?.pinCode);
  final Set<String> _workTypes = {};

  WorkerApplyOptions? _options;
  List<IndianLocationOption> _states = const [];
  IndianLocationOption? _state;
  IndianLocationOption? _district;
  SlotDates? _slots;
  int _slotRequest = 0;
  String? _slotError;
  String? _date;
  String? _loadError;
  String? _errorMessage;
  bool _isSubmitting = false;
  WorkerApplication? _submitted;

  bool get _moreWork => widget.worker != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _age.dispose();
    _pinCode.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loadError = null);
    try {
      final enabled = await _api.fetchEnabledStates();
      final states = [
        for (final state in await _locations.fetchStates())
          if (enabled.contains(state.name)) state,
      ];
      final options = await _api.fetchApplyOptions();
      if (!mounted) return;
      setState(() {
        _states = states;
        _options = options;
      });
      await _restoreDistrict();
    } on CustomerApiException catch (error) {
      _showLoadError(error.message);
    } on IndianLocationException catch (error) {
      _showLoadError(error.message);
    } on FormatException {
      _showLoadError('AgriHire returned an invalid response. Please retry.');
    }
  }

  void _showLoadError(String message) {
    if (mounted) setState(() => _loadError = message);
  }

  // Starts from the worker's profile; another district can still be picked.
  Future<void> _restoreDistrict() async {
    final worker = widget.worker;
    if (worker == null) return;
    IndianLocationOption? named(
      List<IndianLocationOption> options,
      String name,
    ) => options
        .where((o) => o.name.toLowerCase() == name.trim().toLowerCase())
        .firstOrNull;

    final state = named(_states, worker.state);
    if (state == null) return;
    final districts = await _locations.fetchDistricts(state.code);
    if (!mounted) return;
    setState(() {
      _state = state;
      _district = named(districts, worker.district);
    });
  }

  /// Open dates depend on the district and on how many works are selected.
  Future<void> _loadSlots() async {
    final request = ++_slotRequest;
    setState(() {
      _slots = null;
      _slotError = null;
    });
    final district = _district;
    if (district == null || _workTypes.isEmpty) return;
    try {
      final slots = await _api.fetchSlots(
        state: _state!.name,
        district: district.name,
        workCount: _workTypes.length,
      );
      if (!mounted || request != _slotRequest) return;
      setState(() {
        _slots = slots;
        if (!slots.dates.any((d) => d.date == _date && d.available)) {
          _date = null;
        }
      });
    } on CustomerApiException catch (error) {
      if (mounted && request == _slotRequest) {
        setState(() => _slotError = error.message);
      }
    } on FormatException {
      if (mounted && request == _slotRequest) {
        setState(() => _slotError = 'Could not load dates. Please retry.');
      }
    }
  }

  Future<IndianLocationOption?> _pick(
    String title,
    List<IndianLocationOption> options,
  ) {
    return showModalBottomSheet<IndianLocationOption>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (_) => SearchableLocationPicker(
        title: title,
        options: options,
        labelOf: (option) => option.name,
        allowCustom: false,
      ),
    );
  }

  Future<void> _pickState() async {
    final state = await _pick('Select state', _states);
    if (state == null || !mounted) return;
    setState(() {
      _state = state;
      _district = null;
    });
    await _loadSlots();
  }

  Future<void> _pickDistrict() async {
    final state = _state!;
    try {
      final districts = await _locations.fetchDistricts(state.code);
      if (!mounted) return;
      final district = await _pick('Select district', districts);
      if (district == null || !mounted || _state != state) return;
      setState(() => _district = district);
      await _loadSlots();
    } on IndianLocationException catch (error) {
      if (mounted) setState(() => _errorMessage = error.message);
    }
  }

  Future<void> _submit() async {
    final fieldsValid = _formKey.currentState!.validate();
    final missing = _state == null || _district == null
        ? 'Select your state and district.'
        : _workTypes.isEmpty
        ? 'Select at least one type of work.'
        : _date == null
        ? 'Select a verification date.'
        : null;
    setState(() => _errorMessage = missing);
    if (!fieldsValid || missing != null) return;

    setState(() => _isSubmitting = true);
    try {
      final application = _moreWork
          ? await widget.authService!.requestWorkerWork({
              'state': _state!.name,
              'district': _district!.name,
              'pinCode': _pinCode.text,
              'workTypes': _workTypes.toList(),
              'verificationDate': _date!,
            })
          : await _api.apply(
              name: _name.text.trim(),
              phoneNumber: _phone.text,
              email: _email.text.trim(),
              age: int.parse(_age.text),
              state: _state!.name,
              district: _district!.name,
              pinCode: _pinCode.text,
              workTypes: _workTypes.toList(),
              verificationDate: _date!,
            );
      if (!mounted) return;
      setState(() => _submitted = application);
    } on CustomerApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.message;
        _isSubmitting = false;
      });
      // Someone else took the last slot, so show the current availability.
      if (error.code == 'date_full') await _loadSlots();
    } on FirebaseAuthException {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Your sign-in could not be refreshed. Please retry.';
        _isSubmitting = false;
      });
    } on FormatException {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'AgriHire returned an invalid response. Please retry.';
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        title: Text(_moreWork ? 'Apply for other works' : 'Apply as a worker'),
      ),
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    final submitted = _submitted;
    if (submitted != null) {
      return _ApplicationSubmitted(submitted, moreWork: _moreWork);
    }
    final loadError = _loadError;
    if (loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(loadError, textAlign: TextAlign.center),
              const SizedBox(height: 14),
              FilledButton(onPressed: _load, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    final options = _options;
    if (options == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!_moreWork) ..._personalFields(),
                _selector(
                  label: 'State',
                  value: _state?.name,
                  onTap: _pickState,
                ),
                _selector(
                  label: 'District',
                  value: _district?.name,
                  onTap: _state == null ? null : _pickDistrict,
                ),
                _field(
                  key: 'pin',
                  controller: _pinCode,
                  label: 'PIN code (to find the nearest venue)',
                  maxLength: 6,
                  keyboardType: TextInputType.number,
                  digitsOnly: true,
                  validator: (value) => RegExp(r'^\d{6}$').hasMatch(value!)
                      ? null
                      : 'Enter a six-digit PIN.',
                ),
                _heading('Work you can do (select one or more)'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final type in options.workTypes)
                      if (!(widget.worker?.workTypes.contains(type) ?? false))
                        FilterChip(
                          label: Text(type),
                          selected: _workTypes.contains(type),
                          onSelected: (selected) {
                            setState(() {
                              selected
                                  ? _workTypes.add(type)
                                  : _workTypes.remove(type);
                            });
                            _loadSlots();
                          },
                        ),
                  ],
                ),
                const SizedBox(height: 18),
                _heading('Verification date'),
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Text(
                    'Each work takes 20 minutes. Your venue and time are '
                    'allotted automatically.',
                  ),
                ),
                _dates(),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 14),
                  Text(
                    _errorMessage!,
                    style: const TextStyle(color: _errorRed),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: _isSubmitting ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: _forestGreen,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(_isSubmitting ? 'Submitting…' : 'Submit'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _personalFields() {
    return [
      _field(
        key: 'name',
        controller: _name,
        label: 'Name',
        maxLength: 100,
        validator: (value) => value!.trim().isEmpty ? 'Enter your name.' : null,
      ),
      _field(
        key: 'phone',
        controller: _phone,
        label: 'Mobile number',
        prefix: '+91 ',
        maxLength: 10,
        keyboardType: TextInputType.phone,
        digitsOnly: true,
        validator: (value) => RegExp(r'^[6-9]\d{9}$').hasMatch(value!)
            ? null
            : 'Enter a valid 10-digit Indian mobile number.',
      ),
      _field(
        key: 'email',
        controller: _email,
        label: 'Email (optional)',
        maxLength: 254,
        keyboardType: TextInputType.emailAddress,
        validator: (value) =>
            value!.trim().isEmpty ||
                RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim())
            ? null
            : 'Enter a valid email address.',
      ),
      _field(
        key: 'age',
        controller: _age,
        label: 'Age',
        maxLength: 2,
        keyboardType: TextInputType.number,
        digitsOnly: true,
        validator: (value) {
          final age = int.tryParse(value!) ?? 0;
          return age >= 18 && age <= 65
              ? null
              : 'Age must be between 18 and 65.';
        },
      ),
    ];
  }

  Widget _dates() {
    if (_district == null || _workTypes.isEmpty) {
      return const Text('Select your district and work to see open dates.');
    }
    if (_slotError != null) {
      return Row(
        children: [
          Expanded(child: Text(_slotError!)),
          TextButton(onPressed: _loadSlots, child: const Text('Retry')),
        ],
      );
    }
    final slots = _slots;
    if (slots == null) return const Center(child: CircularProgressIndicator());
    if (slots.venueCount == 0) {
      return const Text(
        'Verification booking is not open in this district yet.',
        style: TextStyle(color: _errorRed),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in slots.dates)
          ChoiceChip(
            key: ValueKey('date-${option.date}'),
            label: Text(
              '${_formatDate(context, option.date)}'
              '${option.available ? '' : ' · Unavailable'}',
            ),
            selected: _date == option.date,
            onSelected: option.available
                ? (_) => setState(() => _date = option.date)
                : null,
          ),
      ],
    );
  }

  Widget _heading(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(color: _mainText, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _field({
    required String key,
    required TextEditingController controller,
    required String label,
    required int maxLength,
    required FormFieldValidator<String> validator,
    TextInputType? keyboardType,
    String? prefix,
    bool digitsOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        key: ValueKey('worker-$key'),
        controller: controller,
        keyboardType: keyboardType,
        textInputAction: TextInputAction.next,
        inputFormatters: [
          if (digitsOnly) FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(maxLength),
        ],
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          prefixText: prefix,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }

  Widget _selector({
    required String label,
    required String? value,
    required VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: InputDecorator(
          isEmpty: value == null,
          decoration: InputDecoration(
            labelText: label,
            enabled: onTap != null,
            filled: true,
            fillColor: Colors.white,
            suffixIcon: const Icon(Icons.arrow_drop_down_rounded),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: value == null ? null : Text(value),
        ),
      ),
    );
  }
}

String _formatDate(BuildContext context, String date) {
  return MaterialLocalizations.of(context)
      .formatMediumDate(DateTime.parse(date));
}

class _ApplicationSubmitted extends StatelessWidget {
  const _ApplicationSubmitted(this.application, {required this.moreWork});

  final WorkerApplication application;
  final bool moreWork;

  @override
  Widget build(BuildContext context) {
    final booking = moreWork ? application.workRequest! : application.booking;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: _forestGreen,
              size: 64,
            ),
            const SizedBox(height: 16),
            const Text(
              'Application submitted',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _mainText,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Application number: ${application.applicationNumber}\n'
              'Status: ${booking.status}',
              textAlign: TextAlign.center,
              style: const TextStyle(height: 1.6),
            ),
            const SizedBox(height: 14),
            BookingDetails(booking),
            const SizedBox(height: 14),
            Text(
              'AgriHire will send a confirmation message to '
              '+91 ${application.phoneNumber.substring(3)}.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(application),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}

/// The date, venue and time allotted to each work.
class BookingDetails extends StatelessWidget {
  const BookingDetails(this.booking, {super.key});

  final SlotBooking booking;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'Verification date: '
          '${_formatDate(context, booking.verificationDate)}',
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        if (booking.venue.isNotEmpty)
          Text(booking.venue, textAlign: TextAlign.center),
        for (final session in booking.sessions)
          Text(
            '${session.workType}: ${session.start} - ${session.end}',
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}
