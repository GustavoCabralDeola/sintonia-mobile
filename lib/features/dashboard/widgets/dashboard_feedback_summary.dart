import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/features/dashboard/widgets/dashboard_status_bar.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class DashboardFeedbackSummary extends StatelessWidget {
  DashboardFeedbackSummary({super.key});

  @override
  Widget build(BuildContext context) {
    final scores = [2, 4, 3, 7, 6, 5, 8, 9, 10, 10];
    final negativeCount = scores.where((score) => score <= 4).length;
    final reasonableCount = scores
        .where((score) => score >= 5 && score <= 7)
        .length;
    final positiveCount = scores.where((score) => score >= 8).length;
    final average =
        scores.reduce((total, score) => total + score) / scores.length;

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
                      '${scores.length} avaliações recebidas',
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
                  'Média ${average.toStringAsFixed(1).replaceAll('.', ',')}',
                  style: TextStyle(
                    color: AppColors.violet,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.inputBackground,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Dados de demonstração',
              style: TextStyle(
                color: AppColors.mutedText,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          SizedBox(height: 14),
          DashboardStatusBar(
            key: Key('feedback-positive-count'),
            label: 'Muito bom (8–10)',
            value: positiveCount,
            total: scores.length,
            color: Color(0xFF19765F),
            background: Color(0xFFDDF2EB),
          ),
          SizedBox(height: 11),
          DashboardStatusBar(
            key: Key('feedback-reasonable-count'),
            label: 'Razoável (5–7)',
            value: reasonableCount,
            total: scores.length,
            color: Color(0xFF895A0A),
            background: Color(0xFFFFEBC9),
          ),
          SizedBox(height: 11),
          DashboardStatusBar(
            key: Key('feedback-negative-count'),
            label: 'Ruim (0–4)',
            value: negativeCount,
            total: scores.length,
            color: Color(0xFFAD3D50),
            background: Color(0xFFF9E2E6),
          ),
        ],
      ),
    );
  }
}
