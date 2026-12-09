import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/providers.dart' hide validatorServiceProvider, validatorProvider;
import 'validator_provider.dart';

import '../../../services/dummy_event_data.dart';
import '../../../core/utils/date_formatter.dart';

final panitiaEventsProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>((ref, uid) async {
  final service = ref.watch(validatorServiceProvider);
  final events = await service.getEventsForPanitia(uid);
  if (events.isNotEmpty) {
    return events;
  }

  // Sinkronkan daftar event persis dengan daftar event customer
  final customerEvents = ref.watch(eventsProvider);
  final activeEvents = customerEvents.isNotEmpty
      ? customerEvents
      : DummyEventData.events;

  return activeEvents.where((e) => e.isActive).map((e) {
    return {
      'id': e.id,
      'title': e.title,
      'date': DateFormatter.formatShortDate(e.eventDate),
      'venue': '${e.venue}, ${e.city}',
      'imageUrl': e.thumbnailUrl,
    };
  }).toList();
});

class ValidatorEventSelectScreen extends ConsumerWidget {
  const ValidatorEventSelectScreen({super.key, this.panitiaUid = 'demo_panitia'});

  final String panitiaUid;

  static const Color primary = Color(0xFFE8352A);
  static const Color textPrimary = Color(0xFF111111);
  static const Color textSecondary = Color(0xFF666666);
  static const Color border = Color(0xFFE0E0E0);
  static const Color surfaceLight = Color(0xFFF5F5F5);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncEvents = ref.watch(panitiaEventsProvider(panitiaUid));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Pilih Event',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: textPrimary,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: textPrimary),
          tooltip: 'Kembali',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              ref.read(isPanitiaModeProvider.notifier).state = false;
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/profile');
              }
            },
            icon: const Icon(Icons.lock_outline_rounded, size: 18, color: Color(0xFFC62828)),
            label: const Text(
              'Keluar Mode Staf',
              style: TextStyle(
                color: Color(0xFFC62828),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: border),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Pilih event yang akan divalidasi.',
              style: TextStyle(
                fontSize: 14,
                color: textSecondary,
              ),
            ),
          ),
          const Divider(height: 1, thickness: 1, color: border),
          Expanded(
            child: asyncEvents.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: primary),
              ),
              error: (_, __) {
                final customerEvents = ref.watch(eventsProvider);
                final active = customerEvents.isNotEmpty ? customerEvents : DummyEventData.events;
                final fallback = active.where((e) => e.isActive).map((e) => {
                  'id': e.id,
                  'title': e.title,
                  'date': DateFormatter.formatShortDate(e.eventDate),
                  'venue': e.isOnline
                      ? '${e.onlinePlatform ?? 'Platform Digital'} (Online)'
                      : '${e.venue}, ${e.city}',
                  'imageUrl': e.thumbnailUrl,
                  'isOnline': e.isOnline,
                  'onlinePlatform': e.onlinePlatform,
                }).toList();
                return _buildList(context, ref, fallback);
              },
              data: (events) => _buildList(
                context,
                ref,
                events,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    WidgetRef ref,
    List<Map<String, dynamic>> events,
  ) {
    return ListView.separated(
      itemCount: events.length,
      separatorBuilder: (_, __) => const Divider(
        height: 1,
        thickness: 1,
        color: border,
        indent: 16,
        endIndent: 16,
      ),
      itemBuilder: (context, index) {
        final event = events[index];
        final eventId = event['id'] as String? ?? 'evt-$index';
        final title = event['title'] as String? ?? 'Event';
        final date = event['date'] as String? ?? '';
        final venue = event['venue'] as String? ?? '';
        final imageUrl = event['imageUrl'] as String? ??
            'https://picsum.photos/seed/$eventId/200/200';
        final isOnline = event['isOnline'] as bool? ?? false;
        final onlinePlatform = event['onlinePlatform'] as String?;
        final displayVenue = isOnline && (onlinePlatform != null && onlinePlatform.isNotEmpty)
            ? onlinePlatform
            : venue;
        final subtitleText = [date, displayVenue].where((s) => s.isNotEmpty).join(' • ');
        return ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 48,
              height: 48,
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: surfaceLight,
                  child: const Center(
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: primary),
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: surfaceLight,
                  child: const Icon(
                    Icons.event,
                    color: textSecondary,
                    size: 24,
                  ),
                ),
              ),
            ),
          ),
          title: Row(
            children: [
              if (isOnline) ...[
                Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F2FE),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFF38BDF8), width: 0.8),
                  ),
                  child: const Text(
                    'ONLINE',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0284C7),
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          subtitle: subtitleText.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    subtitleText,
                    style: const TextStyle(
                      fontSize: 13,
                      color: textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                )
              : null,
          trailing: const Icon(
            Icons.chevron_right,
            color: textSecondary,
            size: 20,
          ),
          onTap: () {
            ref.read(validatorProvider.notifier).selectEvent(eventId);
            context.push('/validator/$eventId', extra: {'eventName': title});
          },
        );
      },
    );
  }
}
