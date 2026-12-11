import 'dart:async';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sintonia_mobile/core/api/api_client.dart';
import 'package:sintonia_mobile/core/realtime/realtime_client.dart';
import 'package:sintonia_mobile/features/dashboard/services/nps_service.dart';
import 'package:sintonia_mobile/features/dashboard/widgets/dashboard_status_bar.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

/// Feedback dos clientes: notas da pesquisa NPS dos últimos 30 dias, pela API.
/// Atualiza com `survey.updated` no WebSocket e quando o app volta.
class DashboardFeedbackSummary extends StatefulWidget {
  DashboardFeedbackSummary({super.key});

  @override
  State<DashboardFeedbackSummary> createState() =>
      _DashboardFeedbackSummaryState();
}

class _DashboardFeedbackSummaryState extends State<DashboardFeedbackSummary> {
  late final NpsService _service = NpsService(dio: context.read<Dio>());
  StreamSubscription<PanelEvent>? _events;
  NpsSummary? _summary;
  String? _error;
  bool _loading = true;
  bool _requestInProgress = false;

  @override
  void initState() {
    super.initState();
    _load();
    _events = context.read<RealtimeClient>().events.listen((event) {
      if (event.isResync || event.kind == 'survey.updated') _load();
    });
  }

  @override
  void dispose() {
    _events?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    if (_requestInProgress) return;
    _requestInProgress = true;
    if (mounted && !_loading) setState(() => _loading = true);
    try {
      final summary = await _service.fetch();
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _error = null;
      });
    } on DioException catch (error) {
      if (!mounted || error.response?.statusCode == 401) return;
      setState(() {
        _summary = null;
        _error = describeApiError(error, 'NPS indisponível no momento.');
      });
    } on FormatException catch (error) {
      if (mounted) {
        setState(() {
          _summary = null;
          _error = error.message;
        });
      }
    } finally {
      _requestInProgress = false;
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = _summary;
    final total = summary?.answered ?? 0;
    final negativeCount = summary?.countBetween(0, 4) ?? 0;
    final reasonableCount = summary?.countBetween(5, 7) ?? 0;
    final positiveCount = summary?.countBetween(8, 10) ?? 0;
    final average = summary?.averageScore;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.whiteText,
        border: Border.all(color: AppColors.inputBorder),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Color(0xFFE1F4EF),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  Icons.rate_review_outlined,
                  color: Color(0xFF19765F),
                  size: 20,
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Feedback dos clientes',
                      style: TextStyle(
                        color: AppColors.darkPurple,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      summary != null
                          ? '$total avaliações nos últimos 30 dias'
                          : _error != null
                          ? 'Não foi possível carregar o NPS'
                          : 'Carregando avaliações…',
                      style: TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: Color(0xFFF0EAFF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  summary == null
                      ? _error != null
                            ? 'Indisponível'
                            : 'Carregando'
                      : summary.nps != null
                      ? 'NPS ${summary.nps!.toStringAsFixed(1).replaceAll('.', ',')}'
                      : average == null
                      ? 'Sem notas'
                      : 'Média ${average.toStringAsFixed(1).replaceAll('.', ',')}',
                  style: TextStyle(
                    color: AppColors.violet,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (_error != null) ...[
            SizedBox(height: 10),
            Text(
              _error!,
              style: TextStyle(color: AppColors.mutedText, fontSize: 11),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                key: Key('nps-retry-button'),
                onPressed: _loading ? null : _load,
                icon: Icon(Icons.refresh, size: 16),
                label: Text('Tentar novamente'),
              ),
            ),
          ] else if (_loading && summary == null) ...[
            SizedBox(height: 14),
            Center(
              child: CircularProgressIndicator(
                color: AppColors.violet,
                strokeWidth: 2,
              ),
            ),
          ] else if (total == 0) ...[
            SizedBox(height: 14),
            Text(
              'Nenhuma nota recebida nos últimos 30 dias.',
              style: TextStyle(color: AppColors.mutedText, fontSize: 11),
            ),
          ] else ...[
            SizedBox(height: 14),
            DashboardStatusBar(
              key: Key('feedback-positive-count'),
              label: 'Muito bom (8–10)',
              value: positiveCount,
              total: total,
              color: Color(0xFF19765F),
              background: Color(0xFFDDF2EB),
            ),
            SizedBox(height: 11),
            DashboardStatusBar(
              key: Key('feedback-reasonable-count'),
              label: 'Razoável (5–7)',
              value: reasonableCount,
              total: total,
              color: Color(0xFF895A0A),
              background: Color(0xFFFFEBC9),
            ),
            SizedBox(height: 11),
            DashboardStatusBar(
              key: Key('feedback-negative-count'),
              label: 'Ruim (0–4)',
              value: negativeCount,
              total: total,
              color: Color(0xFFAD3D50),
              background: Color(0xFFF9E2E6),
            ),
          ],
        ],
      ),
    );
  }
}
