import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sintonia_mobile/features/conversations/controllers/conversations_controller.dart';
import 'package:sintonia_mobile/features/conversations/models/conversation_session.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

import '../../../shared/conversations/widgets/app_conversation_brand_mark.dart';
import '../../../shared/conversations/widgets/app_conversation_list.dart';
import '../../../shared/conversations/widgets/app_conversation_status_chip.dart';
import '../../../shared/conversations/widgets/app_conversations_navigation_bar.dart';

class ConversationsPage extends StatelessWidget {
  ConversationsPage({super.key});

  static String route = '/conversations';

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
                  Padding(
                    padding: EdgeInsets.fromLTRB(20, 16, 18, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            AppConversationBrandMark(),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text.rich(
                                TextSpan(
                                  text: 'Sinton',
                                  style: TextStyle(
                                    color: AppColors.whiteText,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20,
                                    fontVariations: [
                                      FontVariation('wght', 700),
                                    ],
                                  ),
                                  children: [
                                    TextSpan(
                                      text: 'IA',
                                      style: TextStyle(
                                        color: AppColors.sintoniaGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Icon(
                              Icons.notifications_none,
                              color: AppColors.whiteText,
                              size: 25,
                            ),
                            SizedBox(width: 20),
                            Icon(
                              Icons.more_vert,
                              color: AppColors.whiteText,
                              size: 25,
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        Text(
                          'P A I N E L  D O  A T E N D E N T E',
                          style: TextStyle(
                            color: AppColors.lightPurple,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.6,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Conversas',
                          style: TextStyle(
                            color: AppColors.whiteText,
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            fontVariations: [FontVariation('wght', 700)],
                          ),
                        ),
                      ],
                    ),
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
                                  child: Container(
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: AppColors.violet,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.chat_bubble_outline,
                                          color: AppColors.whiteText,
                                          size: 18,
                                        ),
                                        SizedBox(width: 7),
                                        Text(
                                          'Conversas',
                                          style: TextStyle(
                                            color: AppColors.whiteText,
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
                                            color: AppColors.whiteText
                                                .withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            controller.sessions.length
                                                .toString(),
                                            style: TextStyle(
                                              color: AppColors.whiteText,
                                              fontSize: 10,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(width: 9),
                                Expanded(
                                  child: Container(
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: Color(0xFFF3F1F6),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.headset_mic_outlined,
                                          color: AppColors.darkPurple,
                                          size: 18,
                                        ),
                                        SizedBox(width: 7),
                                        Flexible(
                                          child: Text(
                                            'Suporte Técnico Humano',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: AppColors.darkPurple,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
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
                                  label: 'Não resolvidas',
                                  count: controller.countFor(
                                    ConversationStatus.unresolved,
                                  ),
                                  color: Color(0xFF6550A5),
                                  background: Color(0xFFEDE8FA),
                                  selected:
                                      controller.selectedStatus ==
                                      ConversationStatus.unresolved,
                                  onTap: () => controller.selectStatus(
                                    ConversationStatus.unresolved,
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
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.fromLTRB(18, 13, 14, 11),
                            child: Row(
                              children: [
                                Text(
                                  'Atendente',
                                  style: TextStyle(
                                    color: AppColors.mutedText,
                                    fontSize: 12,
                                  ),
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Todos os atendentes',
                                    style: TextStyle(
                                      color: AppColors.darkPurple,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.unfold_more,
                                  color: AppColors.mutedText,
                                  size: 19,
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.fromLTRB(18, 0, 18, 12),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.archive_outlined,
                                  color: AppColors.mutedText,
                                  size: 18,
                                ),
                                SizedBox(width: 7),
                                Text(
                                  'Arquivadas',
                                  style: TextStyle(
                                    color: AppColors.mutedText,
                                    fontSize: 12,
                                  ),
                                ),
                                Spacer(),
                                Icon(
                                  Icons.check_circle_outline,
                                  color: AppColors.mutedText,
                                  size: 18,
                                ),
                                SizedBox(width: 7),
                                Text(
                                  'Encerradas',
                                  style: TextStyle(
                                    color: AppColors.mutedText,
                                    fontSize: 12,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Text(
                                  controller
                                      .countFor(ConversationStatus.resolved)
                                      .toString(),
                                  style: TextStyle(
                                    color: Color(0xFF19765F),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: AppConversationList(controller: controller),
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
