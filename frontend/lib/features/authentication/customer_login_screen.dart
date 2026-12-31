import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'customer_auth_service.dart';
import 'otp_verification_screen.dart';
import 'sign_in_role_store.dart';

const _forestGreen = Color(0xFF245C35);
const _secondaryText = Color(0xFF788579);
const _pageBackground = Color(0xFFF7F9F4);
const _logoAsset = 'assets/images/LOGO AGRIHIRE.jpeg';

class CustomerLoginScreen extends StatefulWidget {
  const CustomerLoginScreen({this.authService, super.key});

  final CustomerAuthService? authService;

  @override
  State<CustomerLoginScreen> createState() => _CustomerLoginScreenState();
}

class _CustomerLoginScreenState extends State<CustomerLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  bool _isSendingCode = false;
  String? _errorMessage;

  CustomerAuthService get _authService =>
      widget.authService ?? CustomerAuthService.instance;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _requestOtp({int? resendToken}) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSendingCode = true;
      _errorMessage = null;
    });

    await SignInRoleStore.save(SignInRole.customer);

    await _authService.sendPhoneVerification(
      phoneNumber: '+91${_phoneController.text.trim()}',
      forceResendingToken: resendToken,
      onCodeSent: (verificationId, token) {
        if (!mounted) return;
        setState(() => _isSendingCode = false);
        Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => OtpVerificationScreen(
              phoneNumber: '+91${_phoneController.text.trim()}',
              verificationId: verificationId,
              resendToken: token,
              authService: _authService,
            ),
          ),
        );
      },
      onVerificationCompleted: _returnToAuthenticatedRoot,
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

  void _returnToAuthenticatedRoot() {
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  String? _validateIndianMobileNumber(String? value) {
    final digits = value?.trim() ?? '';
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(digits)) {
      return 'Enter a valid 10-digit Indian mobile number.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 10, 22, 26),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      tooltip: 'Back to role selection',
                      icon: const Icon(Icons.arrow_back_rounded),
                      color: _forestGreen,
                    ),
                  ),
                  const SizedBox(height: 2),
                  _buildBrand(),
                  const SizedBox(height: 20),
                  const _LoginHero(),
                  const SizedBox(height: 23),
                  const Text(
                    'Welcome to AgriHire',
                    style: TextStyle(
                      color: Color(0xFF18251B),
                      fontSize: 28,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.75,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Your agricultural needs, just one tap away.',
                    style: TextStyle(
                      color: _secondaryText,
                      fontSize: 14,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Mobile Number',
                          style: TextStyle(
                            color: Color(0xFF29382D),
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 9),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(17),
                            border: Border.all(color: const Color(0xFFE4EAE0)),
                            boxShadow: [
                              BoxShadow(
                                color: _forestGreen.withValues(alpha: 0.045),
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
                                    color: _forestGreen,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 26,
                                color: const Color(0xFFE3E9DF),
                              ),
                              Expanded(
                                child: TextFormField(
                                  controller: _phoneController,
                                  keyboardType: TextInputType.phone,
                                  textInputAction: TextInputAction.done,
                                  enabled: !_isSendingCode,
                                  maxLength: 10,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(10),
                                  ],
                                  validator: _validateIndianMobileNumber,
                                  decoration: const InputDecoration(
                                    hintText: '10-digit mobile number',
                                    counterText: '',
                                    border: InputBorder.none,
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
                          const SizedBox(height: 12),
                          _LoginError(message: _errorMessage!),
                        ],
                        const SizedBox(height: 19),
                        SizedBox(
                          height: 54,
                          child: FilledButton(
                            onPressed: _isSendingCode ? null : _requestOtp,
                            style: FilledButton.styleFrom(
                              backgroundColor: _forestGreen,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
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
                                      Text(
                                        'Get OTP',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 19,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'By continuing, you agree to AgriHire’s Terms of Service '
                    'and Privacy Policy.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _secondaryText,
                      fontSize: 11,
                      height: 1.55,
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

  Widget _buildBrand() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _BrandLogo(),
        SizedBox(width: 10),
        Text(
          'AgriHire',
          style: TextStyle(
            color: _forestGreen,
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}

class _BrandLogo extends StatelessWidget {
  const _BrandLogo();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.asset(_logoAsset, width: 38, height: 38, fit: BoxFit.cover),
    );
  }
}

class _LoginHero extends StatelessWidget {
  const _LoginHero();

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 2.05,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              _logoAsset,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x0018251B), Color(0xA6245C35)],
                  stops: [0.35, 1],
                ),
              ),
            ),
            const Positioned(
              left: 15,
              bottom: 13,
              child: Row(
                children: [
                  Icon(Icons.eco_rounded, color: Colors.white, size: 17),
                  SizedBox(width: 7),
                  Text(
                    'Rooted in Kerala’s green heart',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginError extends StatelessWidget {
  const _LoginError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: const TextStyle(
        color: Color(0xFFB3261E),
        fontSize: 12,
        height: 1.4,
      ),
    );
  }
}
