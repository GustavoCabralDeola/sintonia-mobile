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
    final values = json['distribution'];
    if (summary is! Map || values is! List || values.length != 11) {
      throw const FormatException('Resumo de NPS inválido.');
    }
    final answered = summary['answered'];
    final nps = summary['nps'];
    final average = summary['averageScore'];
    if (answered is! num || answered < 0 || answered != answered.toInt()) {
      throw const FormatException('Total de respostas NPS inválido.');
    }
    if (nps != null && nps is! num) {
      throw const FormatException('NPS inválido.');
    }
    if (average != null && average is! num) {
      throw const FormatException('Média de notas NPS inválida.');
    }
    final distribution = <int>[];
    for (final value in values) {
      if (value is! num || value < 0 || value != value.toInt()) {
        throw const FormatException('Distribuição de notas NPS inválida.');
      }
      distribution.add(value.toInt());
    }
    if (distribution.fold<int>(0, (total, value) => total + value) !=
        answered.toInt()) {
      throw const FormatException(
        'Total e distribuição de notas NPS não correspondem.',
      );
    }
    return NpsSummary(
      answered: answered.toInt(),
      distribution: distribution,
      nps: nps is num ? nps.toDouble() : null,
      averageScore: average is num ? average.toDouble() : null,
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
