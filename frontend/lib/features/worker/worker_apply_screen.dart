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
                _introCard(),
                if (!_moreWork)
                  _sectionCard(
                    icon: Icons.person_outline_rounded,
                    title: 'Personal information',
                    subtitle: 'Tell us how to reach you and verify your age.',
                    children: _personalFields(),
                  ),
                _sectionCard(
                  icon: Icons.location_on_outlined,
                  title: 'Location details',
                  subtitle: 'Choose where you would like to work.',
                  children: [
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
                  ],
                ),
                _sectionCard(
                  icon: Icons.handyman_outlined,
                  title: 'Work preferences',
                  subtitle: 'Select all the work you can do.',
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final type in options.workTypes)
                          if (!(widget.worker?.workTypes.contains(type) ??
                              false))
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
                  ],
                ),
                _sectionCard(
                  icon: Icons.calendar_month_outlined,
                  title: 'Choose a verification date',
                  subtitle:
                      'Your venue and appointment time are assigned '
                      'automatically.',
                  children: [_dates()],
                ),
                if (_errorMessage != null) ...[
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1EF),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFF4C7C2)),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: _errorRed),
                    ),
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

  Widget _introCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2E9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.eco_outlined, color: _forestGreen),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _moreWork ? 'Add more work to your profile' : 'Join AgriHire',
                  style: const TextStyle(
                    color: _mainText,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _moreWork
                      ? 'Choose another skill and a convenient verification date.'
                      : 'Share a few details to get started. It only takes a moment.',
                  style: const TextStyle(color: Color(0xFF536357), height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE3E9DF)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A18251B),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: _forestGreen, size: 21),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: _mainText,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 30, bottom: 14),
            child: Text(
              subtitle,
              style: const TextStyle(color: Color(0xFF667267), height: 1.35),
            ),
          ),
          ...children,
        ],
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
      return _dateHint(
        'Select your district and work to see available appointments.',
      );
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
    if (slots == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (slots.venueCount == 0) {
      return _dateHint(
        'Verification booking is not open in this district yet.',
        color: _errorRed,
      );
    }
    final availableCount = slots.dates.where((date) => date.available).length;
    if (slots.dates.isEmpty) {
      return _dateHint('No open dates at the moment. Please check again soon.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(
              Icons.event_available_outlined,
              size: 17,
              color: _forestGreen,
            ),
            const SizedBox(width: 7),
            Text(
              '$availableCount ${availableCount == 1 ? 'date' : 'dates'} available',
              style: const TextStyle(
                color: _forestGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: [
            for (final option in slots.dates)
              _dateChoice(option.date, option.available),
          ],
        ),
      ],
    );
  }

  Widget _dateChoice(String value, bool available) {
    final date = DateTime.parse(value);
    final selected = _date == value;
    final localizations = MaterialLocalizations.of(context);
    return SizedBox(
      width: 96,
      child: ChoiceChip(
        key: ValueKey('date-$value'),
        selected: selected,
        onSelected: available ? (_) => setState(() => _date = value) : null,
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 5),
        label: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              localizations.narrowWeekdays[date.weekday % 7],
              style: TextStyle(
                color: available ? _forestGreen : const Color(0xFF8A918A),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${date.day}',
              style: TextStyle(
                color: available ? _mainText : const Color(0xFF8A918A),
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              localizations.formatMonthYear(date),
              style: TextStyle(
                color: available ? _mainText : const Color(0xFF8A918A),
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              available ? 'Open' : 'Full',
              style: TextStyle(
                color: available
                    ? (selected ? _forestGreen : const Color(0xFF667267))
                    : const Color(0xFF8A918A),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        selectedColor: const Color(0xFFE5F1E5),
        backgroundColor: Colors.white,
        disabledColor: const Color(0xFFF4F5F2),
        side: BorderSide(
          color: selected ? _forestGreen : const Color(0xFFDCE4D9),
          width: selected ? 1.5 : 1,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  Widget _dateHint(String text, {Color color = const Color(0xFF667267)}) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text, style: TextStyle(color: color, height: 1.4)),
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
          prefixIcon: Icon(switch (key) {
            'name' => Icons.person_outline_rounded,
            'phone' => Icons.phone_outlined,
            'email' => Icons.mail_outline_rounded,
            'age' => Icons.cake_outlined,
            _ => Icons.location_on_outlined,
          }),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFDCE4D9)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFDCE4D9)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _forestGreen, width: 1.5),
          ),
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
            prefixIcon: const Icon(Icons.place_outlined),
            suffixIcon: const Icon(Icons.arrow_drop_down_rounded),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFDCE4D9)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFDCE4D9)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _forestGreen, width: 1.5),
            ),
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
