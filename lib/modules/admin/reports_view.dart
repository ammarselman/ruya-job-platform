import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'reports_controller.dart';

class ReportsView extends StatelessWidget {
  const ReportsView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(ReportsController());

    return Scaffold(
      appBar: AppBar(title: const Text('البلاغات')),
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
                  child: _FiltersBar(c: c),
                ),
                const SizedBox(height: 120),
                const Icon(Icons.report_gmailerrorred_outlined,
                    size: 56, color: Colors.grey),
                const SizedBox(height: 8),
                const Center(child: Text('لا توجد بلاغات حالياً')),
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
                  child: _FiltersBar(c: c),
                );
              }
              if (i == c.items.length + 1) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: c.hasMore.value
                        ? const CircularProgressIndicator()
                        : const Text('تم عرض كل البلاغات'),
                  ),
                );
              }

              final m = c.items[i - 1];
              final id = int.tryParse('${m['id']}') ?? 0;
              final subject = (m['subject'] ?? 'بلاغ').toString();
              final status = (m['status'] ?? 'open').toString();
              final who = (m['reporter_name'] ?? m['user'] ?? '').toString();
              final date = (m['created_at'] ?? '').toString();

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  onTap: () => c.openDetails(m),
                  title: Text(subject,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (who.isNotEmpty) Text('المبلِّغ: $who'),
                      if (date.isNotEmpty)
                        Text('التاريخ: $date',
                            style: const TextStyle(color: Colors.black54)),
                    ],
                  ),
                  trailing: Wrap(
                    spacing: 6,
                    children: [
                      _StatusPill(
                          label: c.statusLabel(status),
                          color: c.statusColor(status)),
                      IconButton(
                        tooltip: 'معالجة',
                        onPressed: () => c.takeAction(m),
                        icon: const Icon(Icons.rule_folder_outlined),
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

class _FiltersBar extends StatelessWidget {
  final ReportsController c;
  const _FiltersBar({required this.c});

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
              hintText: 'ابحث بعنوان/اسم المبلِّغ…',
              prefixIcon: const Icon(Icons.search),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            ),
          ),
        ),
        const SizedBox(width: 8),

        // قيّد الـ Dropdown
        Flexible(
          fit: FlexFit.loose,
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: c.status.value,
              hint: const Text('الكل'),
              isExpanded: false,
              items: const [
                DropdownMenuItem(value: 'open', child: Text('مفتوح')),
                DropdownMenuItem(value: 'closed', child: Text('مغلق')),
              ],
              onChanged: (v) => c.status.value = v,
            ),
          ),
        ),
        const SizedBox(width: 8),

        // قيّد عرض الزر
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
              child: const Text('تطبيق'),
            ),
          ),
        ),
      ],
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
