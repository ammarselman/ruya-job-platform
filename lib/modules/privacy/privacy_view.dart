import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'privacy_controller.dart';

class PrivacyView extends StatelessWidget {
  const PrivacyView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(PrivacyController());

    return Scaffold(
      appBar: AppBar(title: const Text('الخصوصية والامتثال')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: c.requestExport,
                    icon: const Icon(Icons.download_for_offline_outlined),
                    label: const Text('طلب تنزيل البيانات'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: c.requestDelete,
                    icon: const Icon(Icons.delete_forever_outlined),
                    label: const Text('طلب حذف الحساب'),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: Obx(() {
              if (c.items.isEmpty && c.loading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (c.items.isEmpty) {
                return ListView(
                  children: const [
                    SizedBox(height: 120),
                    Icon(Icons.privacy_tip_outlined,
                        size: 56, color: Colors.grey),
                    SizedBox(height: 8),
                    Center(child: Text('لا توجد طلبات بعد')),
                  ],
                );
              }
              return ListView.builder(
                controller: c.scroll,
                itemCount: c.items.length + 1,
                itemBuilder: (_, i) {
                  if (i == c.items.length) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(child: Text('— نهاية —')),
                    );
                  }
                  final m = c.items[i];
                  final id = int.tryParse('${m['id']}') ?? 0;
                  final type = (m['type'] ?? '').toString(); // export|delete
                  final status = (m['status'] ?? '')
                      .toString(); // open|approved|denied|completed
                  final createdAt = (m['created_at'] ?? '').toString();
                  final note = (m['note'] ?? '').toString();

                  return Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      title: Text(
                          type == 'delete'
                              ? 'طلب حذف الحساب'
                              : 'طلب تنزيل البيانات',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (createdAt.isNotEmpty)
                            Text('التاريخ: $createdAt',
                                style: const TextStyle(color: Colors.black54)),
                          if (note.isNotEmpty) Text('ملاحظة: $note'),
                        ],
                      ),
                      trailing: Wrap(
                        spacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _StatusPill(
                              label: c.statusLabel(status),
                              color: c.statusColor(status)),
                          if (type == 'export')
                            IconButton(
                              tooltip: 'تنزيل',
                              onPressed: () => c.downloadIfReady(m),
                              icon: const Icon(Icons.file_download_outlined),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(.12),
        border: Border.all(color: color.withOpacity(.45)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label,
          style: TextStyle(color: color, fontWeight: FontWeight.bold)),
    );
  }
}
