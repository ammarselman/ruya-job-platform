// lib/modules/auth/login_glass_view.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'auth_controller.dart';

class LoginGlassView extends StatefulWidget {
  const LoginGlassView({super.key});

  @override
  State<LoginGlassView> createState() => _LoginGlassViewState();
}

class _LoginGlassViewState extends State<LoginGlassView> {
  final c = Get.put(AuthController());
  final focusPass = FocusNode();

  @override
  void dispose() {
    focusPass.dispose();
    super.dispose();
  }

  String? emailValidator(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required';
    final s = v.trim();
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s);
    if (!ok) return 'Enter a valid email';
    return null;
  }

  String? passValidator(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    if (v.length < 6) return 'Minimum 6 characters';
    return null;
  }

  Future<void> onLogin() async {
    final valid = c.loginFormKey.currentState?.validate() ?? false;
    if (!valid) {
      Get.snackbar('Validation', 'Please fix the highlighted fields',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    await c.login();
  }

  @override
  Widget build(BuildContext context) {
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: Colors.white.withOpacity(.35)),
    );

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color.fromARGB(255, 109, 118, 122), Color(0xFF5E35B1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: Text(
                    "مرحباً بعودتك",
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.center,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.18),
                          borderRadius: BorderRadius.circular(22),
                          border:
                              Border.all(color: Colors.white.withOpacity(.25)),
                        ),
                        child: Obx(
                          () => Form(
                            key: c.loginFormKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text(
                                  "سجل دخولك للمتابعة",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.white70),
                                ),
                                const SizedBox(height: 16),

                                // Email
                                TextFormField(
                                  controller: c.loginEmail,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  onFieldSubmitted: (_) =>
                                      FocusScope.of(context)
                                          .requestFocus(focusPass),
                                  validator: emailValidator,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.deny(
                                        RegExp(r'\s')),
                                  ],
                                  decoration: InputDecoration(
                                    labelText: 'البريد الالكتروني',
                                    labelStyle:
                                        const TextStyle(color: Colors.white),
                                    prefixIcon: const Icon(Icons.email_outlined,
                                        color: Colors.white),
                                    enabledBorder: inputBorder,
                                    focusedBorder: inputBorder,
                                    errorStyle: const TextStyle(
                                        color: Colors.yellowAccent),
                                    filled: true,
                                    fillColor: Colors.white.withOpacity(.08),
                                  ),
                                  style: const TextStyle(color: Colors.white),
                                ),

                                const SizedBox(height: 12),

                                // Password
                                _PasswordField(
                                  controller: c.loginPassword,
                                  validator: passValidator,
                                  focusNode: focusPass,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.deny(
                                        RegExp(r'\s')),
                                  ],
                                ),

                                const SizedBox(height: 18),

                                // Login button
                                ElevatedButton(
                                  onPressed: c.loading.value ? null : onLogin,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: const Color(0xFF0B6FA4),
                                    minimumSize: const Size.fromHeight(48),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: c.loading.value
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2),
                                        )
                                      : const Text('تسحيل الدخول'),
                                ),

                                const SizedBox(height: 10),

                                // Signup
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    TextButton(
                                      onPressed: () => Get.toNamed('/signup'),
                                      child: const Text('سجل الان',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          )),
                                    ),
                                    const Text('لا تملك حساب؟ ',
                                        style:
                                            TextStyle(color: Colors.white70)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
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

class _PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatters;
  const _PasswordField({
    required this.controller,
    this.validator,
    this.focusNode,
    this.inputFormatters,
  });

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: Colors.white.withOpacity(.35)),
    );

    return TextFormField(
      focusNode: widget.focusNode,
      controller: widget.controller,
      obscureText: _obscure,
      validator: widget.validator,
      inputFormatters: widget.inputFormatters,
      decoration: InputDecoration(
        labelText: 'كلمة السر',
        labelStyle: const TextStyle(color: Colors.white),
        prefixIcon: const Icon(Icons.lock_outline, color: Colors.white),
        suffixIcon: IconButton(
          onPressed: () => setState(() => _obscure = !_obscure),
          icon: Icon(
            _obscure ? Icons.visibility : Icons.visibility_off,
            color: Colors.white,
          ),
        ),
        enabledBorder: border,
        focusedBorder: border,
        errorStyle: const TextStyle(color: Colors.yellowAccent),
        filled: true,
        fillColor: Colors.white.withOpacity(.08),
      ),
      style: const TextStyle(color: Colors.white),
    );
  }
}
