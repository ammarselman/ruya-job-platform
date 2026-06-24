import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/session/session_service.dart';
import '../../data/api/profile_api.dart';

class ProfileController extends GetxController {
  final session = Get.find<SessionService>();
  final api = Get.find<ProfileApi>();

  // نموذج وتحقّق
  final formKey = GlobalKey<FormState>();
  // حالة توليد CV + رابط التنزيل الناتج
  final generating = false.obs;
  final generatedCvUrl = RxnString(); // إن رجّع الباك رابطًا مخصّصًا

  // حقول
  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();

  // مهارات كـ Chips
  final skillInput = TextEditingController();
  final skills = <String>[].obs;

  // تعليم بسيط (حقل واحد اختياري؛ يمكن توسيعه لاحقًا إلى قائمة)
  final education = TextEditingController();

  // رابط CV الحالي
  final cvUrl = RxnString();

  // حالات
  final loading = false.obs;
  final saving = false.obs;
  final uploading = false.obs;

  @override
  void onInit() {
    super.onInit();

    fetch();
  }

  @override
  void onClose() {
    name.dispose();
    email.dispose();
    phone.dispose();
    skillInput.dispose();
    education.dispose();
    super.onClose();
  }

  // احصل على userId من الجلسة
  int? get _userId {
    final cur = session.current.value;
    if (cur == null) return null;
    return cur['id'] is int ? cur['id'] as int : int.tryParse('${cur['id']}');
  }

