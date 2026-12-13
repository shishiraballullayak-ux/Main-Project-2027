import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'customer_auth_service.dart';

const _forestGreen = Color(0xFF245C35);
const _secondaryText = Color(0xFF788579);
const _pageBackground = Color(0xFFF7F9F4);

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({
    required this.phoneNumber,
    required this.verificationId,
    required this.authService,
    this.resendToken,
    super.key,
  });

  final String phoneNumber;
  final String verificationId;
  final int? resendToken;
  final CustomerAuthService authService;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _codeController = TextEditingController();
  late String _verificationId;
  int? _resendToken;
  int _secondsRemaining = 60;
  Timer? _countdown;
  bool _isVerifying = false;
  bool _isSendingAgain = false;
  String? _errorMessage;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _verificationId = widget.verificationId;
    _resendToken = widget.resendToken;
    _startCountdown();
  }

  @override
  void dispose() {
    _countdown?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _countdown?.cancel();
    setState(() => _secondsRemaining = 60);
    _countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
      } else {
        setState(() => _secondsRemaining -= 1);
      }
    });
  }

  Future<void> _verifyCode() async {
    final code = _codeController.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      setState(() => _errorMessage = 'Enter the six-digit code from your SMS.');
      return;
    }
    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    try {
      await widget.authService.verifySmsCode(
        verificationId: _verificationId,
        smsCode: code,
      );
      if (mounted) _returnToAuthenticatedRoot();
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = _verificationError(error);
        _isVerifying = false;
      });
    }
  }

  Future<void> _resendCode() async {
    setState(() {
      _isSendingAgain = true;
      _errorMessage = null;
      _statusMessage = null;
    });
    await widget.authService.sendPhoneVerification(
      phoneNumber: widget.phoneNumber,
      forceResendingToken: _resendToken,
      onCodeSent: (verificationId, resendToken) {
        if (!mounted) return;
        setState(() {
          _verificationId = verificationId;
          _resendToken = resendToken;
          _isSendingAgain = false;
          _statusMessage = 'A new code has been sent.';
        });
        _startCountdown();
      },
      onVerificationCompleted: _returnToAuthenticatedRoot,
      onVerificationFailed: (message) {
        if (!mounted) return;
        setState(() {
          _isSendingAgain = false;
          _errorMessage = message;
        });
      },
      onAutoRetrievalTimeout: (verificationId) {
        if (!mounted) return;
        setState(() => _verificationId = verificationId);
      },
    );
  }

  void _returnToAuthenticatedRoot() {
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  String _verificationError(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-verification-code':
        return 'That code is not valid. Check it and try again.';
      case 'session-expired':
      case 'invalid-verification-id':
        return 'This code has expired. Request a new code to continue.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a while and try again.';
      default:
        return 'We could not verify the code. Please try again.';
    }
  }

  String get _maskedPhoneNumber {
    final digits = widget.phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 4) return widget.phoneNumber;
    return '+91 •••••• ${digits.substring(digits.length - 4)}';
  }

  String get _countdownLabel {
    final minutes = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBackground,
      appBar: AppBar(
        backgroundColor: _pageBackground,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          tooltip: 'Change mobile number',
          icon: const Icon(Icons.arrow_back_rounded),
          color: _forestGreen,
        ),
        title: const Text('Verify number'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 30),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7EEDF),
                      borderRadius: BorderRadius.circular(21),
                    ),
                    child: const Icon(
                      Icons.sms_outlined,
                      color: _forestGreen,
                      size: 31,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Verify Your Number',
                    style: TextStyle(
                      color: Color(0xFF18251B),
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.7,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Enter the six-digit code we sent to',
                    style: TextStyle(
                      color: _secondaryText,
                      fontSize: 14,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _maskedPhoneNumber,
                    style: const TextStyle(
                      color: _forestGreen,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 25),
                  TextField(
                    controller: _codeController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    textAlign: TextAlign.center,
                    maxLength: 6,
                    autofocus: true,
                    enabled: !_isVerifying,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    style: const TextStyle(
                      color: _forestGreen,
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 12,
                    ),
                    decoration: InputDecoration(
                      hintText: '• • • • • •',
                      counterText: '',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 19),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(17),
                        borderSide: const BorderSide(color: Color(0xFFE4EAE0)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(17),
                        borderSide: const BorderSide(color: Color(0xFFE4EAE0)),
                      ),
                    ),
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: Color(0xFFB3261E),
                        fontSize: 12,
                      ),
                    ),
                  ],
                  if (_statusMessage != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _statusMessage!,
                      style: const TextStyle(color: _forestGreen, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 54,
                    child: FilledButton(
                      onPressed: _isVerifying ? null : _verifyCode,
                      style: FilledButton.styleFrom(
                        backgroundColor: _forestGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _isVerifying
                          ? const SizedBox(
                              width: 21,
                              height: 21,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Verify and continue',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 19),
                  Center(
                    child: _isSendingAgain
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: _forestGreen,
                            ),
                          )
                        : _secondsRemaining > 0
                        ? Text(
                            'Resend code in $_countdownLabel',
                            style: const TextStyle(
                              color: _secondaryText,
                              fontSize: 13,
                            ),
                          )
                        : TextButton(
                            onPressed: _resendCode,
                            child: const Text('Resend code'),
                          ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: const Text('Change mobile number'),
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
