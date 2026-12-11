import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sintonia_mobile/core/routes/app_route_paths.dart';
import 'package:sintonia_mobile/features/conversations/controllers/conversations_controller.dart';
import 'package:sintonia_mobile/features/conversations/models/conversation_session.dart';
import 'package:sintonia_mobile/features/dashboard/widgets/dashboard_feedback_summary.dart';
import 'package:sintonia_mobile/features/dashboard/widgets/dashboard_metric_card.dart';
import 'package:sintonia_mobile/features/dashboard/widgets/dashboard_status_distribution.dart';
import 'package:sintonia_mobile/shared/conversations/widgets/app_conversations_navigation_bar.dart';
import 'package:sintonia_mobile/shared/conversations/widgets/app_conversations_page_header.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class DashboardPage extends StatelessWidget {
  DashboardPage({super.key});

  static final route = AppRoutePaths.dashboard;

  @override
  Widget build(BuildContext context) {
    return Consumer<ConversationsController>(
      builder: (context, controller, _) {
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
                            child:
                                controller.isLoading &&
                                    controller.sessions.isEmpty
                                ? Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.violet,
                                    ),
                                  )
                                : controller.sessions.isEmpty &&
                                      controller.errorMessage != null
                                ? Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(24),
                                      child: Text(
                                        controller.errorMessage!,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: AppColors.mutedText,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  )
                                : SingleChildScrollView(
                                    padding: EdgeInsets.fromLTRB(
                                      16,
                                      18,
                                      16,
                                      16,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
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
                                                      color:
                                                          AppColors.darkPurple,
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                  SizedBox(height: 4),
                                                  Text(
                                                    'Status atual das conversas',
                                                    style: TextStyle(
                                                      color:
                                                          AppColors.mutedText,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 7,
                                              ),
                                              decoration: BoxDecoration(
                                                color:
                                                    controller.isUsingDemoData
                                                    ? Color(0xFFF0EAFF)
                                                    : Color(0xFFE1F4EF),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                controller.isUsingDemoData
                                                    ? 'Dados de exemplo'
                                                    : 'Dados atualizados',
                                                style: TextStyle(
                                                  color:
                                                      controller.isUsingDemoData
                                                      ? AppColors.violet
                                                      : Color(0xFF19765F),
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (controller.errorMessage != null)
                                          Padding(
                                            padding: EdgeInsets.only(top: 12),
                                            child: Text(
                                              controller.errorMessage!,
                                              style: TextStyle(
                                                color: Color(0xFFAD3D50),
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        SizedBox(height: 16),
                                        DashboardMetricCard(
                                          key: Key('dashboard-total-card'),
                                          label: 'Todas as conversas',
                                          value: controller.countFor(null),
                                          icon: Icons.forum_outlined,
                                          backgroundColor: Color(0xFFF0EAFF),
                                          foregroundColor: Color(0xFF5635B5),
                                        ),
                                        SizedBox(height: 10),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: DashboardMetricCard(
                                                key: Key(
                                                  'dashboard-queued-card',
                                                ),
                                                label: 'Na fila',
                                                value: controller.countFor(
                                                  ConversationStatus.queue,
                                                ),
                                                icon: Icons.schedule_outlined,
                                                backgroundColor: Color(
                                                  0xFFFFF0D8,
                                                ),
                                                foregroundColor: Color(
                                                  0xFF895A0A,
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 10),
                                            Expanded(
                                              child: DashboardMetricCard(
                                                key: Key(
                                                  'dashboard-transferred-card',
                                                ),
                                                label: 'Transferido',
                                                value: controller.countFor(
                                                  ConversationStatus
                                                      .transferred,
                                                ),
                                                icon:
                                                    Icons.headset_mic_outlined,
                                                backgroundColor: Color(
                                                  0xFFECE7FA,
                                                ),
                                                foregroundColor: Color(
                                                  0xFF6845DB,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 10),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: DashboardMetricCard(
                                                key: Key(
                                                  'dashboard-expired-card',
                                                ),
                                                label: 'Expiradas',
                                                value: controller.countFor(
                                                  ConversationStatus.expired,
                                                ),
                                                icon: Icons.timer_off_outlined,
                                                backgroundColor: Color(
                                                  0xFFFBE7EA,
                                                ),
                                                foregroundColor: Color(
                                                  0xFFAD3D50,
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 10),
                                            Expanded(
                                              child: DashboardMetricCard(
                                                key: Key(
                                                  'dashboard-resolved-card',
                                                ),
                                                label: 'Encerradas',
                                                value: controller.countFor(
                                                  ConversationStatus.resolved,
                                                ),
                                                icon:
                                                    Icons.check_circle_outline,
                                                backgroundColor: Color(
                                                  0xFFE1F4EF,
                                                ),
                                                foregroundColor: Color(
                                                  0xFF19765F,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 18),
                                        DashboardStatusDistribution(
                                          queued: controller.countFor(
                                            ConversationStatus.queue,
                                          ),
                                          transferred: controller.countFor(
                                            ConversationStatus.transferred,
                                          ),
                                          unresolved: controller.countFor(
                                            ConversationStatus.unresolved,
                                          ),
                                          expired: controller.countFor(
                                            ConversationStatus.expired,
                                          ),
                                          resolved: controller.countFor(
                                            ConversationStatus.resolved,
                                          ),
                                        ),
                                        SizedBox(height: 14),
                                        const DashboardFeedbackSummary(),
                                      ],
                                    ),
                                  ),
                          ),
                          AppConversationsNavigationBar(
                            bottomInset: MediaQuery.viewPaddingOf(context)
                                .bottom,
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
      },
    );
  }
}
