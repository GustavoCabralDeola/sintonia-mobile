import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/features/conversations/models/conversation_session.dart';
import 'package:sintonia_mobile/features/conversations/widgets/conversation_search_field.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class ConversationDetailHeader extends StatelessWidget {
  ConversationDetailHeader({
    required this.session,
    required this.onBack,
    required this.onFinalize,
    required this.searchController,
    required this.onSearchChanged,
    super.key,
  });

  final ConversationSession session;
  final VoidCallback onBack;
  final VoidCallback onFinalize;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  @override
  Widget build(BuildContext context) {
    final protocol = session.protocol ?? session.sessionId;
    return Container(
      color: AppColors.deepViolet,
      padding: EdgeInsets.fromLTRB(12, 7, 12, 10),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: Icon(
                  Icons.arrow_back_ios_new,
                  color: AppColors.whiteText,
                  size: 21,
                ),
              ),
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.violet,
                child: Text(
                  session.initials,
                  style: TextStyle(
                    color: AppColors.whiteText,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.whiteText,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'WhatsApp · $protocol',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.lightGray,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: session.isClosed ? 1 : 7,
                child: ConversationSearchField(
                  controller: searchController,
                  onChanged: onSearchChanged,
                ),
              ),
              if (!session.isClosed) ...[
                SizedBox(width: 6),
                Expanded(
                  flex: 3,
                  child: ElevatedButton.icon(
                    onPressed: onFinalize,
                    icon: Icon(Icons.cancel_outlined, size: 17),
                    label: Text('Finalizar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.violet,
                      foregroundColor: AppColors.whiteText,
                      elevation: 0,
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      minimumSize: Size.fromHeight(38),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      textStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
