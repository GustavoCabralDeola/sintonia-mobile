import 'package:dio/dio.dart';

/// Resumo da pesquisa NPS (GET /api/v1/nps, últimos 30 dias por padrão).
class NpsSummary {
  NpsSummary({
    required this.answered,
    required this.distribution,
    this.nps,
    this.averageScore,
  });

  /// Respostas com nota no período.
  final int answered;

  /// distribution[n] = respostas com nota n (0 a 10).
  final List<int> distribution;
  final double? nps;
  final double? averageScore;

  int countBetween(int from, int to) {
    var total = 0;
    for (var score = from; score <= to; score++) {
      total += distribution[score];
    }
    return total;
  }

  factory NpsSummary.fromApi(Map<String, dynamic> json) {
    final summary = json['summary'];
    final source = summary is Map<String, dynamic>
        ? summary
        : summary is Map
        ? summary.map((key, value) => MapEntry(key.toString(), value))
        : json;
    final rawDistribution = json['distribution'] ?? source['distribution'];
    final distribution = <int>[];

    if (rawDistribution is List) {
      if (rawDistribution.length != 11) {
        throw const FormatException('Distribuição de notas NPS inválida.');
      }
      for (final value in rawDistribution) {
        if (value is! num || value < 0 || value != value.toInt()) {
          throw const FormatException('Distribuição de notas NPS inválida.');
        }
        distribution.add(value.toInt());
      }
    } else if (rawDistribution is Map) {
      for (var score = 0; score <= 10; score++) {
        final value =
            rawDistribution[score.toString()] ?? rawDistribution[score];
        if (value is! num || value < 0 || value != value.toInt()) {
          throw const FormatException('Distribuição de notas NPS inválida.');
        }
        distribution.add(value.toInt());
      }
    } else {
      throw const FormatException('Resumo de NPS inválido.');
    }

    final rawAnswered =
        source['answered'] ??
        source['total'] ??
        source['responses'] ??
        source['count'];
    final rawNps = source['nps'] ?? source['npsScore'] ?? source['score'];
    final rawAverage =
        source['averageScore'] ?? source['average'] ?? source['mean'];
    final calculatedAnswered = distribution.fold<int>(
      0,
      (total, value) => total + value,
    );
    final answered =
        rawAnswered is num &&
            rawAnswered >= 0 &&
            rawAnswered == rawAnswered.toInt()
        ? rawAnswered.toInt()
        : calculatedAnswered;

    if (rawNps != null && rawNps is! num) {
      throw const FormatException('NPS inválido.');
    }
    if (rawAverage != null && rawAverage is! num) {
      throw const FormatException('Média de notas NPS inválida.');
    }
    return NpsSummary(
      answered: answered.toInt(),
      distribution: distribution,
      nps: rawNps is num ? rawNps.toDouble() : null,
      averageScore: rawAverage is num ? rawAverage.toDouble() : null,
    );
  }
}

class NpsService {
  NpsService({required this.dio});

  final Dio dio;

  Future<NpsSummary> fetch() async {
    final response = await dio.get<Map<String, dynamic>>('nps');
    return NpsSummary.fromApi(response.data ?? const {});
  }
}
