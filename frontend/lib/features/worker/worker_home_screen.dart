import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_language.dart';
import '../../core/models/worker_application.dart';
import '../../core/services/customer_api_client.dart';
import '../authentication/customer_auth_service.dart';
import '../customer/coming_soon_screen.dart';
import '../customer/profile_avatar.dart';
import '../customer/settings/info_screens.dart';
import '../customer/settings/language_screen.dart';
import 'worker_availability_screen.dart';
import 'worker_profile_screen.dart';

const _forestGreen = Color(0xFF245C35);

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

  Future<void> _open(Widget page, {bool refresh = false}) async {
    Navigator.of(context).pop();
    await Navigator.of(context)
        .push<dynamic>(MaterialPageRoute<dynamic>(builder: (_) => page));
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
      appBar: AppBar(title: const Text('Worker home')),
      drawer: worker == null || _loading
          ? null
          : Drawer(
              child: SafeArea(
                child: ListView(
                  children: _settings ? _settingsItems() : _menuItems(worker),
                ),
              ),
            ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(_error!, textAlign: TextAlign.center),
                  ),
                  FilledButton(onPressed: _load, child: const Text('Retry')),
                  TextButton(
                    onPressed: _signOut,
                    child: const Text('Sign out'),
                  ),
                ],
              ),
            )
          : worker == null
          ? const Center(child: Text('Unable to load your worker account.'))
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                if (worker.onHold)
                  const Card(
                    child: ListTile(
                      leading: Icon(Icons.pause_circle_outline),
                      title: Text('Your account is on hold'),
                      subtitle: Text(
                        'You can view it but not make changes. '
                        'Contact AgriHire support.',
                      ),
                    ),
                  ),
                Row(
                  children: [
                    ProfileAvatar(image: worker.profileImage, size: 64),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome, ${worker.name}',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          Text('Worker ID: ${worker.applicationNumber}'),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.calendar_month_outlined,
                      color: _forestGreen,
                    ),
                    title: const Text('Your availability'),
                    subtitle: const Text(
                      'Open the menu to select your available days.',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Work assignments and payments will appear here when booking is available.',
                ),
              ],
            ),
    );
  }

  List<Widget> _menuItems(WorkerApplication worker) {
    final l10n = context.l10n;
    return [
      ListTile(
        leading: ProfileAvatar(image: worker.profileImage, size: 48),
        title: Text(worker.name),
        subtitle: Text(worker.applicationNumber),
      ),
      const Divider(),
      ListTile(
        leading: const Icon(Icons.person_outline),
        title: Text(l10n.menuMyProfile),
        onTap: () => _open(
          WorkerProfileScreen(worker: worker, authService: widget.authService),
          refresh: true,
        ),
      ),
      ListTile(
        leading: const Icon(Icons.calendar_month_outlined),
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
        ('Work', Icons.work_outline),
        ('Work history', Icons.history),
        ('Payment history', Icons.payments_outlined),
        ('Notifications', Icons.notifications_outlined),
      ])
        ListTile(
          leading: Icon(item.$2),
          title: Text(item.$1),
          onTap: () => _open(ComingSoonScreen(title: item.$1)),
        ),
      ListTile(
        leading: const Icon(Icons.settings_outlined),
        title: Text(l10n.menuSettings),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => setState(() => _settings = true),
      ),
      const Divider(),
      ListTile(
        leading: const Icon(Icons.logout),
        title: Text(l10n.menuLogout),
        onTap: _logout,
      ),
    ];
  }

  List<Widget> _settingsItems() {
    final l10n = context.l10n;
    return [
      ListTile(
        leading: const Icon(Icons.arrow_back),
        title: Text(l10n.menuSettings),
        onTap: () => setState(() => _settings = false),
      ),
      const Divider(),
      ListTile(
        leading: const Icon(Icons.translate),
        title: Text(l10n.settingsLanguage),
        onTap: () => _open(LanguageScreen(onLanguageSelected: _selectLanguage)),
      ),
      for (final item in <(String, IconData, Widget)>[
        (l10n.settingsHelp, Icons.help_outline, const HelpSupportScreen()),
        (l10n.settingsTerms, Icons.description_outlined, const TermsScreen()),
        (
          l10n.settingsPrivacy,
          Icons.privacy_tip_outlined,
          const PrivacyPolicyScreen(),
        ),
        (l10n.settingsAbout, Icons.info_outline, const AboutScreen()),
      ])
        ListTile(
          leading: Icon(item.$2),
          title: Text(item.$1),
          onTap: () => _open(item.$3),
        ),
    ];
  }
}