  Future<void> generateCv() async {
    final uid = _userId;
    if (uid == null) {
      Get.snackbar('تنبيه', 'لا يوجد مستخدم مسجّل حالياً',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    generating.value = true;
    try {
      // استدعِ API التوليد
      final res = await api.generateCv(uid); // سنضيفها في ProfileApi بالأسفل
      final ok = (res['status'] == 200 || res['status'] == 201);

      // إذا الباك يرجّع رابطًا مباشرة
      final urlFromApi = (res['url'] ?? res['download_url'] ?? '').toString();

      // لو ما رجّع رابط، بنبني رابط التنزيل القياسي:
      // cv/{userId}/download
      final fallbackUrl = api.buildDownloadUrl(uid);

      generatedCvUrl.value = urlFromApi.isNotEmpty ? urlFromApi : fallbackUrl;

      if (ok) {
        Get.snackbar('تم', 'تم توليد السيرة الذاتية',
            snackPosition: SnackPosition.BOTTOM);
      } else {
        Get.snackbar('فشل', (res['message'] ?? 'تعذّر التوليد').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      generating.value = false;
    }
  }

  Future<void> downloadGeneratedCv() async {
    final uid = _userId;
    if (uid == null) {
      Get.snackbar('تنبيه', 'لا يوجد مستخدم مسجّل حالياً',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    // إن كان عندنا رابط من عملية التوليد استعمله، وإلا ابني رابط التنزيل الافتراضي
    final url = generatedCvUrl.value.toString();
    final uri = Uri.tryParse(url);
    await launchUrl(uri!, mode: LaunchMode.externalApplication);
  }

  Future<void> fetch() async {
    loading.value = true;
    try {
      final res = await api.getProfile();
      debugPrint(res.toString());
      if (res['status'] == 200) {
        final m =
            (res['data'] ?? res['profile'] ?? res) as Map<String, dynamic>;

        name.text = (m['name'] ?? name.text).toString();
        email.text = (m['email'] ?? email.text).toString();
        phone.text = (m['phone'] ?? phone.text).toString();
        education.text = (m['education'] ?? '').toString();

        // --- skills: قد تأتي List أو String JSON أو حتى نص مفصول بفواصل ---
        final rawSkills = m['skills'];
        final parsedSkills = _parseSkills(rawSkills);
        skills.assignAll(parsedSkills);

        final url = (m['cv_url'] ?? m['cv'] ?? '').toString();
        cvUrl.value = url.isEmpty ? null : url;
      } else {
        Get.snackbar('تنبيه', (res['message'] ?? 'تعذّر جلب الملف').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      loading.value = false;
    }
  }

  /// يحول أي تمثيل للمهارات إلى List<String>
  List<String> _parseSkills(dynamic raw) {
    try {
      if (raw == null) return const [];
      // إذا هي List بالفعل
      if (raw is List) {
        return raw.map((e) => '$e').where((s) => s.trim().isNotEmpty).toList();
      }
      // إذا هي String JSON (مثل: ["a","b"])
      if (raw is String) {
        final t = raw.trim();
        if (t.isEmpty) return const [];
        // جرّب JSON decode
        final decoded = jsonDecode(t);
        if (decoded is List) {
          return decoded
              .map((e) => '$e')
              .where((s) => s.trim().isNotEmpty)
              .toList();
        }
        // fallback: لو كانت مفصولة بفواصل "a,b,c"
        if (t.contains(',')) {
          return t
              .split(',')
              .map((e) => e.trim())
              .where((s) => s.isNotEmpty)
              .toList();
        }
        return [t]; // كلمة واحدة
      }
    } catch (_) {
      // fallback آمن
      final s = '$raw';
      if (s.contains(',')) {
        return s
            .split(',')
            .map((e) => e.trim())
            .where((x) => x.isNotEmpty)
            .toList();
      }
      if (s.trim().isNotEmpty) return [s.trim()];
    }
    return const [];
  }

  void addSkillFromInput() {
    final s = skillInput.text.trim();
    if (s.isEmpty) return;
    if (!skills.contains(s)) skills.add(s);
    skillInput.clear();
  }

  void removeSkill(String s) => skills.remove(s);

  Future<void> pickAndUploadCv() async {
    try {
      uploading.value = true;
      final res = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true, // نستخدم المسار
      );
      if (res == null || res.files.isEmpty) return;
      final path = res.files.first.path;
      if (path == null) {
        Get.snackbar('تنبيه', 'تعذّر الوصول للمسار',
            snackPosition: SnackPosition.BOTTOM);
        return;
      }
      final up = await api.uploadCvPdf(path);
      if (up['status'] == 200 || up['status'] == 201) {
        final u = (up['data'] ?? up) as Map<String, dynamic>;
        final url = (u['cv_url'] ?? u['url'] ?? '').toString();
        if (url.isNotEmpty) {
          cvUrl.value = url;
          Get.snackbar('تم', 'تم رفع السيرة الذاتية',
              snackPosition: SnackPosition.BOTTOM);
        } else {
          Get.snackbar('تنبيه', 'تم الرفع لكن الرابط غير متاح',
              snackPosition: SnackPosition.BOTTOM);
        }
      } else {
        Get.snackbar('فشل الرفع', (up['message'] ?? 'حاول لاحقاً').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      uploading.value = false;
    }
  }

  Future<void> save() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    saving.value = true;
    try {
      final body = {
        'name': name.text.trim(),
        'email': email.text.trim(), // إن كان الباك يسمح بتعديل البريد
        'phone': phone.text.trim(),
        'education': education.text.trim(),
        'skills': jsonEncode(skills.toList()),
        if (cvUrl.value != null) 'cv_url': cvUrl.value!,
      };
      final res = await api.updateProfile(body);
      if (res['status'] == 200) {
        Get.snackbar('تم', 'تم حفظ التغييرات',
            snackPosition: SnackPosition.BOTTOM);
        // حدّث الجلسة المحلية بالاسم/البريد/الهاتف فقط (اختياري):
        final cur = (session.current.value ?? {})
          ..addAll({
            'name': body['name'],
            'email': body['email'],
            'phone': body['phone'],
          });
        await session.setCurrent(Map<String, dynamic>.from(cur));
      } else {
        Get.snackbar(
            'فشل الحفظ', (res['message'] ?? 'تحقق من البيانات').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      saving.value = false;
    }
  }
}
