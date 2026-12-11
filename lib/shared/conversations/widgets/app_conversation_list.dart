import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/features/conversations/controllers/conversations_controller.dart';
import 'package:sintonia_mobile/features/conversations/models/conversation_session.dart';
import 'package:sintonia_mobile/shared/conversations/cards/app_conversation_card.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class AppConversationList extends StatelessWidget {
  AppConversationList({
    required this.controller,
    this.onSessionTap,
    super.key,
  });

  final ConversationsController controller;
  final ValueChanged<ConversationSession>? onSessionTap;

  @override
  Widget build(BuildContext context) {
    if (controller.isLoading) {
      return Center(
        child: CircularProgressIndicator(color: AppColors.violet),
      );
    }

    if (controller.errorMessage case final message?) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.mutedText,
                  fontSize: 14,
                ),
              ),
              SizedBox(height: 8),
              TextButton(
                onPressed: controller.loadSessions,
                child: Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    final sessions = controller.visibleSessions;
    if (sessions.isEmpty) {
      return Center(
        child: Text(
          controller.sessions.isEmpty
              ? 'Nenhuma conversa encontrada.'
              : 'Nenhuma conversa corresponde à pesquisa.',
          style: TextStyle(color: AppColors.mutedText, fontSize: 14),
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
      itemCount: sessions.length,
      separatorBuilder: (context, index) => SizedBox(height: 10),
      itemBuilder: (context, index) {
        final session = sessions[index];
        return AppConversationCard(
          key: ValueKey(session.sessionId),
          session: session,
          onTap: onSessionTap == null ? null : () => onSessionTap!(session),
        );
      },
    );
  }
}
