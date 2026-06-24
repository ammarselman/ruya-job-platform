import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'verify_queue_controller.dart';

class VerifyQueueView extends StatelessWidget {
  const VerifyQueueView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(VerifyQueueController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('طابور التحقق'),
      ),
      body: Obx(() {
        if (c.items.isEmpty && c.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (c.items.isEmpty) {
          return RefreshIndicator(
            onRefresh: c.refreshList,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: _SearchBar(c: c),
                ),
                const SizedBox(height: 120),
                const Icon(Icons.fact_check_outlined,
                    size: 56, color: Colors.grey),
                const SizedBox(height: 8),
                const Center(child: Text('لا توجد عناصر للمراجعة حالياً')),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: c.refreshList,
          child: ListView.builder(
            controller: c.scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: c.items.length + 2,
            itemBuilder: (_, i) {
              if (i == 0) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: _SearchBar(c: c),
                );
              }
              if (i == c.items.length + 1) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: c.hasMore.value
                        ? const CircularProgressIndicator()
                        : const Text('تم عرض كل العناصر'),
                  ),
                );
              }

              final m = c.items[i - 1];
              final id = int.tryParse('${m['id']}') ?? 0;
              final title = (m['title'] ?? '—').toString();
              final company =
                  (m['company'] ?? m['employer_name'] ?? '').toString();
              final submittedAt =
                  (m['submitted_at'] ?? m['updated_at'] ?? '').toString();

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  onTap: () => c.openPreview(m),
                  title: Text(title,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (company.isNotEmpty) Text(company),
                      if (submittedAt.isNotEmpty)
                        Text('تاريخ الإرسال: $submittedAt',
                            style: const TextStyle(color: Colors.black54)),
                    ],
                  ),
                  trailing: Wrap(
                    spacing: 6,
                    children: [
                      IconButton(
                        tooltip: 'قبول',
                        onPressed: () => c.takeAction(m, approve: true),
                        icon: const Icon(Icons.check_circle_outline,
                            color: Colors.green),
                      ),
                      IconButton(
                        tooltip: 'رفض',
                        onPressed: () => c.takeAction(m, approve: false),
                        icon: const Icon(Icons.cancel_outlined,
                            color: Colors.red),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final VerifyQueueController c;
  const _SearchBar({required this.c});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: c.q,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => c.fetch(reset: true),
            decoration: InputDecoration(
              hintText: 'ابحث باسم/عنوان الإعلان…',
              prefixIcon: const Icon(Icons.search),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IntrinsicWidth(
          child: SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: () => c.fetch(reset: true),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 48),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: const Text('بحث'),
            ),
          ),
        ),
      ],
    );
  }
}
