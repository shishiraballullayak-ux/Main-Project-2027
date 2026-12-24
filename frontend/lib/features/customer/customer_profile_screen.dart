import 'package:material_ui/material_ui.dart';

import '../../core/models/customer_account.dart';

const _forestGreen = Color(0xFF245C35);
const _pageBackground = Color(0xFFF7F9F4);
const _secondaryText = Color(0xFF788579);

class CustomerProfileScreen extends StatelessWidget {
  const CustomerProfileScreen({
    required this.account,
    required this.onSignOut,
    super.key,
  });

  final CustomerAccount account;
  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBackground,
      appBar: AppBar(
        backgroundColor: _pageBackground,
        title: const Text('My profile'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 10, 22, 30),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 48,
                      backgroundColor: const Color(0xFFE7EEDF),
                      foregroundImage: account.profileImage.isEmpty
                          ? null
                          : NetworkImage(account.profileImage),
                      child: account.profileImage.isEmpty
                          ? const Icon(
                              Icons.person_rounded,
                              color: _forestGreen,
                              size: 42,
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    account.name,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: _forestGreen,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    account.accountNumber,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: _secondaryText,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 25),
                  _ProfileDetail(
                    label: 'Mobile number',
                    value: account.phoneNumber,
                  ),
                  _ProfileDetail(
                    label: 'Email address',
                    value: account.email.isEmpty
                        ? 'Not provided'
                        : account.email,
                  ),
                  _ProfileDetail(label: 'Address line', value: account.address),
                  _ProfileDetail(
                    label: 'City / Town / Panchayat',
                    value: account.location,
                  ),
                  _ProfileDetail(
                    label: 'District and state',
                    value: '${account.district}, ${account.state}',
                  ),
                  _ProfileDetail(label: 'PIN code', value: account.pinCode),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await onSignOut();
                    },
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Log out'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _forestGreen,
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileDetail extends StatelessWidget {
  const _ProfileDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE7ECE3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: _secondaryText, fontSize: 12),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF18251B),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
