import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/colors.dart';
import '../../../app/theme/text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../services/veria_ai_service.dart';

class AiChatMessage {
  final String text;
  final bool isUser;
  final List<Event> events;
  final bool usedLiveApi;

  const AiChatMessage({
    required this.text,
    required this.isUser,
    this.events = const [],
    this.usedLiveApi = false,
  });
}

final aiChatHistoryProvider = StateProvider<List<AiChatMessage>>((ref) {
  return const [
    AiChatMessage(
      text:
          'Halo! Aku Veria AI. Tanya aja event apa yang lagi kamu cari — misalnya konser musik, olahraga, seminar, kota, atau budget tiketmu.',
      isUser: false,
    ),
  ];
});

class VeriaAiAssistantSheet extends ConsumerStatefulWidget {
  const VeriaAiAssistantSheet({super.key});

  static Future<void> show(BuildContext context) {
    return Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const VeriaAiAssistantSheet(),
      ),
    );
  }

  @override
  ConsumerState<VeriaAiAssistantSheet> createState() =>
      _VeriaAiAssistantSheetState();
}

class _VeriaAiAssistantSheetState
    extends ConsumerState<VeriaAiAssistantSheet> {
  final TextEditingController _promptController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _scrollToBottom();
  }

  static const List<String> _quickPrompts = [
    'Konser musik di Jakarta',
    'Event olahraga seru bulan ini',
    'Seminar teknologi & AI',
    'Event murah di bawah 150 ribu',
  ];

  @override
  void dispose() {
    _promptController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendPrompt([String? preset]) async {
    final text = (preset ?? _promptController.text).trim();
    if (text.isEmpty || _isLoading) return;

    final currentMessages = ref.read(aiChatHistoryProvider);
    final history = currentMessages
        .map((m) => VeriaAiChatTurn(text: m.text, isUser: m.isUser))
        .toList();

    _promptController.clear();
    ref.read(aiChatHistoryProvider.notifier).state = [
      ...currentMessages,
      AiChatMessage(text: text, isUser: true),
    ];
    setState(() => _isLoading = true);
    _scrollToBottom();

    final catalog = ref.read(eventsProvider);
    final res = await VeriaAiService.askAssistant(
      userPrompt: text,
      catalog: catalog,
      history: history,
    );

    if (!mounted) return;
    final latestMessages = ref.read(aiChatHistoryProvider);
    ref.read(aiChatHistoryProvider.notifier).state = [
      ...latestMessages,
      AiChatMessage(
        text: res.message,
        isUser: false,
        events: res.recommendedEvents,
        usedLiveApi: res.usedLiveApi,
      ),
    ];
    setState(() => _isLoading = false);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(aiChatHistoryProvider);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: VeriaColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: VeriaColors.primaryLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: VeriaColors.primary,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Veria AI Assistant',
              style: VeriaTextStyles.heading3.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: VeriaColors.border),
        ),
      ),
      body: Column(
        children: [
          // Area Percakapan (Chat List)
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              itemCount: messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (_isLoading && index == messages.length) {
                  return _buildTypingBubble();
                }
                return _buildChatBubble(messages[index]);
              },
            ),
          ),

          // Quick Prompts di atas kolom chat
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _quickPrompts.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final p = _quickPrompts[index];
                return ActionChip(
                  label: Text(p, style: const TextStyle(fontSize: 12)),
                  backgroundColor: const Color(0xFFF8FAFC),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                  onPressed: _isLoading ? null : () => _sendPrompt(p),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // Bar Input Chat di Bawah
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: VeriaColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _promptController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendPrompt(),
                      decoration: InputDecoration(
                        hintText: 'Tulis pesan untuk Veria AI...',
                        hintStyle:
                            const TextStyle(color: VeriaColors.textDisabled),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide:
                              const BorderSide(color: VeriaColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide:
                              const BorderSide(color: VeriaColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(
                            color: VeriaColors.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: Material(
                      color: _isLoading
                          ? VeriaColors.primary.withValues(alpha: 0.6)
                          : VeriaColors.primary,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: _isLoading ? null : () => _sendPrompt(),
                        child: const Center(
                          child: Icon(
                            Icons.send_rounded,
                            size: 20,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatBubble(AiChatMessage msg) {
    if (msg.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12, left: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: VeriaColors.primary,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(4),
            ),
          ),
          child: Text(
            msg.text,
            style: VeriaTextStyles.bodyMedium.copyWith(
              color: Colors.white,
              height: 1.4,
            ),
          ),
        ),
      );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14, right: 24),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.auto_awesome,
                  size: 14,
                  color: VeriaColors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  msg.usedLiveApi ? 'Gemini AI' : 'Veria AI',
                  style: VeriaTextStyles.bodySmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: VeriaColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              msg.text,
              style: VeriaTextStyles.bodyMedium.copyWith(height: 1.4),
            ),
            if (msg.events.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Divider(height: 1, color: Color(0xFFE2E8F0)),
              const SizedBox(height: 6),
              ...msg.events.map((e) => _buildEventTile(e)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTypingBubble() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: VeriaColors.primary,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Veria AI sedang mengetik...',
              style: VeriaTextStyles.bodySmall.copyWith(
                color: VeriaColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventTile(Event event) {
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(vertical: 2),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CachedNetworkImage(
          imageUrl: event.thumbnailUrl,
          width: 48,
          height: 38,
          fit: BoxFit.cover,
        ),
      ),
      title: Text(
        event.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: VeriaTextStyles.bodySmall.copyWith(
          fontWeight: FontWeight.w700,
          color: VeriaColors.textPrimary,
        ),
      ),
      subtitle: Text(
        '${event.isOnline ? "Online" : event.city} • ${CurrencyFormatter.formatRupiah(event.minPrice)}',
        style: VeriaTextStyles.bodySmall.copyWith(
          fontSize: 11,
          color: VeriaColors.textSecondary,
        ),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, size: 18),
      onTap: () {
        Navigator.of(context).pop();
        context.push('/events/${event.id}');
      },
    );
  }
}
