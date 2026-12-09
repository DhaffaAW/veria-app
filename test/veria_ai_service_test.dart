import 'package:flutter_test/flutter_test.dart';
import 'package:veria/services/dummy_event_data.dart';
import 'package:veria/services/veria_ai_service.dart';

void main() {
  final catalog = DummyEventData.events;

  test('VeriaAiService answers ordering question without dumping random events', () async {
    final res = await VeriaAiService.askAssistant(
      userPrompt: 'cara pesenya gampang jan',
      catalog: catalog,
    );
    expect(res.message.toLowerCase(), contains('4 langkah'));
    expect(res.recommendedEvents, isEmpty);
  });

  test('VeriaAiService respects budget constraint with conversation history', () async {
    final res = await VeriaAiService.askAssistant(
      userPrompt: 'yg sesuai budget ku bisa gak ya, budgetnya 150 ribu',
      catalog: catalog,
      history: const [
        VeriaAiChatTurn(text: 'Seminar teknologi & AI', isUser: true),
      ],
    );
    expect(res.recommendedEvents, isNotEmpty);
    for (final e in res.recommendedEvents) {
      expect(e.minPrice, lessThanOrEqualTo(150000));
    }
  });

  test('VeriaAiService answers refund and ticket questions accurately', () async {
    final refund = await VeriaAiService.askAssistant(
      userPrompt: 'bisa refund gak kalau gak jadi datang?',
      catalog: catalog,
    );
    expect(refund.message.toLowerCase(), contains('refund'));
    expect(refund.recommendedEvents, isEmpty);

    final ticket = await VeriaAiService.askAssistant(
      userPrompt: 'tiket saya dimana ya?',
      catalog: catalog,
    );
    expect(ticket.message, contains('Tiket Saya'));
    expect(ticket.recommendedEvents, isEmpty);
  });
}
