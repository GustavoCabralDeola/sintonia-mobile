import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/features/conversations/models/conversation_message.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class AppConversationAttachmentPreview extends StatelessWidget {
  AppConversationAttachmentPreview({required this.message, super.key});

  final ConversationMessage message;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.sizeOf(context).width * 0.66,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.violet,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'PDF',
              style: TextStyle(
                color: AppColors.whiteText,
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.attachmentName ?? 'Arquivo',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.darkPurple,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  message.attachmentDetails ?? '',
                  style: TextStyle(color: AppColors.mutedText, fontSize: 10),
                ),
              ],
            ),
          ),
          SizedBox(width: 9),
          Icon(Icons.download_outlined, color: AppColors.violet, size: 19),
        ],
      ),
    );
  }
}
