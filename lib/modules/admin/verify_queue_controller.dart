import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/session/session_service.dart';
import '../../data/api/admin_api.dart';

class VerifyQueueController extends GetxController {
  final admin = Get.find<AdminApi>();
  final session = Get.find<SessionService>();

  bool get isAdmin =>
      (session.current.value?['role']?.toString() ?? '') == 'admin';

  final items = <Map<String, dynamic>>[].obs;
  final loading = false.obs;
  final refreshing = false.obs;
  final hasMore = true.obs;
  final page = 1.obs;

  final q = TextEditingController();
  final scroll = ScrollController();

  @override
  void onInit() {
    super.onInit();
    if (!isAdmin) {
      Get.snackbar('تنبيه', 'هذه الشاشة للمشرفين فقط',
          snackPosition: SnackPosition.BOTTOM);
      Future.microtask(() => Get.back());
      return;
    }
    fetch(reset: true);
    scroll.addListener(_onScroll);
  }

  @override
  void onClose() {
    scroll.removeListener(_onScroll);
    scroll.dispose();
    q.dispose();
    super.onClose();
  }

  Future<void> fetch({bool reset = false}) async {
    if (reset) {
      page.value = 1;
      hasMore.value = true;
      items.clear();
    }
    if (!hasMore.value || loading.value) return;

    loading.value = true;
    try {
      final res = await admin.queue(page: page.value, q: q.text.trim());
      if (res['status'] == 200) {
        final List data = (res['data'] ?? res['jobs'] ?? []) as List;
        items.addAll(data.cast<Map<String, dynamic>>());
        final meta = res['meta'];
        if (meta is Map && meta.containsKey('hasMore')) {
          hasMore.value = meta['hasMore'] == true;
        } else {
          hasMore.value = data.length >= 10;
        }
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
      refreshing.value = false;
    }
  }

  Future<void> refreshList() async {
    refreshing.value = true;
    await fetch(reset: true);
  }

  void _onScroll() {
    if (!hasMore.value || loading.value) return;
    if (scroll.position.pixels >= scroll.position.maxScrollExtent - 200) {
      fetch();
    }
  }

  Future<void> openPreview(Map<String, dynamic> item) async {
    final id = int.tryParse('${item['id']}') ?? 0;
    if (id == 0) return;

    try {
      final res = await admin.jobById(id);
      if (res['status'] == 200) {
        final m = (res['data'] ?? res['job'] ?? res) as Map<String, dynamic>;
        _showJobDialog(m);
      } else {
        Get.snackbar(
            'تعذّر الجلب', (res['message'] ?? 'حاول لاحقاً').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  void _showJobDialog(Map<String, dynamic> m) {
    final title = (m['title'] ?? '').toString();
    final company = (m['company'] ?? m['employer_name'] ?? '').toString();
    final location = (m['location'] ?? '').toString();
    final desc = (m['description'] ?? '').toString();
    final type = (m['type'] ?? '').toString();
    final remote = m['remote'] == 1 || m['remote'] == true;
    final paid = m['paid'] == 1 || m['paid'] == true;

    Get.dialog(
      AlertDialog(
        title: Text(title.isEmpty ? '—' : title),
        content: SizedBox(
          width: 520,
          child: ListView(
            shrinkWrap: true,
            children: [
              if (company.isNotEmpty) Text('الجهة: $company'),
              if (location.isNotEmpty) Text('الموقع: $location'),
              if (type.isNotEmpty) Text('النوع: $type'),
              Wrap(
                spacing: 6,
                children: [
                  if (remote) const Chip(label: Text('عن بُعد')),
                  if (paid) const Chip(label: Text('مدفوع')),
                ],
              ),
              const SizedBox(height: 8),
              const Text('الوصف:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Text(desc.isEmpty ? '—' : desc),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('إغلاق')),
        ],
      ),
    );
  }

  Future<void> takeAction(Map<String, dynamic> item,
      {required bool approve}) async {
    final id = int.tryParse('${item['id']}') ?? 0;
    if (id == 0) return;

    final noteCtrl = TextEditingController();
    final ok = await Get.dialog<bool>(
          AlertDialog(
            title: Text(approve ? 'قبول الإعلان' : 'رفض الإعلان'),
            content: TextField(
              controller: noteCtrl,
              decoration: const InputDecoration(
                labelText: 'ملاحظة (اختياري)',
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
                  child: Text(approve ? 'قبول' : 'رفض')),
            ],
          ),
        ) ??
        false;

    if (!ok) return;

    try {
      final res = await admin.verifyAction(
          id: id,
          action: approve ? 'approve' : 'reject',
          note: noteCtrl.text.trim());
      if (res['status'] == 200) {
        items.removeWhere((e) => '${e['id']}' == '$id'); // أزل من الطابور
        Get.snackbar('تم', approve ? 'تم قبول الإعلان' : 'تم رفض الإعلان',
            snackPosition: SnackPosition.BOTTOM);
      } else {
        Get.snackbar(
            'فشل العملية', (res['message'] ?? 'حاول لاحقاً').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }
}
