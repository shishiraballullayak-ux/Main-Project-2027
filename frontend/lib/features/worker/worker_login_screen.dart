import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../authentication/customer_auth_service.dart';
import '../authentication/otp_verification_screen.dart';
import '../authentication/sign_in_role_store.dart';

const _forestGreen = Color(0xFF245C35);
const _background = Color(0xFFF7F9F4);

class WorkerLoginScreen extends StatefulWidget {
  const WorkerLoginScreen({this.authService, super.key});

  final CustomerAuthService? authService;

  @override
  State<WorkerLoginScreen> createState() => _WorkerLoginScreenState();
}

class _WorkerLoginScreenState extends State<WorkerLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  bool _isSendingCode = false;
  String? _errorMessage;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _requestOtp() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSendingCode = true;
      _errorMessage = null;
    });
    await SignInRoleStore.save(SignInRole.worker);
    final authService = widget.authService ?? CustomerAuthService.instance;
    final phoneNumber = '+91${_phone.text}';
    await authService.sendPhoneVerification(
      phoneNumber: phoneNumber,
      onCodeSent: (verificationId, resendToken) {
        if (!mounted) return;
        setState(() => _isSendingCode = false);
        Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => OtpVerificationScreen(
              phoneNumber: phoneNumber,
              verificationId: verificationId,
              resendToken: resendToken,
              authService: authService,
            ),
          ),
        );
      },
      onVerificationCompleted: () {
        if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
      },
      onVerificationFailed: (message) {
        if (!mounted) return;
        setState(() {
          _errorMessage = message;
          _isSendingCode = false;
        });
      },
      onAutoRetrievalTimeout: (_) {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        title: const Text('Worker sign in'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Use the mobile number from your approved application.',
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      enabled: !_isSendingCode,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      validator: (value) =>
                          RegExp(r'^[6-9]\d{9}$').hasMatch(value!)
                          ? null
                          : 'Enter a valid 10-digit Indian mobile number.',
                      decoration: InputDecoration(
                        labelText: 'Mobile number',
                        prefixText: '+91 ',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _errorMessage!,
                        style: const TextStyle(color: Color(0xFFB3261E)),
                      ),
                    ],
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: _isSendingCode ? null : _requestOtp,
                        style: FilledButton.styleFrom(
                          backgroundColor: _forestGreen,
                          foregroundColor: Colors.white,
                        ),
                        child: Text(_isSendingCode ? 'Sending…' : 'Get OTP'),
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
