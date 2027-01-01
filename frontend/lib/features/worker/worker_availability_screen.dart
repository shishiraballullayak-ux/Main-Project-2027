import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/worker_application.dart';
import '../../core/services/customer_api_client.dart';
import '../authentication/customer_auth_service.dart';

class WorkerAvailabilityScreen extends StatefulWidget {
  const WorkerAvailabilityScreen({
    required this.worker,
    required this.authService,
    super.key,
  });

  final WorkerApplication worker;
  final CustomerAuthService authService;

  @override
  State<WorkerAvailabilityScreen> createState() =>
      _WorkerAvailabilityScreenState();
}

class _WorkerAvailabilityScreenState extends State<WorkerAvailabilityScreen> {
  late WorkerApplication _worker;
  late DateTime _month;
  bool _saving = false;
  String? _error;

  DateTime get _today {
    final india = DateTime.now().toUtc().add(
      const Duration(hours: 5, minutes: 30),
    );
    return DateTime(india.year, india.month, india.day);
  }

  @override
  void initState() {
    super.initState();
    _worker = widget.worker;
    final today = _today;
    _month = DateTime(today.year, today.month);
  }

  Future<void> _toggle(DateTime day) async {
    final date = DateFormat('yyyy-MM-dd', 'en').format(day);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final result = await widget.authService.updateWorker('availability', {
        'date': date,
        'available': !_worker.availableDates.contains(date),
      });
      if (mounted) setState(() => _worker = result);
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

  Future<void> _jumpToDate() async {
    final today = _today;
    final initial = _month.isBefore(today) ? today : _month;
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: DateTime(9999, 12, 31),
    );
    if (date != null && mounted) {
      setState(() => _month = DateTime(date.year, date.month));
    }
  }

  @override
  Widget build(BuildContext context) {
    final firstWeekday = DateTime(_month.year, _month.month).weekday % 7;
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final today = _today;
    return Scaffold(
      appBar: AppBar(title: const Text('Set availability')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Select the days you are available. Tap a selected day to remove it.',
          ),
          const SizedBox(height: 8),
          const Text(
            'Customer booking and assigned-day locking are not available yet.',
          ),
          if (_worker.onHold)
            const Text(
              'Your account is on hold, so changes are not allowed.',
              style: TextStyle(color: Colors.red),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: 'Previous month',
                onPressed:
                    _saving ||
                        (_month.year == today.year &&
                            _month.month == today.month)
                    ? null
                    : () => setState(
                        () => _month = DateTime(_month.year, _month.month - 1),
                      ),
                icon: const Icon(Icons.chevron_left),
              ),
              TextButton(
                onPressed: _saving ? null : _jumpToDate,
                child: Text(
                  DateFormat.yMMMM(Localizations.localeOf(context).toString())
                      .format(_month),
                ),
              ),
              IconButton(
                tooltip: 'Next month',
                onPressed:
                    _saving || (_month.year == 9999 && _month.month == 12)
                    ? null
                    : () => setState(
                        () => _month = DateTime(_month.year, _month.month + 1),
                      ),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Row(
            children: [
              for (final name in ['S', 'M', 'T', 'W', 'T', 'F', 'S'])
                Expanded(child: Center(child: Text(name))),
            ],
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
            ),
            itemCount: firstWeekday + days,
            itemBuilder: (context, index) {
              final number = index - firstWeekday + 1;
              if (number < 1) return const SizedBox.shrink();
              final day = DateTime(_month.year, _month.month, number);
              final selected = _worker.availableDates.contains(
                DateFormat('yyyy-MM-dd', 'en').format(day),
              );
              return Padding(
                padding: const EdgeInsets.all(2),
                child: Material(
                  color: selected
                      ? const Color(0xFF245C35)
                      : Colors.transparent,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _saving || _worker.onHold || day.isBefore(today)
                        ? null
                        : () => _toggle(day),
                    child: Center(
                      child: Text(
                        '$number',
                        style: TextStyle(
                          color: selected
                              ? Colors.white
                              : day.isBefore(today)
                              ? Colors.grey
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          if (_saving) const Center(child: CircularProgressIndicator()),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: Colors.red)),
        ],
      ),
    );
  }
}
