import 'dart:math' as math;

import '../events/domain/event_model.dart';

/// Segmen hasil clustering K-Means untuk sebuah event.
enum EventClusterSegment {
  highDemand,
  popularAffordable,
  exclusiveNiche,
}

extension EventClusterSegmentLabel on EventClusterSegment {
  String get label {
    switch (this) {
      case EventClusterSegment.highDemand:
        return 'Cepat Habis (High Demand)';
      case EventClusterSegment.popularAffordable:
        return 'Populer & Terjangkau';
      case EventClusterSegment.exclusiveNiche:
        return 'Eksklusif & Kurasi';
    }
  }
}

/// Hasil analisis Machine Learning untuk sebuah event.
class EventMlInsight {
  final String eventId;
  final EventClusterSegment cluster;
  final double predictedDemandScore; // 0.0 - 1.0
  final int estimatedDaysToSellOut;

  const EventMlInsight({
    required this.eventId,
    required this.cluster,
    required this.predictedDemandScore,
    required this.estimatedDaysToSellOut,
  });

  int get demandPercent => (predictedDemandScore * 100).round().clamp(5, 99);
}

/// Engine Machine Learning murni Dart untuk Veria:
/// 1. K-Means Clustering (3 klaster) untuk segmentasi event berdasarkan
///    fitur harga minimum, rasio tiket terjual, dan kedekatan jadwal.
/// 2. Multiple Linear Regression (dilatih dengan Gradient Descent) untuk
///    memprediksi skor permintaan (0..1) & estimasi hari tiket habis,
///    dilengkapi baseline cold-start untuk event baru.
class VeriaMlEngine {
  VeriaMlEngine._();

  /// Menjalankan K-Means Clustering + Multiple Linear Regression pada daftar event.
  static Map<String, EventMlInsight> analyzeEvents(
    List<Event> events, {
    DateTime? referenceDate,
  }) {
    final activeEvents = events.where((e) => e.isActive).toList();
    if (activeEvents.isEmpty) return const {};

    final now = referenceDate ?? DateTime.now();
    final features = <List<double>>[];

    for (final e in activeEvents) {
      final totalStock = e.ticketCategories.fold<int>(
        0,
        (sum, c) => sum + c.totalStock,
      );
      final totalSold = e.ticketCategories.fold<int>(
        0,
        (sum, c) => sum + c.soldCount,
      );
      final soldRatio = totalStock > 0 ? totalSold / totalStock : 0.0;
      final normalizedPrice = (e.minPrice / 1000000.0).clamp(0.0, 1.5);
      final daysUntil =
          e.eventDate.difference(now).inDays.clamp(1, 180) / 180.0;
      final isWeekend = (e.eventDate.weekday == DateTime.saturday ||
              e.eventDate.weekday == DateTime.sunday)
          ? 1.0
          : 0.0;

      // Vektor fitur: [soldRatio, normalizedPrice, proximity, isWeekend]
      features.add([
        soldRatio,
        normalizedPrice,
        1.0 - daysUntil,
        isWeekend,
      ]);
    }

    // 1. K-Means Clustering (k = 3)
    final assignments = _runKMeans(features, k: 3, maxIterations: 20);
    final clusterSegmentMap = _mapClusterIndicesToSegments(
      features,
      assignments,
      k: 3,
    );

    // 2. Multiple Linear Regression via Gradient Descent
    final weights = _trainDemandRegression(features);

    // Baseline rata-rata untuk cold-start event baru (penjualan masih 0)
    final avgSoldRatio = features.fold<double>(0, (s, f) => s + f[0]) /
        features.length;

    final results = <String, EventMlInsight>{};
    for (var i = 0; i < activeEvents.length; i++) {
      final e = activeEvents[i];
      final f = features[i];
      final effectiveFeatures = f[0] == 0.0
          ? [avgSoldRatio * 0.65, f[1], f[2], f[3]]
          : f;

      final rawPred = _predictLinear(effectiveFeatures, weights);
      final score = rawPred.clamp(0.08, 0.98);
      final daysRemaining = e.eventDate.difference(now).inDays.clamp(1, 90);
      final estSellOut = math.max(
        1,
        (daysRemaining * (1.0 - score * 0.78)).round(),
      );

      results[e.id] = EventMlInsight(
        eventId: e.id,
        cluster: clusterSegmentMap[assignments[i]] ??
            EventClusterSegment.popularAffordable,
        predictedDemandScore: score,
        estimatedDaysToSellOut: estSellOut,
      );
    }

    return results;
  }

