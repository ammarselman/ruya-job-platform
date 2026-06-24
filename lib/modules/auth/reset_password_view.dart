import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'auth_controller.dart';

class ResetPasswordView extends StatefulWidget {
  const ResetPasswordView({super.key});

  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
  final c = Get.put(AuthController());
  bool _obscure1 = true;
  bool _obscure2 = true;

  String? _passValidator(String? v) {
    if (v == null || v.isEmpty) return 'كلمة المرور مطلوبة';
    if (v.length < 6) return 'الحد الأدنى 6 محارف';
    return null;
  }

  @override
  void initState() {
    super.initState();
    c.initResetArguments(); // يستلم email/code/(reset_token) من الخطوة 2
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: Colors.white.withOpacity(.35)),
    );

    final emailLabel = c.resetEmail ?? '—';

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0B6FA4), Color(0xFF5E35B1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 520),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.14),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Colors.white.withOpacity(.25)),
                ),
                child: Obx(
                  () => Form(
                    key: c.resetFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('إعادة تعيين كلمة المرور',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                )),
                        const SizedBox(height: 8),
                        Text(
                          'البريد: $emailLabel',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 16),

                        // كلمة المرور الجديدة
                        TextFormField(
                          controller: c.resetPasswordCtrl,
                          validator: _passValidator,
                          obscureText: _obscure1,
                          inputFormatters: [
                            FilteringTextInputFormatter.deny(RegExp(r'\s'))
                          ],
                          decoration: InputDecoration(
                            labelText: 'كلمة المرور الجديدة',
                            labelStyle: const TextStyle(color: Colors.white),
                            prefixIcon: const Icon(Icons.lock_outline,
                                color: Colors.white),
                            suffixIcon: IconButton(
                              onPressed: () =>
                                  setState(() => _obscure1 = !_obscure1),
                              icon: Icon(
                                  _obscure1
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  color: Colors.white),
                            ),
                            enabledBorder: border,
                            focusedBorder: border,
                            errorStyle:
                                const TextStyle(color: Colors.yellowAccent),
                            filled: true,
                            fillColor: Colors.white.withOpacity(.08),
                          ),
                          style: const TextStyle(color: Colors.white),
                        ),

                        const SizedBox(height: 12),

                        // تأكيد كلمة المرور
                        TextFormField(
                          controller: c.resetConfirmCtrl,
                          validator: _passValidator,
                          obscureText: _obscure2,
                          inputFormatters: [
                            FilteringTextInputFormatter.deny(RegExp(r'\s'))
                          ],
                          decoration: InputDecoration(
                            labelText: 'تأكيد كلمة المرور',
                            labelStyle: const TextStyle(color: Colors.white),
                            prefixIcon: const Icon(Icons.lock_outline,
                                color: Colors.white),
                            suffixIcon: IconButton(
                              onPressed: () =>
                                  setState(() => _obscure2 = !_obscure2),
                              icon: Icon(
                                  _obscure2
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  color: Colors.white),
                            ),
                            enabledBorder: border,
                            focusedBorder: border,
                            errorStyle:
                                const TextStyle(color: Colors.yellowAccent),
                            filled: true,
                            fillColor: Colors.white.withOpacity(.08),
                          ),
                          style: const TextStyle(color: Colors.white),
                        ),

                        const SizedBox(height: 18),

                        ElevatedButton(
                          onPressed:
                              c.loading.value ? null : c.submitResetPassword,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF0B6FA4),
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: c.loading.value
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2))
                              : const Text('تعيين كلمة المرور'),
                        ),

                        const SizedBox(height: 10),

                        TextButton(
                          onPressed: () => Get.offAllNamed('/verify-otp'),
                          child: const Text('رجوع لرمز التحقق',
                              style: TextStyle(color: Colors.white)),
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
    );
  }
}
