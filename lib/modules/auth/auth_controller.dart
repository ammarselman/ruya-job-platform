import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/session/session_service.dart';
import '../../data/api/auth_api.dart';

class AuthController extends GetxController {
  // ===== Login =====
  final loginFormKey = GlobalKey<FormState>();
  final loginEmail = TextEditingController();
  final loginPassword = TextEditingController();
  final loading = false.obs;

  // ===== Signup =====
  final signupFormKey = GlobalKey<FormState>();
  final signupName = TextEditingController();
  final signupEmail = TextEditingController();
  final singupnumber = TextEditingController();
  final signupPassword = TextEditingController();
  final signupConfirm = TextEditingController();
  final signupRole = 'user'.obs; // student | employer
  // ===== Forgot Password Step 1 =====
  final forgotFormKey = GlobalKey<FormState>();
  final forgotEmail = TextEditingController();
  // ===== Forgot Password Step 2 (Verify OTP) =====
  final verifyFormKey = GlobalKey<FormState>();
  final verifyCode = TextEditingController();
  String? verifyEmail; // سنستلمها من arguments
  String? resetToken; // لو الباك يرجع reset_token
  // ===== Forgot Password Step 3 (Reset Password) =====
  final resetFormKey = GlobalKey<FormState>();
  final resetPasswordCtrl = TextEditingController();
  final resetConfirmCtrl = TextEditingController();
  String? resetEmail;
  String? resetCode;
  String? resetTokenArg; // اختياري

  late final AuthApi _auth;
  late final SessionService _session;

  @override
  void onInit() {
    super.onInit();
    _auth = Get.find<AuthApi>();
    _session = Get.find<SessionService>();
  }

  // LOGIN
  Future<void> login() async {
    if (!(loginFormKey.currentState?.validate() ?? false)) return;
    loading.value = true;
    // Get.offAllNamed('/admin');
    try {
      final res = await _auth.login(
        email: loginEmail.text,
        password: loginPassword.text,
      );
      print(res);
      if (res['status'] == 200) {
        final data = res['data'] ?? res;
        final user = (data['user'] ?? data) as Map<String, dynamic>;
        await _session.setCurrent(user);
        print(user);
        final role = (user['role'] ?? 'user').toString();
        switch (role) {
          case 'admin':
            Get.offAllNamed('/admin'); // لوحة الإدارة
            break;
          case 'employer':
            Get.offAllNamed('/employer'); // لوحة صاحب العمل
            break;
          default:
            Get.offAllNamed('/home'); // واجهات المستخدم
        }
      } else {
        Get.snackbar(
            'فشل الدخول', (res['message'] ?? 'تحقق من البيانات').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      loading.value = false;
    }
  }

  // SIGNUP
  Future<void> signup() async {
    if (!(signupFormKey.currentState?.validate() ?? false)) return;
    if (signupPassword.text != signupConfirm.text) {
      Get.snackbar('تنبيه', 'كلمتا المرور غير متطابقتين',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    loading.value = true;
    try {
      final res = await _auth.signup(
        name: signupName.text,
        email: signupEmail.text,
        phone: singupnumber.text,
        password: signupPassword.text,
        role: signupRole.value,
      );
      print(res);
      if (res['status'] == 201 || res['status'] == 200) {
        final data = res['data'] ?? res;
        final user = (data['user'] ?? data) as Map<String, dynamic>;
        await _session.setCurrent(user); // دخول تلقائي بعد التسجيل
        Get.toNamed(
            '/login-glass'); // أو Get.offAllNamed('/login-glass') لو تحب يرجع للدخول
      } else {
        Get.snackbar(
            'فشل التسجيل', (res['message'] ?? 'تحقق من البيانات').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      loading.value = false;
    }
  }

  //=========forget password==============
  Future<void> sendOtp() async {
    if (!(forgotFormKey.currentState?.validate() ?? false)) return;
    loading.value = true;
    try {
      final res = await _auth.forgotPassword(email: forgotEmail.text);
      if (res['status'] == 200) {
        Get.snackbar('تم', 'تم إرسال رمز التحقق إلى بريدك',
            snackPosition: SnackPosition.BOTTOM);
        // ننتقل للخطوة 2 لاحقًا (شاشة التحقق) ونمرر البريد:
        Get.toNamed('/verify-otp',
            arguments: {'email': forgotEmail.text.trim()});
      } else {
        Get.snackbar(
            'تعذّر الإرسال', (res['message'] ?? 'تحقق من البريد').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      loading.value = false;
    }
  }

  void initVerifyArguments() {
    // استدعها في شاشة التحقق داخل initState لاستلام البريد
    final args = Get.arguments;
    if (args is Map && args['email'] != null) {
      verifyEmail = args['email'].toString();
    }
  }

  Future<void> verifyOtp() async {
    if (verifyEmail == null) {
      Get.snackbar('خطأ', 'البريد مفقود. ارجع خطوة وأعد المحاولة.',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (!(verifyFormKey.currentState?.validate() ?? false)) return;

    loading.value = true;
    try {
      final res =
          await _auth.verifyOtp(email: verifyEmail!, code: verifyCode.text);
      if (res['status'] == 200) {
        // إن كان هناك reset_token من الباك:
        final data = res['data'];
        if (data is Map && data['reset_token'] != null) {
          resetToken = data['reset_token'].toString();
        }
        // الانتقال للخطوة 3: إعادة تعيين كلمة المرور
        Get.toNamed('/reset-password', arguments: {
          'email': verifyEmail!,
          'code': verifyCode.text.trim(),
          if (resetToken != null) 'reset_token': resetToken,
        });
      } else {
        Get.snackbar(
            'رمز غير صالح', (res['message'] ?? 'تحقق من الرمز').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      loading.value = false;
    }
  }

  void initResetArguments() {
    // استدعها في شاشة إعادة التعيين داخل initState
    final args = Get.arguments;
    if (args is Map) {
      resetEmail = args['email']?.toString();
      resetCode = args['code']?.toString();
      if (args['reset_token'] != null) {
        resetTokenArg = args['reset_token'].toString();
      }
    }
  }

  Future<void> submitResetPassword() async {
    if (resetEmail == null || resetCode == null) {
      Get.snackbar('خطأ', 'البيانات ناقصة. ارجع خطوة وأعد المحاولة.',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (!(resetFormKey.currentState?.validate() ?? false)) return;
    if (resetPasswordCtrl.text != resetConfirmCtrl.text) {
      Get.snackbar('تنبيه', 'كلمتا المرور غير متطابقتين',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    loading.value = true;
    try {
      final res = await _auth.resetPassword(
        email: resetEmail!,
        code: resetCode!,
        newPassword: resetPasswordCtrl.text,
        resetToken: resetTokenArg,
      );
      if (res['status'] == 200 || res['status'] == 204) {
        Get.snackbar('تم', 'تمت إعادة تعيين كلمة المرور بنجاح',
            snackPosition: SnackPosition.BOTTOM);
        // نعيده إلى شاشة الدخول
        Get.back();
      } else {
        Get.snackbar(
            'تعذّر التعيين', (res['message'] ?? 'تحقق من البيانات').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      loading.value = false;
    }
  }

  @override
  void onClose() {
    loginEmail.dispose();
    loginPassword.dispose();
    signupName.dispose();
    signupEmail.dispose();
    signupPassword.dispose();
    signupConfirm.dispose();
    resetPasswordCtrl.dispose();
    resetConfirmCtrl.dispose();
    super.onClose();
  }
}
