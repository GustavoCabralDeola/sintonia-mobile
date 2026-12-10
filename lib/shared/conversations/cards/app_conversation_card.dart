import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/features/conversations/models/conversation_session.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class AppConversationCard extends StatelessWidget {
  const AppConversationCard({required this.session, super.key});

  final ConversationSession session;

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (session.status) {
      ConversationStatus.queue => const Color(0xFF956A16),
      ConversationStatus.unresolved => AppColors.violet,
      ConversationStatus.resolved => const Color(0xFF19765F),
      ConversationStatus.expired => const Color(0xFFAC4551),
    };
    final teamAndStatus = session.team == null || session.team!.isEmpty
        ? session.status.label
        : '${session.team} • ${session.status.label}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFCFBFD),
        border: Border.all(color: const Color(0xFFF0EDF4)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: const Color(0xFFEAE5FB),
            child: Text(
              session.initials,
              style: const TextStyle(
                color: AppColors.darkPurple,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        session.customerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.darkPurple,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      session.timeLabel,
                      style: const TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  session.lastMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        teamAndStatus,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (session.unreadCount > 0)
                      Container(
                        constraints: const BoxConstraints(
                          minWidth: 20,
                          minHeight: 20,
                        ),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: AppColors.violet,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          session.unreadCount.toString(),
                          style: const TextStyle(
                            color: AppColors.whiteText,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
