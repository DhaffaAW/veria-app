import 'package:flutter_test/flutter_test.dart';
import 'package:veria/features/ml/veria_ml_engine.dart';
import 'package:veria/services/dummy_event_data.dart';

void main() {
  test('VeriaMlEngine produces K-Means clusters and regression predictions for all active events', () {
    final insights = VeriaMlEngine.analyzeEvents(DummyEventData.events);

    expect(insights.length, equals(DummyEventData.events.length));

    final clustersUsed = insights.values.map((i) => i.cluster).toSet();
    expect(clustersUsed.length, greaterThanOrEqualTo(2));

    for (final insight in insights.values) {
      expect(insight.demandPercent, inInclusiveRange(5, 99));
      expect(insight.estimatedDaysToSellOut, greaterThanOrEqualTo(1));
    }
  });
}
