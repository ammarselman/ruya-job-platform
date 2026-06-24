import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/session/session_service.dart';
import '../../data/api/privacy_api.dart';
import 'package:url_launcher/url_launcher.dart';

class PrivacyController extends GetxController {
  final session = Get.find<SessionService>();
  final api = Get.find<PrivacyApi>();

  final items = <Map<String, dynamic>>[].obs;
  final loading = false.obs;
  final hasMore = true.obs;
  final page = 1.obs;
  final scroll = ScrollController();

  int? get userId {
    final raw = session.current.value?['id'];
    if (raw == null) return null;
    if (raw is int) return raw;
    return int.tryParse('$raw');
  }

  @override
  void onInit() {
    super.onInit();
    fetch(reset: true);
    scroll.addListener(_onScroll);
  }

  @override
  void onClose() {
    scroll.removeListener(_onScroll);
    scroll.dispose();
    super.onClose();
  }

  Future<void> fetch({bool reset = false}) async {
    if (userId == null) {
      Get.snackbar('تنبيه', 'الرجاء تسجيل الدخول',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (reset) {
      page.value = 1;
      hasMore.value = true;
      items.clear();
    }
    if (!hasMore.value || loading.value) return;

    loading.value = true;
    try {
      final res = await api.myRequests(userId: userId!, page: page.value);
      if (res['status'] == 200) {
        final List data = (res['data'] ?? res['requests'] ?? []) as List;
        items.addAll(data.cast<Map<String, dynamic>>());
        hasMore.value = data.length >= 10;
        if (hasMore.value) page.value += 1;
      } else {
        Get.snackbar(
            'تعذّر الجلب', (res['message'] ?? 'حاول لاحقاً').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      loading.value = false;
    }
  }

  void _onScroll() {
    if (!hasMore.value || loading.value) return;
    if (scroll.position.pixels >= scroll.position.maxScrollExtent - 200) {
      fetch();
    }
  }

  String statusLabel(dynamic v) {
    final s = (v ?? '').toString();
    switch (s) {
      case 'open':
        return 'قيد المعالجة';
      case 'approved':
        return 'مقبول';
      case 'denied':
        return 'مرفوض';
      case 'completed':
        return 'مكتمل';
      default:
        return s.isEmpty ? 'غير محدد' : s;
    }
  }

  Color statusColor(dynamic v) {
    final s = (v ?? '').toString();
    switch (s) {
      case 'open':
        return Colors.amber;
      case 'approved':
        return Colors.blue;
      case 'denied':
        return Colors.red;
      case 'completed':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Future<void> requestExport() async {
    if (userId == null) return;
    final noteCtrl = TextEditingController();
    final ok = await Get.dialog<bool>(
          AlertDialog(
            title: const Text('طلب تنزيل البيانات'),
            content: TextField(
              controller: noteCtrl,
              decoration: const InputDecoration(
                labelText: 'ملاحظة (اختياري: نطاق البيانات أو هدفها)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            actions: [
              TextButton(
                  onPressed: () => Get.back(result: false),
                  child: const Text('إلغاء')),
              ElevatedButton(
                  onPressed: () => Get.back(result: true),
                  child: const Text('إرسال')),
            ],
          ),
        ) ??
        false;

    if (!ok) return;
    try {
      final res = await api.createRequest(
          userId: userId!, type: 'export', note: noteCtrl.text.trim());
      if (res['status'] == 201 || res['status'] == 200) {
        Get.snackbar('تم', 'تم إرسال طلب التصدير',
            snackPosition: SnackPosition.BOTTOM);
        fetch(reset: true);
      } else {
        Get.snackbar('فشل', (res['message'] ?? 'حاول لاحقاً').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> requestDelete() async {
    if (userId == null) return;

    final ok1 = await Get.dialog<bool>(
          AlertDialog(
            title: const Text('طلب حذف الحساب'),
            content: const Text(
                'هذا الإجراء قد يكون نهائيًا ويزيل بياناتك وتطبيقاتك. هل أنت متأكد؟'),
            actions: [
              TextButton(
                  onPressed: () => Get.back(result: false),
                  child: const Text('إلغاء')),
              ElevatedButton(
                  onPressed: () => Get.back(result: true),
                  child: const Text('متابعة')),
            ],
          ),
        ) ??
        false;
    if (!ok1) return;

    final noteCtrl = TextEditingController();
    final ok2 = await Get.dialog<bool>(
          AlertDialog(
            title: const Text('تأكيد نهائي'),
            content: TextField(
              controller: noteCtrl,
              decoration: const InputDecoration(
                labelText: 'سبب الحذف (اختياري)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            actions: [
              TextButton(
                  onPressed: () => Get.back(result: false),
                  child: const Text('تراجع')),
              ElevatedButton(
                  onPressed: () => Get.back(result: true),
                  child: const Text('تأكيد الحذف')),
            ],
          ),
        ) ??
        false;

    if (!ok2) return;

    try {
      final res = await api.createRequest(
          userId: userId!, type: 'delete', note: noteCtrl.text.trim());
      if (res['status'] == 201 || res['status'] == 200) {
        Get.snackbar('تم', 'تم إرسال طلب الحذف',
            snackPosition: SnackPosition.BOTTOM);
        fetch(reset: true);
      } else {
        Get.snackbar('فشل', (res['message'] ?? 'حاول لاحقاً').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> downloadIfReady(Map<String, dynamic> item) async {
    // متاح فقط إذا type=export وstatus=approved|completed
    final type = (item['type'] ?? '').toString();
    final status = (item['status'] ?? '').toString();
    if (type != 'export') {
      Get.snackbar('تنبيه', 'زر التحميل متاح لطلبات التصدير فقط',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (status != 'approved' && status != 'completed') {
      Get.snackbar('غير جاهز', 'لم تتم الموافقة بعد على التصدير',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    final id = int.tryParse('${item['id']}') ?? 0;
    if (id == 0) return;
    final url = api.exportDownloadUrl(id);
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar('تعذّر الفتح', 'رابط غير صالح',
          snackPosition: SnackPosition.BOTTOM);
    }
  }
}
