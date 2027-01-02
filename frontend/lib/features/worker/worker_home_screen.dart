import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_language.dart';
import '../../core/models/worker_application.dart';
import '../../core/services/customer_api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_ui.dart';
import '../authentication/customer_auth_service.dart';
import '../customer/coming_soon_screen.dart';
import '../customer/profile_avatar.dart';
import '../customer/settings/info_screens.dart';
import '../customer/settings/language_screen.dart';
import 'worker_availability_screen.dart';
import 'worker_profile_screen.dart';

class WorkerHomeScreen extends StatefulWidget {
  const WorkerHomeScreen({required this.authService, super.key});

  final CustomerAuthService authService;

  @override
  State<WorkerHomeScreen> createState() => _WorkerHomeScreenState();
}

class _WorkerHomeScreenState extends State<WorkerHomeScreen> {
  WorkerApplication? _worker;
  String? _error;
  bool _loading = true;
  bool _settings = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final worker = await widget.authService.createWorkerSession();
      if (!mounted) return;
      applyLanguage(worker.language);
      setState(() => _worker = worker);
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
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _open(
    Widget page, {
    bool refresh = false,
    bool closeDrawer = true,
  }) async {
    if (closeDrawer) Navigator.of(context).pop();
    await Navigator.of(
      context,
    ).push<dynamic>(MaterialPageRoute<dynamic>(builder: (_) => page));
    if (refresh && mounted) await _load();
  }

  Future<void> _selectLanguage(String code) async {
    final worker = await widget.authService.updateWorker('language', {
      'language': code,
    });
    if (!mounted) return;
    applyLanguage(worker.language);
    setState(() => _worker = worker);
  }

  Future<void> _copyWorkerId(String id) async {
    await Clipboard.setData(ClipboardData(text: id));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$id copied')));
  }

  Future<void> _logout() async {
    Navigator.of(context).pop();
    await _signOut();
  }

