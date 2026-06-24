import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/session/session_service.dart';
import '../../data/api/admin_api.dart';

class ReportsController extends GetxController {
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
  final status = RxnString(null); // open | closed | null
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
      final res = await admin.reports(
          page: page.value, status: status.value, q: q.text.trim());
      if (res['status'] == 200) {
        final List data = (res['data'] ?? res['reports'] ?? []) as List;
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

  String statusLabel(dynamic v) {
    final s = (v ?? '').toString();
    switch (s) {
      case 'open':
        return 'مفتوح';
      case 'closed':
        return 'مغلق';
      default:
        return s.isEmpty ? 'غير محدد' : s;
    }
  }

  Color statusColor(dynamic v) {
    final s = (v ?? '').toString();
    switch (s) {
      case 'open':
        return Colors.amber;
      case 'closed':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Future<void> openDetails(Map<String, dynamic> item) async {
    final id = int.tryParse('${item['id']}') ?? 0;
    if (id == 0) return;

    try {
      final res = await admin.reportById(id);
      if (res['status'] == 200) {
        final m = (res['data'] ?? res['report'] ?? res) as Map<String, dynamic>;
        _showReportDialog(m);
      } else {
        Get.snackbar(
            'تعذّر الجلب', (res['message'] ?? 'حاول لاحقاً').toString(),
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('خطأ', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  void _showReportDialog(Map<String, dynamic> m) {
    final subject = (m['subject'] ?? '').toString();
    final desc = (m['description'] ?? '').toString();
    final entityType =
        (m['entity_type'] ?? '').toString(); // job|profile|application
    final entityId = (m['entity_id'] ?? '').toString();
    final reporter = (m['reporter'] ?? {}).toString();

    Get.dialog(
      AlertDialog(
        title: Text(subject.isEmpty ? 'بلاغ' : subject),
        content: SizedBox(
          width: 520,
          child: ListView(
            shrinkWrap: true,
            children: [
              if (entityType.isNotEmpty) Text('النطاق: $entityType #$entityId'),
              if (reporter.isNotEmpty) Text('المبلِّغ: $reporter'),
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

  Future<void> takeAction(Map<String, dynamic> item) async {
    final id = int.tryParse('${item['id']}') ?? 0;
    if (id == 0) return;

    final noteCtrl = TextEditingController();
    String action = 'resolve'; // resolve | dismiss | remove_content

    final ok = await Get.dialog<bool>(
          AlertDialog(
            title: const Text('معالجة البلاغ'),
            content: StatefulBuilder(
              builder: (_, setState) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: action,
                    items: const [
                      DropdownMenuItem(
                          value: 'resolve', child: Text('حلّ (إغلاق)')),
                      DropdownMenuItem(
                          value: 'dismiss', child: Text('رفض البلاغ')),
                      DropdownMenuItem(
                          value: 'remove_content',
                          child: Text('إزالة المحتوى')),
                    ],
                    onChanged: (v) => setState(() => action = v ?? 'resolve'),
                    decoration:
                        const InputDecoration(border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteCtrl,
                    decoration: const InputDecoration(
                      labelText: 'ملاحظة (اختياري)',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Get.back(result: false),
                  child: const Text('إلغاء')),
              ElevatedButton(
                  onPressed: () => Get.back(result: true),
                  child: const Text('تأكيد')),
            ],
          ),
        ) ??
        false;

    if (!ok) return;

    try {
      final res = await admin.reportAction(
          id: id, action: action, note: noteCtrl.text.trim());
      if (res['status'] == 200) {
        // حدث الحالة بصريًا:
        final idx = items.indexWhere((e) => '${e['id']}' == '$id');
        if (idx >= 0)
          items[idx]['status'] = (action == 'dismiss') ? 'closed' : 'closed';
        Get.snackbar('تم', 'تمت معالجة البلاغ',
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
