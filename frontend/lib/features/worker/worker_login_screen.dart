import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_ui.dart';
import '../authentication/customer_auth_service.dart';
import '../authentication/otp_verification_screen.dart';
import '../authentication/sign_in_role_store.dart';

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
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(title: const Text('Worker sign in')),
      body: ResponsivePageBody(
        maxWidth: 480,
        topPadding: 8,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AppBrandHeader(subtitle: 'WORKER PORTAL'),
              const SizedBox(height: 24),
              const Text(
                'Welcome back, worker',
                style: TextStyle(
                  color: AppColors.mainText,
                  fontSize: 28,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.75,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'Use the mobile number from your approved application.',
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Mobile number',
                style: TextStyle(
                  color: Color(0xFF29382D),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 9),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.forestGreen.withValues(alpha: 0.045),
                      blurRadius: 16,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 16, right: 12),
                      child: Text(
                        '+91',
                        style: TextStyle(
                          color: AppColors.forestGreen,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(width: 1, height: 26, color: AppColors.border),
                    Expanded(
                      child: TextFormField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.done,
                        enabled: !_isSendingCode,
                        maxLength: 10,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        validator: (value) =>
                            RegExp(r'^[6-9]\d{9}$').hasMatch(value!)
                            ? null
                            : 'Enter a valid 10-digit Indian mobile number.',
                        decoration: const InputDecoration(
                          hintText: '10-digit mobile number',
                          counterText: '',
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 17,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                AppAlertBanner(message: _errorMessage!),
              ],
              const SizedBox(height: 20),
              SizedBox(
                height: 54,
                child: FilledButton(
                  onPressed: _isSendingCode ? null : _requestOtp,
                  child: _isSendingCode
                      ? const SizedBox(
                          width: 21,
                          height: 21,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Get OTP'),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward_rounded, size: 19),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
