import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sintonia_mobile/core/routes/app_route_paths.dart';
import 'package:sintonia_mobile/features/conversations/controllers/conversations_controller.dart';
import 'package:sintonia_mobile/features/conversations/pages/conversation_detail_page.dart';
import 'package:sintonia_mobile/features/conversations/models/conversation_session.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

import '../../../shared/conversations/widgets/app_conversation_list.dart';
import '../../../shared/conversations/widgets/app_conversation_status_chip.dart';
import '../../../shared/conversations/widgets/app_conversations_navigation_bar.dart';
import '../../../shared/conversations/widgets/app_conversations_page_header.dart';

class ConversationsPage extends StatelessWidget {
  ConversationsPage({super.key});

  static String route = AppRoutePaths.conversations;

  @override
  Widget build(BuildContext context) {
    return Consumer<ConversationsController>(
      builder: (context, controller, child) {
        return Scaffold(
          backgroundColor: AppColors.deepViolet,
          body: SafeArea(
            bottom: false,
            child: DefaultTextStyle(
              style: TextStyle(fontFamily: 'Inter'),
              child: Column(
                children: [
                  AppConversationsPageHeader(
                    title: 'Conversas',
                    bottomPadding: 20,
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
                          Padding(
                            padding: EdgeInsets.fromLTRB(16, 14, 16, 9),
                            child: Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    key: Key('conversations-tab'),
                                    onTap: () =>
                                        controller.selectHumanSupport(false),
                                    borderRadius: BorderRadius.circular(14),
                                    child: Container(
                                      height: 42,
                                      decoration: BoxDecoration(
                                        color: controller
                                                .isHumanSupportSelected
                                            ? Color(0xFFF3F1F6)
                                            : AppColors.violet,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.chat_bubble_outline,
                                            color: controller
                                                    .isHumanSupportSelected
                                                ? AppColors.darkPurple
                                                : AppColors.whiteText,
                                            size: 18,
                                          ),
                                          SizedBox(width: 7),
                                          Text(
                                            'Conversas',
                                            style: TextStyle(
                                              color: controller
                                                      .isHumanSupportSelected
                                                  ? AppColors.darkPurple
                                                  : AppColors.whiteText,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          SizedBox(width: 7),
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 5,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: controller
                                                      .isHumanSupportSelected
                                                  ? AppColors.violet.withValues(
                                                      alpha: 0.12,
                                                    )
                                                  : AppColors.whiteText
                                                      .withValues(alpha: 0.2),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              controller.sessions.length
                                                  .toString(),
                                              style: TextStyle(
                                                color: controller
                                                        .isHumanSupportSelected
                                                    ? AppColors.violet
                                                    : AppColors.whiteText,
                                                fontSize: 10,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 9),
                                Expanded(
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      InkWell(
                                        key: Key('human-support-tab'),
                                        onTap:
                                            controller.canOpenHumanSupport
                                            ? () => controller
                                                  .selectHumanSupport(true)
                                            : null,
                                        borderRadius: BorderRadius.circular(14),
                                        child: Container(
                                          height: 42,
                                          decoration: BoxDecoration(
                                            color: controller
                                                    .isHumanSupportSelected
                                                ? AppColors.violet
                                                : Color(0xFFF3F1F6),
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.headset_mic_outlined,
                                                color: controller
                                                        .isHumanSupportSelected
                                                    ? AppColors.whiteText
                                                    : controller
                                                          .canOpenHumanSupport
                                                    ? AppColors.darkPurple
                                                    : AppColors.mutedText,
                                                size: 18,
                                              ),
                                              SizedBox(width: 7),
                                              Flexible(
                                                child: Text(
                                                  'Suporte Técnico Humano',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    color: controller
                                                            .isHumanSupportSelected
                                                        ? AppColors.whiteText
                                                        : controller
                                                              .canOpenHumanSupport
                                                        ? AppColors.darkPurple
                                                        : AppColors.mutedText,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      if (controller.transferredCount > 0)
                                        Positioned(
                                          top: -6,
                                          right: 6,
                                          child: Container(
                                              key: Key(
                                                'transferred-count-badge',
                                              ),
                                              width: 20,
                                              height: 20,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                color: Color(0xFFE44856),
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: AppColors.whiteText,
                                                  width: 2,
                                                ),
                                              ),
                                              child: Text(
                                                controller.transferredCount > 99
                                                    ? '99+'
                                                    : controller
                                                          .transferredCount
                                                          .toString(),
                                                style: TextStyle(
                                                  color: AppColors.whiteText,
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.fromLTRB(16, 3, 16, 10),
                            child: Container(
                              height: 46,
                              decoration: BoxDecoration(
                                color: AppColors.inputBackground,
                                border: Border.all(
                                  color: AppColors.inputBorder,
                                ),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: TextField(
                                onChanged: controller.setSearchQuery,
                                style: TextStyle(
                                  color: AppColors.darkPurple,
                                  fontSize: 14,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Pesquisar ou iniciar conversa',
                                  hintStyle: TextStyle(
                                    color: AppColors.mutedText,
                                    fontSize: 14,
                                  ),
                                  prefixIcon: Icon(
                                    Icons.search,
                                    color: AppColors.mutedText,
                                    size: 21,
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: 11,
                                  ),
                                  isDense: true,
                                ),
                              ),
                            ),
                          ),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              children: [
                                AppConversationStatusChip(
                                  label: 'Todas',
                                  count: controller.countFor(null),
                                  color: AppColors.violet,
                                  background: Color(0xFFEAE2FF),
                                  selected: controller.selectedStatus == null,
                                  onTap: () => controller.selectStatus(null),
                                ),
                                SizedBox(width: 8),
                                AppConversationStatusChip(
                                  label: 'Na fila',
                                  count: controller.countFor(
                                    ConversationStatus.queue,
                                  ),
                                  color: Color(0xFF8A651A),
                                  background: Color(0xFFFFF1D2),
                                  selected:
                                      controller.selectedStatus ==
                                      ConversationStatus.queue,
                                  onTap: () => controller.selectStatus(
                                    ConversationStatus.queue,
                                  ),
                                ),
                                SizedBox(width: 8),
                                AppConversationStatusChip(
                                  key: Key('status-transferred'),
                                  label: 'Transferido',
                                  count: controller.countFor(
                                    ConversationStatus.transferred,
                                  ),
                                  color: Color(0xFF6845DB),
                                  background: Color(0xFFEDE8FA),
                                  selected:
                                      controller.selectedStatus ==
                                      ConversationStatus.transferred,
                                  onTap: () => controller.selectStatus(
                                    ConversationStatus.transferred,
                                  ),
                                ),
                                SizedBox(width: 8),
                                AppConversationStatusChip(
                                  label: 'Expiradas',
                                  count: controller.countFor(
                                    ConversationStatus.expired,
                                  ),
                                  color: Color(0xFFAC4551),
                                  background: Color(0xFFFCE6E8),
                                  selected:
                                      controller.selectedStatus ==
                                      ConversationStatus.expired,
                                  onTap: () => controller.selectStatus(
                                    ConversationStatus.expired,
                                  ),
                                ),
                                SizedBox(width: 8),
                                AppConversationStatusChip(
                                  key: Key('status-closed'),
                                  label: 'Encerradas',
                                  count: controller.countFor(
                                    ConversationStatus.resolved,
                                  ),
                                  color: Color(0xFF19765F),
                                  background: Color(0xFFE0F3EC),
                                  selected:
                                      controller.selectedStatus ==
                                      ConversationStatus.resolved,
                                  onTap: () => controller.selectStatus(
                                    ConversationStatus.resolved,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (controller.isUsingDemoData)
                            Padding(
                              padding: EdgeInsets.fromLTRB(18, 0, 18, 8),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    size: 14,
                                    color: AppColors.mutedText,
                                  ),
                                  SizedBox(width: 5),
                                  Text(
                                    'Conversas de demonstração',
                                    style: TextStyle(
                                      color: AppColors.mutedText,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          Expanded(
                            child: AppConversationList(
                              controller: controller,
                              onSessionTap: (session) {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (context) =>
                                        ConversationDetailPage(
                                          session: session,
                                        ),
                                  ),
                                );
                              },
                            ),
                          ),
                          AppConversationsNavigationBar(
                            bottomInset: MediaQuery.viewPaddingOf(context)
                                .bottom,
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
