import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/core/routes/app_route_paths.dart';
import 'package:sintonia_mobile/features/dashboard/widgets/dashboard_metric_card.dart';
import 'package:sintonia_mobile/features/dashboard/widgets/dashboard_secondary_metric.dart';
import 'package:sintonia_mobile/features/dashboard/widgets/dashboard_status_distribution.dart';
import 'package:sintonia_mobile/shared/conversations/widgets/app_conversations_navigation_bar.dart';
import 'package:sintonia_mobile/shared/conversations/widgets/app_conversations_page_header.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class DashboardPage extends StatelessWidget {
  DashboardPage({super.key});

  static final route = AppRoutePaths.dashboard;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepViolet,
      body: SafeArea(
        bottom: false,
        child: DefaultTextStyle(
          style: TextStyle(fontFamily: 'Inter'),
          child: Column(
            children: [
              AppConversationsPageHeader(
                title: 'Dashboard',
                bottomPadding: 12,
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.whiteText,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(26),
                    ),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(15, 17, 15, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Visão geral',
                                        style: TextStyle(
                                          color: AppColors.darkPurple,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'Indicadores de atendimento',
                                        style: TextStyle(
                                          color: AppColors.mutedText,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Color(0xFFF0EAFF),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'Dados de exemplo',
                                    style: TextStyle(
                                      color: AppColors.violet,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: DashboardMetricCard(
                                    label: 'Todas',
                                    value: 12,
                                    backgroundColor: Color(0xFFF0EAFF),
                                    foregroundColor: Color(0xFF5635B5),
                                  ),
                                ),
                                SizedBox(width: 9),
                                Expanded(
                                  child: DashboardMetricCard(
                                    label: 'Na fila',
                                    value: 4,
                                    backgroundColor: Color(0xFFFFF0D8),
                                    foregroundColor: Color(0xFF895A0A),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: DashboardMetricCard(
                                    label: 'Não resolvidas',
                                    value: 6,
                                    backgroundColor: Color(0xFFF0EAFF),
                                    foregroundColor: Color(0xFF6245A6),
                                  ),
                                ),
                                SizedBox(width: 9),
                                Expanded(
                                  child: DashboardMetricCard(
                                    label: 'Expiradas',
                                    value: 2,
                                    backgroundColor: Color(0xFFFBE7EA),
                                    foregroundColor: Color(0xFFAD3D50),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 17),
                            DashboardStatusDistribution(
                              queued: 4,
                              unresolved: 6,
                              expired: 2,
                            ),
                            SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: DashboardSecondaryMetric(
                                    label: 'Arquivadas',
                                    value: 18,
                                  ),
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: DashboardSecondaryMetric(
                                    label: 'Encerradas',
                                    value: 124,
                                  ),
                                ),
                              ],
                            ),
                            ],
                          ),
                        ),
                      ),
                      AppConversationsNavigationBar(
                        bottomInset: MediaQuery.viewPaddingOf(context).bottom,
                        selectedLabel: 'Dashboard',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
