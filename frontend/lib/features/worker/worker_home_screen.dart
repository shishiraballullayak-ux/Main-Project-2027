import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/worker_application.dart';
import '../../core/services/customer_api_client.dart';
import '../authentication/customer_auth_service.dart';

const _forestGreen = Color(0xFF245C35);
const _background = Color(0xFFF7F9F4);

/// Loads the signed-in worker's account; only approved workers get in.
class WorkerHomeScreen extends StatefulWidget {
  const WorkerHomeScreen({required this.authService, super.key});

  final CustomerAuthService authService;

  @override
  State<WorkerHomeScreen> createState() => _WorkerHomeScreenState();
}

class _WorkerHomeScreenState extends State<WorkerHomeScreen> {
  late Future<WorkerApplication> _worker =
      widget.authService.createWorkerSession();

  void _retry() {
    setState(() => _worker = widget.authService.createWorkerSession());
  }

  String _errorText(Object? error) {
    if (error is CustomerApiException) return error.message;
    if (error is FirebaseAuthException) {
      return 'Your sign-in could not be refreshed. Please retry.';
    }
    return 'AgriHire returned an invalid response. Please retry.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        title: const Text('Worker account'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: widget.authService.signOut,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<WorkerApplication>(
          future: _worker,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(
                child: CircularProgressIndicator(color: _forestGreen),
              );
            }
            final worker = snapshot.data;
            if (worker != null) return _WorkerProfile(worker);
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _errorText(snapshot.error),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: _retry,
                      child: const Text('Retry'),
                    ),
                    TextButton(
                      onPressed: widget.authService.signOut,
                      child: const Text('Sign out'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WorkerProfile extends StatelessWidget {
  const _WorkerProfile(this.worker);

  final WorkerApplication worker;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Welcome, ${worker.name}',
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            Card(
              color: Colors.white,
              child: Column(
                children: [
                  _row(Icons.verified_rounded, 'Status', worker.status),
                  _row(
                    Icons.badge_outlined,
                    'Worker application',
                    worker.applicationNumber,
                  ),
                  _row(Icons.phone_outlined, 'Mobile', worker.phoneNumber),
                  if (worker.email.isNotEmpty)
                    _row(Icons.email_outlined, 'Email', worker.email),
                  _row(Icons.cake_outlined, 'Age', '${worker.age}'),
                  _row(
                    Icons.location_on_outlined,
                    'District',
                    '${worker.district}, ${worker.state}',
                  ),
                  _row(
                    Icons.agriculture_outlined,
                    'Work',
                    worker.workTypes.join(', '),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: _forestGreen),
      title: Text(label),
      subtitle: Text(value),
    );
  }
}
