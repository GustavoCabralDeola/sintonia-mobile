import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/features/conversations/models/conversation_message.dart';
import 'package:sintonia_mobile/shared/conversations/widgets/app_conversation_attachment_preview.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class ConversationMessageBubble extends StatelessWidget {
  ConversationMessageBubble({required this.message, super.key});

  final ConversationMessage message;

  @override
  Widget build(BuildContext context) {
    final alignment = message.fromAgent
        ? Alignment.centerRight
        : Alignment.centerLeft;
    final background = message.fromAgent
        ? Color(0xFFECE3FA)
        : AppColors.whiteText;
    final radius = BorderRadius.only(
      topLeft: Radius.circular(15),
      topRight: Radius.circular(15),
      bottomLeft: Radius.circular(message.fromAgent ? 15 : 4),
      bottomRight: Radius.circular(message.fromAgent ? 4 : 15),
    );

    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.79,
        ),
        child: Container(
          padding: EdgeInsets.fromLTRB(14, 12, 13, 9),
          decoration: BoxDecoration(color: background, borderRadius: radius),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (message.fromAgent)
                Padding(
                  padding: EdgeInsets.only(bottom: 5),
                  child: Text(
                    'Você',
                    style: TextStyle(
                      color: AppColors.darkPurple,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (message.type == ConversationMessageType.attachment)
                AppConversationAttachmentPreview(message: message)
              else
                Text(
                  message.content,
                  style: TextStyle(
                    color: AppColors.darkPurple,
                    fontSize: 14,
                    height: 1.35,
                  ),
                ),
              SizedBox(height: 7),
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    message.timeLabel,
                    style: TextStyle(color: AppColors.mutedText, fontSize: 10),
                  ),
                  if (message.fromAgent) ...[
                    SizedBox(width: 5),
                    Icon(Icons.done_all, color: AppColors.mutedText, size: 15),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
