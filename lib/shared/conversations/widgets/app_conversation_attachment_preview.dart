import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/features/conversations/models/conversation_message.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class AppConversationAttachmentPreview extends StatelessWidget {
  AppConversationAttachmentPreview({required this.message, super.key});

  final ConversationMessage message;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.sizeOf(context).width * 0.62,
      child: Row(
        children: [
          Container(
            width: 31,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.violet,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'PDF',
              style: TextStyle(
                color: AppColors.whiteText,
                fontSize: 8,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(width: 8),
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
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  message.attachmentDetails ?? '',
                  style: TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 8,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 7),
          Icon(
            Icons.download_outlined,
            color: AppColors.violet,
            size: 16,
          ),
        ],
      ),
    );
  }
}
