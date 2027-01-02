import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/worker_application.dart';
import '../../core/services/customer_api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_ui.dart';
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
    final selectedCount = _worker.availableDates.length;

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(title: const Text('Set availability')),
      body: ResponsivePageBody(
        maxWidth: 560,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppAlertBanner(
              message:
                  'Select the days you are available. Tap a selected day to '
                  'remove it. Customer booking and assigned-day locking are '
                  'not available yet.',
              tone: AppAlertTone.info,
            ),
            if (_worker.onHold) ...[
              const SizedBox(height: 12),
              const AppAlertBanner(
                message: 'Your account is on hold, so changes are not allowed.',
                tone: AppAlertTone.warning,
              ),
            ],
            const SizedBox(height: 16),
            AppSectionCard(
              icon: Icons.calendar_month_outlined,
              title: 'Available dates',
              subtitle:
                  '$selectedCount ${selectedCount == 1 ? 'day' : 'days'} selected',
              children: [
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
                              () => _month = DateTime(
                                _month.year,
                                _month.month - 1,
                              ),
                            ),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    TextButton(
                      onPressed: _saving ? null : _jumpToDate,
                      child: Text(
                        DateFormat.yMMMM(
                          Localizations.localeOf(context).toString(),
                        ).format(_month),
                        style: const TextStyle(
                          color: AppColors.mainText,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Next month',
                      onPressed:
                          _saving || (_month.year == 9999 && _month.month == 12)
                          ? null
                          : () => setState(
                              () => _month = DateTime(
                                _month.year,
                                _month.month + 1,
                              ),
                            ),
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final name in ['S', 'M', 'T', 'W', 'T', 'F', 'S'])
                      Expanded(
                        child: Center(
                          child: Text(
                            name,
                            style: const TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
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
                    final isPast = day.isBefore(today);
                    final isToday = day == today;
                    final selected = _worker.availableDates.contains(
                      DateFormat('yyyy-MM-dd', 'en').format(day),
                    );
                    return Padding(
                      padding: const EdgeInsets.all(3),
                      child: Material(
                        color: selected
                            ? AppColors.forestGreen
                            : isToday
                            ? AppColors.tintGreen
                            : Colors.transparent,
                        shape: CircleBorder(
                          side: isToday && !selected
                              ? const BorderSide(
                                  color: AppColors.forestGreen,
                                  width: 1.3,
                                )
                              : BorderSide.none,
                        ),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: _saving || _worker.onHold || isPast
                              ? null
                              : () => _toggle(day),
                          child: Center(
                            child: Text(
                              '$number',
                              style: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : isPast
                                    ? Colors.grey.shade400
                                    : AppColors.mainText,
                                fontWeight: selected || isToday
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                const Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _LegendItem(
                      color: AppColors.forestGreen,
                      label: 'Available',
                    ),
                    _LegendItem(
                      color: AppColors.tintGreen,
                      borderColor: AppColors.forestGreen,
                      label: 'Today',
                    ),
                  ],
                ),
                if (_saving) ...[
                  const SizedBox(height: 12),
                  const Center(child: CircularProgressIndicator()),
                ],
              ],
            ),
            if (_error != null) AppAlertBanner(message: _error!),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    this.borderColor,
  });

  final Color color;
  final Color? borderColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: borderColor == null
                ? null
                : Border.all(color: borderColor!, width: 1.2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(color: AppColors.secondaryText, fontSize: 12),
        ),
      ],
    );
  }
}
