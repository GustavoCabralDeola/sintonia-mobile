import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/features/conversations/models/conversation_session.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class AppConversationCard extends StatelessWidget {
  AppConversationCard({
    required this.session,
    this.onTap,
    super.key,
  });

  final ConversationSession session;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (session.status) {
      ConversationStatus.queue => Color(0xFF956A16),
      ConversationStatus.transferred => Color(0xFF6845DB),
      ConversationStatus.unresolved => AppColors.violet,
      ConversationStatus.resolved => Color(0xFF19765F),
      ConversationStatus.expired => Color(0xFFAC4551),
    };
    final teamAndStatus = session.team == null || session.team!.isEmpty
        ? session.status.label
        : '${session.team} • ${session.status.label}';

    return Material(
      color: Color(0xFFFCFBFD),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Color(0xFFF0EDF4)),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: Color(0xFFEAE5FB),
            child: Text(
              session.initials,
              style: TextStyle(
                color: AppColors.darkPurple,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(width: 12),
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
                        style: TextStyle(
                          color: AppColors.darkPurple,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      session.timeLabel,
                      style: TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 5),
                Text(
                  session.lastMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12,
                  ),
                ),
                SizedBox(height: 5),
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
                        constraints: BoxConstraints(
                          minWidth: 20,
                          minHeight: 20,
                        ),
                        alignment: Alignment.center,
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: AppColors.violet,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          session.unreadCount.toString(),
                          style: TextStyle(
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
        ),
      ),
    );
  }
}
