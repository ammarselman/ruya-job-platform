import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'auth_controller.dart';

class SignupGlassView extends StatefulWidget {
  const SignupGlassView({super.key});

  @override
  State<SignupGlassView> createState() => _SignupGlassViewState();
}

class _SignupGlassViewState extends State<SignupGlassView> {
  final c = Get.put(AuthController());
  bool _obscure1 = true;
  bool _obscure2 = true;

  String? _nameValidator(String? v) {
    if (v == null || v.trim().isEmpty) return 'الاسم مطلوب';
    if (v.trim().length < 2) return 'الاسم قصير جداً';
    return null;
  }

  String? _emailValidator(String? v) {
    if (v == null || v.trim().isEmpty) return 'البريد الإلكتروني مطلوب';
    final s = v.trim();
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s);
    if (!ok) return 'بريد غير صالح';
    return null;
  }

  String? _passValidator(String? v) {
    if (v == null || v.isEmpty) return 'كلمة المرور مطلوبة';
    if (v.length < 6) return 'الحد الأدنى 6 محارف';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: Colors.white.withOpacity(.35)),
    );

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
                    key: c.signupFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('إنشاء حساب',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                )),
                        const SizedBox(height: 16),

                        // Name
                        TextFormField(
                          controller: c.signupName,
                          validator: _nameValidator,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: 'الاسم الكامل',
                            labelStyle: const TextStyle(color: Colors.white),
                            prefixIcon: const Icon(Icons.person_outline,
                                color: Colors.white),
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

                        // Email
                        TextFormField(
                          controller: c.signupEmail,
                          validator: _emailValidator,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          inputFormatters: [
                            FilteringTextInputFormatter.deny(RegExp(r'\s'))
                          ],
                          decoration: InputDecoration(
                            labelText: 'البريد الإلكتروني',
                            labelStyle: const TextStyle(color: Colors.white),
                            prefixIcon: const Icon(Icons.email_outlined,
                                color: Colors.white),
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
                        // phone
                        TextFormField(
                          controller: c.singupnumber,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: 'رقم الهاتف',
                            labelStyle: const TextStyle(color: Colors.white),
                            prefixIcon:
                                const Icon(Icons.phone, color: Colors.white),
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

                        // Password
                        TextFormField(
                          controller: c.signupPassword,
                          validator: _passValidator,
                          obscureText: _obscure1,
                          textInputAction: TextInputAction.next,
                          inputFormatters: [
                            FilteringTextInputFormatter.deny(RegExp(r'\s'))
                          ],
                          decoration: InputDecoration(
                            labelText: 'كلمة المرور',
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

                        // Confirm
                        TextFormField(
                          controller: c.signupConfirm,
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
                        const SizedBox(height: 12),

                        // Role picker
                        InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'الدور',
                            labelStyle: const TextStyle(color: Colors.white),
                            enabledBorder: border,
                            focusedBorder: border,
                            filled: true,
                            fillColor: Colors.white.withOpacity(.08),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: Obx(() => DropdownButton<String>(
                                  value: c.signupRole.value,
                                  dropdownColor: const Color(0xFF2E2E4D),
                                  iconEnabledColor: Colors.white,
                                  items: const [
                                    DropdownMenuItem(
                                        value: 'user',
                                        child: Text('طالب/خريج',
                                            style: TextStyle(
                                                color: Colors.white))),
                                    DropdownMenuItem(
                                        value: 'employer',
                                        child: Text('صاحب عمل',
                                            style: TextStyle(
                                                color: Colors.white))),
                                  ],
                                  onChanged: (v) {
                                    if (v != null) c.signupRole.value = v;
                                  },
                                )),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Signup button
                        ElevatedButton(
                          onPressed: c.loading.value ? null : c.signup,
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
                              : const Text('إنشاء حساب'),
                        ),

                        const SizedBox(height: 10),

                        // رجوع إلى تسجيل الدخول
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('لديك حساب؟ ',
                                style: TextStyle(color: Colors.white70)),
                            TextButton(
                              onPressed: () => Get.back(),
                              child: const Text('تسجيل الدخول',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold)),
                            ),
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
    );
  }
}