  static List<int> _runKMeans(
    List<List<double>> data, {
    required int k,
    required int maxIterations,
  }) {
    final n = data.length;
    if (n <= k) {
      return List<int>.generate(n, (i) => i % k);
    }

    // Inisialisasi centroid deterministik berbasis kuantil agar hasil stabil
    final centroids = <List<double>>[
      List<double>.from(data[0]),
      List<double>.from(data[n ~/ 2]),
      List<double>.from(data[n - 1]),
    ];

    final assignments = List<int>.filled(n, 0);

    for (var iter = 0; iter < maxIterations; iter++) {
      var changed = false;

      // Assignment step
      for (var i = 0; i < n; i++) {
        var bestCluster = 0;
        var bestDist = double.infinity;
        for (var c = 0; c < k; c++) {
          final dist = _euclideanSquared(data[i], centroids[c]);
          if (dist < bestDist) {
            bestDist = dist;
            bestCluster = c;
          }
        }
        if (assignments[i] != bestCluster) {
          assignments[i] = bestCluster;
          changed = true;
        }
      }

      if (!changed && iter > 0) break;

      // Update centroids step
      final dim = data[0].length;
      final sums = List.generate(k, (_) => List<double>.filled(dim, 0.0));
      final counts = List<int>.filled(k, 0);

      for (var i = 0; i < n; i++) {
        final c = assignments[i];
        counts[c]++;
        for (var d = 0; d < dim; d++) {
          sums[c][d] += data[i][d];
        }
      }

      for (var c = 0; c < k; c++) {
        if (counts[c] == 0) continue;
        for (var d = 0; d < dim; d++) {
          centroids[c][d] = sums[c][d] / counts[c];
        }
      }
    }

    return assignments;
  }

  static Map<int, EventClusterSegment> _mapClusterIndicesToSegments(
    List<List<double>> data,
    List<int> assignments, {
    required int k,
  }) {
    final avgSold = List<double>.filled(k, 0.0);
    final avgPrice = List<double>.filled(k, 0.0);
    final counts = List<int>.filled(k, 0);

    for (var i = 0; i < data.length; i++) {
      final c = assignments[i];
      counts[c]++;
      avgSold[c] += data[i][0];
      avgPrice[c] += data[i][1];
    }

    for (var c = 0; c < k; c++) {
      if (counts[c] > 0) {
        avgSold[c] /= counts[c];
        avgPrice[c] /= counts[c];
      }
    }

    final indices = List<int>.generate(k, (i) => i);
    indices.sort((a, b) => avgSold[b].compareTo(avgSold[a]));

    final mapping = <int, EventClusterSegment>{};
    mapping[indices[0]] = EventClusterSegment.highDemand;

    final remaining = indices.sublist(1);
    remaining.sort((a, b) => avgPrice[b].compareTo(avgPrice[a]));
    mapping[remaining[0]] = EventClusterSegment.exclusiveNiche;
    if (remaining.length > 1) {
      mapping[remaining[1]] = EventClusterSegment.popularAffordable;
    }

    return mapping;
  }

  /// Melatih regresi linear berganda: y = w0*soldRatio + w1*price + w2*proximity + w3*weekend + bias
  static List<double> _trainDemandRegression(List<List<double>> features) {
    // Target y: skor permintaan komposit dari histori penjualan + kedekatan waktu + weekend
    final targets = features.map((f) {
      return (0.62 * f[0] + 0.23 * f[2] + 0.15 * f[3] - 0.05 * f[1])
          .clamp(0.05, 0.99);
    }).toList();

    final weights = <double>[0.5, -0.1, 0.2, 0.1, 0.1]; // w0..w3, bias
    const lr = 0.05;
    const epochs = 120;

    for (var epoch = 0; epoch < epochs; epoch++) {
      for (var i = 0; i < features.length; i++) {
        final f = features[i];
        final pred = _predictLinear(f, weights);
        final err = pred - targets[i];

        weights[0] -= lr * err * f[0];
        weights[1] -= lr * err * f[1];
        weights[2] -= lr * err * f[2];
        weights[3] -= lr * err * f[3];
        weights[4] -= lr * err;
      }
    }

    return weights;
  }

  static double _predictLinear(List<double> f, List<double> w) {
    return w[0] * f[0] + w[1] * f[1] + w[2] * f[2] + w[3] * f[3] + w[4];
  }

  static double _euclideanSquared(List<double> a, List<double> b) {
    var sum = 0.0;
    for (var i = 0; i < a.length; i++) {
      final d = a[i] - b[i];
      sum += d * d;
    }
    return sum;
  }
}