  Future<void> _signOut() async {
    try {
      await widget.authService.signOut();
    } on FirebaseAuthException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not sign out. Please retry.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final worker = _worker;
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      drawer: worker == null || _loading
          ? null
          : Drawer(
              backgroundColor: AppColors.surface,
              child: SafeArea(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 12),
                  children: _settings ? _settingsItems() : _menuItems(worker),
                ),
              ),
            ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? ResponsivePageBody(
              maxWidth: 440,
              centerVertically: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppAlertBanner(message: _error!),
                  const SizedBox(height: 16),
                  FilledButton(onPressed: _load, child: const Text('Retry')),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _signOut,
                    child: const Text('Sign out'),
                  ),
                ],
              ),
            )
          : worker == null
          ? const Center(child: Text('Unable to load your worker account.'))
          : ResponsivePageBody(
              maxWidth: 780,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Builder(
                        builder: (context) => IconButton(
                          onPressed: Scaffold.of(context).openDrawer,
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).openAppDrawerTooltip,
                          icon: const Icon(
                            Icons.menu_rounded,
                            color: AppColors.forestGreen,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'AgriHire',
                          style: TextStyle(
                            color: AppColors.forestGreen,
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _open(
                          WorkerProfileScreen(
                            worker: worker,
                            authService: widget.authService,
                          ),
                          refresh: true,
                          closeDrawer: false,
                        ),
                        tooltip: 'My profile',
                        icon: ProfileAvatar(
                          image: worker.profileImage,
                          size: 44,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (worker.onHold) ...[
                    const AppAlertBanner(
                      title: 'Your account is on hold',
                      message:
                          'You can view your details but cannot make changes. '
                          'Contact AgriHire support.',
                      tone: AppAlertTone.warning,
                    ),
                    const SizedBox(height: 16),
                  ],
                  Text(
                    'Welcome, ${worker.name}',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.mainText,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Worker ID: ${worker.applicationNumber}',
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppIdCard(
                    label: 'VERIFIED WORKER ID',
                    idText: worker.applicationNumber,
                    icon: Icons.badge_rounded,
                    trailingIcon: Icons.copy_rounded,
                    onTap: () => _copyWorkerId(worker.applicationNumber),
                  ),
                  const SizedBox(height: 20),
                  AppSectionCard(
                    icon: Icons.verified_outlined,
                    title: 'Verified skills',
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final work in worker.workTypes)
                            Chip(
                              backgroundColor: AppColors.tintGreen,
                              side: const BorderSide(color: AppColors.border),
                              avatar: const Icon(
                                Icons.verified_rounded,
                                color: AppColors.forestGreen,
                                size: 18,
                              ),
                              label: Text(
                                work,
                                style: const TextStyle(
                                  color: AppColors.mainText,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  AppSectionCard(
                    icon: Icons.calendar_month_outlined,
                    title: 'Your availability',
                    subtitle: worker.availableDates.isEmpty
                        ? 'Select the days you are available to take work.'
                        : '${worker.availableDates.length} available '
                              '${worker.availableDates.length == 1 ? 'day' : 'days'} saved.',
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _open(
                          WorkerAvailabilityScreen(
                            worker: worker,
                            authService: widget.authService,
                          ),
                          refresh: true,
                          closeDrawer: false,
                        ),
                        icon: const Icon(Icons.edit_calendar_outlined),
                        label: const Text('Manage availability'),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      'Work assignments and payments will appear here when booking is available.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 12.5,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  List<Widget> _menuItems(WorkerApplication worker) {
    final l10n = context.l10n;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Row(
          children: [
            ProfileAvatar(image: worker.profileImage, size: 54),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    worker.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.mainText,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    worker.applicationNumber,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const Divider(),
      ListTile(
        leading: const Icon(
          Icons.person_outline_rounded,
          color: AppColors.forestGreen,
        ),
        title: Text(l10n.menuMyProfile),
        onTap: () => _open(
          WorkerProfileScreen(worker: worker, authService: widget.authService),
          refresh: true,
        ),
      ),
      ListTile(
        leading: const Icon(
          Icons.calendar_month_outlined,
          color: AppColors.forestGreen,
        ),
        title: const Text('Set availability'),
        onTap: () => _open(
          WorkerAvailabilityScreen(
            worker: worker,
            authService: widget.authService,
          ),
          refresh: true,
        ),
      ),
      for (final item in <(String, IconData)>[
        ('Work', Icons.work_outline_rounded),
        ('Work history', Icons.history_rounded),
        ('Payment history', Icons.payments_outlined),
        ('Notifications', Icons.notifications_outlined),
      ])
        ListTile(
          leading: Icon(item.$2, color: AppColors.forestGreen),
          title: Text(item.$1),
          onTap: () => _open(ComingSoonScreen(title: item.$1)),
        ),
      ListTile(
        leading: const Icon(
          Icons.settings_outlined,
          color: AppColors.forestGreen,
        ),
        title: Text(l10n.menuSettings),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
        onTap: () => setState(() => _settings = true),
      ),
      const Divider(),
      ListTile(
        leading: const Icon(Icons.logout_rounded, color: AppColors.forestGreen),
        title: Text(l10n.menuLogout),
        onTap: _logout,
      ),
    ];
  }

  List<Widget> _settingsItems() {
    final l10n = context.l10n;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 16, 8),
        child: Row(
          children: [
            IconButton(
              onPressed: () => setState(() => _settings = false),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: AppColors.forestGreen,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                l10n.menuSettings,
                style: const TextStyle(
                  color: AppColors.mainText,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
      const Divider(),
      ListTile(
        leading: const Icon(
          Icons.translate_rounded,
          color: AppColors.forestGreen,
        ),
        title: Text(l10n.settingsLanguage),
        onTap: () => _open(LanguageScreen(onLanguageSelected: _selectLanguage)),
      ),
      for (final item in <(String, IconData, Widget)>[
        (
          l10n.settingsHelp,
          Icons.help_outline_rounded,
          const HelpSupportScreen(),
        ),
        (
          l10n.settingsTerms,
          Icons.description_outlined,
          const TermsScreen(),
        ),
        (
          l10n.settingsPrivacy,
          Icons.privacy_tip_outlined,
          const PrivacyPolicyScreen(),
        ),
        (l10n.settingsAbout, Icons.info_outline_rounded, const AboutScreen()),
      ])
        ListTile(
          leading: Icon(item.$2, color: AppColors.forestGreen),
          title: Text(item.$1),
          onTap: () => _open(item.$3),
        ),
    ];
  }
}
