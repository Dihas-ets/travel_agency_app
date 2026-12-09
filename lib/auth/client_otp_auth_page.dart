import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:fofanavoyage/auth/stockage_auth_local.dart';
import 'package:fofanavoyage/auth/widgets/connexion_widgets.dart';
import 'package:fofanavoyage/auth/widgets/inscription_widgets.dart';
import 'package:fofanavoyage/data/local/session_store.dart';
import 'package:fofanavoyage/models/user_model.dart';
import 'package:fofanavoyage/navigation.dart';
import 'package:fofanavoyage/services/auth_service.dart';

class ClientOtpAuthPage extends StatefulWidget {
  final bool isRegistration;

  const ClientOtpAuthPage({super.key, required this.isRegistration});

  @override
  State<ClientOtpAuthPage> createState() => _ClientOtpAuthPageState();
}

class _ClientOtpAuthPageState extends State<ClientOtpAuthPage> {
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _telephoneController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  String _numeroComplet = '';
  String? _challengeId;
  bool _isLoading = false;
  int _resendCountdown = 0;
  Timer? _resendTimer;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _nomController.dispose();
    _prenomController.dispose();
    _telephoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _requestCode() async {
    if (_isLoading) return;
    if (_numeroComplet.trim().isEmpty) {
      _showMessage('Veuillez saisir votre numéro WhatsApp.');
      return;
    }
    if (widget.isRegistration &&
        (_nomController.text.trim().isEmpty ||
            _prenomController.text.trim().isEmpty)) {
      _showMessage('Veuillez renseigner votre nom et votre prénom.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);
    final result = await AuthService().requestClientOtp(
      telephone: _numeroComplet,
      isRegistration: widget.isRegistration,
      nom: _nomController.text,
      prenom: _prenomController.text,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success'] != true) {
      final retryAfter = result['resend_after_seconds'];
      if (retryAfter is num && retryAfter > 0) {
        _startResendCountdown(retryAfter.toInt());
      }
      _showMessage(
        result['message']?.toString() ?? 'Impossible de demander le code.',
      );
      return;
    }

    final challengeId = result['challenge_id']?.toString();
    if (challengeId == null || challengeId.isEmpty) {
      _showMessage('Réponse incomplète du serveur. Réessayez.');
      return;
    }

    setState(() {
      _challengeId = challengeId;
      _codeController.clear();
    });
    final retryAfter = result['resend_after_seconds'];
    _startResendCountdown(retryAfter is num ? retryAfter.toInt() : 60);
    _showMessage(result['message']?.toString() ?? 'Code envoyé sur WhatsApp.');
  }

  Future<void> _verifyCode() async {
    if (_isLoading || _challengeId == null) return;
    if (_codeController.text.trim().length != 6) {
      _showMessage('Saisissez le code à 6 chiffres reçu sur WhatsApp.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);
    final result = await AuthService().verifyClientOtp(
      challengeId: _challengeId!,
      code: _codeController.text.trim(),
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success'] != true) {
      _showMessage(
        result['message']?.toString() ?? 'Vérification du code impossible.',
      );
      return;
    }

    final token = result['token']?.toString();
    final userData = result['user'];
    if (token == null || token.isEmpty || userData is! Map<String, dynamic>) {
      _showMessage('Réponse de connexion incomplète.');
      return;
    }

    final user = UserModel.fromJson(userData);
    try {
      await AuthLocalStore.saveToken(token);
      SessionStore.setCurrentUser(user);
      await AuthLocalStore.saveCurrentUser(user);
    } on Exception {
      if (mounted) {
        _showMessage(
          'Vérification réussie, mais la session n’a pas pu être enregistrée.',
        );
      }
      return;
    }
    if (mounted) Get.offAllNamed(Routes.HOME);
  }

  void _startResendCountdown(int seconds) {
    _resendTimer?.cancel();
    setState(() => _resendCountdown = seconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _resendCountdown <= 1) {
        timer.cancel();
        if (mounted) setState(() => _resendCountdown = 0);
        return;
      }
      setState(() => _resendCountdown--);
    });
  }

  void _changeNumber() {
    _resendTimer?.cancel();
    setState(() {
      _challengeId = null;
      _resendCountdown = 0;
      _codeController.clear();
    });
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF0B4F2A),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isRegistration
        ? 'Créer un compte client'
        : 'Connexion client';

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF8FBFF), Color(0xFFF1FAF4), Color(0xFFEAF7EF)],
            stops: [0.0, 0.58, 1.0],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                const LoginHeader(),
                const SizedBox(height: 30),
                Center(
                  child: Column(
                    children: [
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF0B4F2A),
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _challengeId == null
                            ? 'Recevez un code de vérification sur votre WhatsApp.'
                            : 'Saisissez le code envoyé au $_numeroComplet.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF5F6B86),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.07),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_challengeId == null) ...[
                        if (widget.isRegistration) ...[
                          RegisterTextField(
                            controller: _nomController,
                            label: 'Nom',
                            hint: 'Votre nom',
                          ),
                          const SizedBox(height: 16),
                          RegisterTextField(
                            controller: _prenomController,
                            label: 'Prénom',
                            hint: 'Votre prénom',
                          ),
                          const SizedBox(height: 16),
                        ],
                        const Text(
                          'Numéro WhatsApp',
                          style: TextStyle(
                            color: Color(0xFF0B4F2A),
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        PhoneLoginField(
                          controller: _telephoneController,
                          initialCountryCode: '+229',
                          onFullNumberChanged: (value) {
                            _numeroComplet = value;
                          },
                        ),
                        const SizedBox(height: 24),
                        LoginButton(
                          onPressed: _isLoading || _resendCountdown > 0
                              ? null
                              : _requestCode,
                          label: _isLoading
                              ? 'Envoi en cours...'
                              : _resendCountdown > 0
                              ? 'Réessayez dans ${_resendCountdown}s'
                              : 'Recevoir le code WhatsApp',
                          icon: Icons.sms_outlined,
                        ),
                      ] else ...[
                        TextField(
                          controller: _codeController,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF0B4F2A),
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 8,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Code de vérification',
                            hintText: '••••••',
                            counterText: '',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        LoginButton(
                          onPressed: _verifyCode,
                          label: _isLoading
                              ? 'Vérification...'
                              : widget.isRegistration
                              ? 'Vérifier et créer mon compte'
                              : 'Vérifier et me connecter',
                          icon: Icons.verified_user_outlined,
                        ),
                        const SizedBox(height: 12),
                        Center(
                          child: TextButton(
                            onPressed: _resendCountdown == 0 && !_isLoading
                                ? _requestCode
                                : null,
                            child: Text(
                              _resendCountdown == 0
                                  ? 'Renvoyer le code'
                                  : 'Renvoyer dans ${_resendCountdown}s',
                            ),
                          ),
                        ),
                        Center(
                          child: TextButton(
                            onPressed: _isLoading ? null : _changeNumber,
                            child: const Text('Modifier le numéro'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (widget.isRegistration)
                  Center(
                    child: TextButton(
                      onPressed: () => Get.off(
                        () => const ClientOtpAuthPage(isRegistration: false),
                      ),
                      child: const Text('Vous avez déjà un compte ? Connexion'),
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
