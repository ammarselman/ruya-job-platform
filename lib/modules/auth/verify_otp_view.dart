import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'auth_controller.dart';

class VerifyOtpView extends StatefulWidget {
  const VerifyOtpView({super.key});

  @override
  State<VerifyOtpView> createState() => _VerifyOtpViewState();
}

class _VerifyOtpViewState extends State<VerifyOtpView> {
  final c = Get.put(AuthController());

  String? _codeValidator(String? v) {
    if (v == null || v.trim().isEmpty) return 'أدخل الرمز';
    if (v.trim().length < 4) return 'الرمز غير مكتمل';
    return null;
  }

  @override
  void initState() {
    super.initState();
    c.initVerifyArguments(); // يستلم البريد من الخطوة السابقة
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: Colors.white.withOpacity(.35)),
    );

    final emailLabel = c.verifyEmail ?? '—';

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF5E35B1), Color(0xFF0B6FA4)],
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
                    key: c.verifyFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('تحقق من الرمز',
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
                          'أدخل رمز التحقق المرسل إلى:\n$emailLabel',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 16),

                        // حقل الرمز (أرقام فقط)
                        TextFormField(
                          controller: c.verifyCode,
                          validator: _codeValidator,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(
                                6), // إن كان الرمز 6 أرقام
                          ],
                          textAlign: TextAlign.center,
                          decoration: InputDecoration(
                            hintText: '••••••',
                            hintStyle: const TextStyle(
                                color: Colors.white54, letterSpacing: 4),
                            enabledBorder: border,
                            focusedBorder: border,
                            errorStyle:
                                const TextStyle(color: Colors.yellowAccent),
                            filled: true,
                            fillColor: Colors.white.withOpacity(.08),
                          ),
                          style: const TextStyle(
                              color: Colors.white,
                              letterSpacing: 4,
                              fontSize: 20),
                        ),

                        const SizedBox(height: 18),

                        ElevatedButton(
                          onPressed: c.loading.value ? null : c.verifyOtp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF5E35B1),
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
                              : const Text('تحقق'),
                        ),

                        const SizedBox(height: 10),

                        TextButton(
                          onPressed: () => Get.offAllNamed('/forgot'),
                          child: const Text('رجوع لتغيير البريد',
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
