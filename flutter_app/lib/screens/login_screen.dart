import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/loading_overlay.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  bool _otpSent = false;
  String _verificationId = '';

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _sendOtp() {
    final phone = _phoneController.text.trim();
    if (phone.length < 10) {
      AppHelpers.showSnack(context, 'Enter a valid 10-digit phone number', isError: true);
      return;
    }

    final fullPhone = '+91$phone'; // Assuming India

    context.read<AuthProvider>().startPhoneAuth(
      fullPhone,
      onCodeSent: (verId) {
        setState(() {
          _otpSent = true;
          _verificationId = verId;
        });
        AppHelpers.showSnack(context, 'OTP Sent!');
      },
      onError: (msg) {
        AppHelpers.showSnack(context, msg, isError: true);
      },
    );
  }

  void _verifyOtp() {
    final otp = _otpController.text.trim();
    if (otp.length != 6) {
      AppHelpers.showSnack(context, 'Enter 6-digit OTP', isError: true);
      return;
    }

    context.read<AuthProvider>().verifyOtp(otp).catchError((e) {
      AppHelpers.showSnack(context, e.toString(), isError: true);
    });
  }

  void _skipLogin() {
    context.read<AuthProvider>().signInAnonymously().catchError((e) {
      AppHelpers.showSnack(context, e.toString(), isError: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final lang = context.watch<LanguageProvider>();

    return Scaffold(
      backgroundColor: AppConstants.backgroundLight,
      body: LoadingOverlay(
        isLoading: auth.state == AuthState.loading,
        message: lang.str('please_wait'),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.paddingLG),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.eco,
                  size: 80,
                  color: AppConstants.primaryGreen,
                ),
                const SizedBox(height: 16),
                Text(
                  lang.str('app_name'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: AppConstants.fontXL,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  lang.str('app_tagline'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: AppConstants.fontMD,
                    color: AppConstants.textGrey,
                  ),
                ),
                const SizedBox(height: 48),

                if (!_otpSent) ...[
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    decoration: AppHelpers.inputDecoration('Phone Number', icon: Icons.phone)
                        .copyWith(prefixText: '+91 '),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _sendOtp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.primaryGreen,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Send OTP', style: TextStyle(fontSize: 18, color: Colors.white)),
                  ),
                ] else ...[
                  TextField(
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    decoration: AppHelpers.inputDecoration('Enter OTP', icon: Icons.message),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _verifyOtp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.primaryGreen,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Verify & Login', style: TextStyle(fontSize: 18, color: Colors.white)),
                  ),
                ],

                const SizedBox(height: 24),
                TextButton(
                  onPressed: _skipLogin,
                  child: const Text(
                    'Skip for now (Guest)',
                    style: TextStyle(color: AppConstants.textGrey, fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
