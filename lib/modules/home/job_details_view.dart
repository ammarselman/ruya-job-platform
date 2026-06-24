import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'job_details_controller.dart';

class JobDetailsView extends StatelessWidget {
  const JobDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(JobDetailsController());
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل الفرصة')),
      body: Obx(() {
        if (c.loading.value || c.data.value == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final m = c.data.value!;
        final title = (m['title'] ?? 'فرصة').toString();
        final company = (m['company'] ?? m['employer_name'] ?? '').toString();
        final location = (m['location'] ?? 'غير محدد').toString();
        final desc = (m['description'] ?? '').toString();
        final reqs =
            (m['requirements'] is List ? m['requirements'] : const []) as List;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
          children: [
            // ------- العنوان والمعلومات الأساسية -------
            Text(title,
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            if (company.isNotEmpty)
              Text(company, style: const TextStyle(color: Colors.black54)),
            Text(location, style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 12),

            // ------- معرض الصور (اختياري) -------
            if (c.images.isNotEmpty) _ImageCarousel(images: c.images),

            const SizedBox(height: 16),

            // ------- الروابط الخارجية (اختياري) -------
            if (c.extraLinks.isNotEmpty) ...[
              const _SectionTitle('روابط مفيدة'),
              const SizedBox(height: 8),
              ...c.extraLinks
                  .map((e) => _LinkTile(label: e['label']!, url: e['url']!)),
              const SizedBox(height: 16),
            ],

            // ------- الوصف -------
            const _SectionTitle('الوصف'),
            const SizedBox(height: 6),
            Text(desc.isEmpty ? '—' : desc),
            const SizedBox(height: 16),

            // ------- المتطلبات -------
            if (reqs.isNotEmpty) ...[
              const _SectionTitle('المتطلبات'),
              const SizedBox(height: 6),
              ...reqs.map((e) => Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• '),
                      Expanded(child: Text('$e')),
                    ],
                  )),
              const SizedBox(height: 16),
            ],

            // ------- الموقع والخريطة -------
            const _SectionTitle('الموقع'),
            const SizedBox(height: 6),
            Text(location),
            const SizedBox(height: 8),
            _LocationBlock(
              lat: c.lat,
              lng: c.lng,
              address: location,
            ),
          ],
        );
      }),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Obx(() => ElevatedButton.icon(
                onPressed:
                    c.applying.value ? null : () => _openApplySheet(context, c),
                icon: const Icon(Icons.send),
                label: c.applying.value
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('تقديم على الفرصة'),
              )),
        ),
      ),
    );
  }

  void _openApplySheet(BuildContext context, JobDetailsController c) {
    final cvCtrl = TextEditingController();
    final coverCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 12,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('إرسال الطلب',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            TextField(
              controller: cvCtrl,
              decoration: const InputDecoration(
                labelText: 'رابط السيرة الذاتية (اختياري)',
                hintText: 'https://example.com/mycv.pdf',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: coverCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'رسالة تغطية (اختياري)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    child: const Text('إلغاء'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final ok = await c.apply(
                        cvUrl: cvCtrl.text.trim().isEmpty
                            ? null
                            : cvCtrl.text.trim(),
                        coverLetter: coverCtrl.text.trim().isEmpty
                            ? null
                            : coverCtrl.text.trim(),
                      );
                      if (ok) Get.back();
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('إرسال'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ===================== Widgets مساعدة =====================

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) =>
      Text(text, style: const TextStyle(fontWeight: FontWeight.bold));
}

class _LinkTile extends StatelessWidget {
  final String label;
  final String url;
  const _LinkTile({required this.label, required this.url, super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: const Icon(Icons.open_in_new),
        title: Text(label),
        subtitle: Text(url, style: const TextStyle(color: Colors.black54)),
        onTap: () async {
          final uri = Uri.tryParse(url);
          if (uri != null && await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          } else {
            Get.snackbar('تعذّر الفتح', 'رابط غير صالح',
                snackPosition: SnackPosition.BOTTOM);
          }
        },
      ),
    );
  }
}

class _ImageCarousel extends StatefulWidget {
  final List<String> images;
  const _ImageCarousel({required this.images, super.key});

  @override
  State<_ImageCarousel> createState() => _ImageCarouselState();
}

class _ImageCarouselState extends State<_ImageCarousel> {
  final controller = PageController();
  int idx = 0;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final imgs = widget.images;
    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PageView.builder(
            controller: controller,
            itemCount: imgs.length,
            onPageChanged: (i) => setState(() => idx = i),
            itemBuilder: (_, i) {
              final url = imgs[i];
              return ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.cover,
                  placeholder: (_, __) =>
                      const Center(child: CircularProgressIndicator()),
                  errorWidget: (_, __, ___) =>
                      const Center(child: Icon(Icons.broken_image)),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(imgs.length, (i) {
            final active = i == idx;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 6,
              width: active ? 20 : 8,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(active ? .6 : .25),
                borderRadius: BorderRadius.circular(6),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _LocationBlock extends StatelessWidget {
  final double? lat;
  final double? lng;
  final String address;
  const _LocationBlock(
      {required this.lat, required this.lng, required this.address, super.key});

  @override
  Widget build(BuildContext context) {
    if (lat == null || lng == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(address.isEmpty ? '—' : address),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: () async {
              if (address.isEmpty) return;
              final q = Uri.encodeComponent(address);
              final uri = Uri.parse(
                  'https://www.google.com/maps/search/?api=1&query=$q');
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            },
            icon: const Icon(Icons.map_outlined),
            label: const Text('افتح في الخرائط'),
          ),
        ],
      );
    }

    final pos = LatLng(lat!, lng!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 220,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: FlutterMap(
              options: MapOptions(
                initialCenter: pos,
                initialZoom: 13,
                interactionOptions:
                    const InteractionOptions(flags: ~InteractiveFlag.rotate),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.app',
                ),
                MarkerLayer(markers: [
                  Marker(
                    point: pos,
                    width: 40,
                    height: 40,
                    child: const Icon(Icons.location_pin,
                        size: 40, color: Colors.red),
                  ),
                ]),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: () async {
            final uri = Uri.parse(
                'https://www.google.com/maps/search/?api=1&query=${lat!},${lng!}');
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          },
          icon: const Icon(Icons.navigation),
          label: const Text('افتح في الخرائط'),
        ),
      ],
    );
  }
}
