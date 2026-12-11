import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/features/conversations/models/conversation_session.dart';
import 'package:sintonia_mobile/features/conversations/widgets/conversation_search_field.dart';
import 'package:sintonia_mobile/shared/conversations/widgets/app_conversation_header_tag.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class ConversationDetailHeader extends StatelessWidget {
  ConversationDetailHeader({
    required this.session,
    required this.onBack,
    required this.onFinalize,
    required this.searchController,
    required this.onSearchChanged,
    required this.isFavorite,
    required this.onFavorite,
    super.key,
  });

  final ConversationSession session;
  final VoidCallback onBack;
  final VoidCallback onFinalize;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final bool isFavorite;
  final VoidCallback onFavorite;

  String get _elapsedLabel {
    final minutes = DateTime.now().difference(session.updatedAt).inMinutes;
    return minutes < 1 ? 'Agora' : '$minutes min';
  }

  @override
  Widget build(BuildContext context) {
    final protocol = session.protocol ?? session.sessionId;
    return Container(
      color: AppColors.deepViolet,
      padding: EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onBack,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.arrow_back_ios_new,
                  color: AppColors.whiteText,
                  size: 17,
                ),
              ),
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.violet,
                child: Text(
                  session.initials,
                  style: TextStyle(
                    color: AppColors.whiteText,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            session.customerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.whiteText,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(width: 4),
                        IconButton(
                          onPressed: onFavorite,
                          padding: EdgeInsets.zero,
                          constraints: BoxConstraints.tightFor(
                            width: 20,
                            height: 20,
                          ),
                          icon: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: Color(0xFFF19AAE),
                            size: 13,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2),
                    Text(
                      'WhatsApp · $protocol',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.lightGray,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(left: 30, top: 2, bottom: 7),
            child: Row(
              children: [
                AppConversationHeaderTag(
                  icon: Icons.groups_outlined,
                  label: session.team ?? 'Comercial',
                ),
                SizedBox(width: 6),
                AppConversationHeaderTag(icon: Icons.schedule, label: _elapsedLabel),
                Spacer(),
                Text.rich(
                  TextSpan(
                    text: 'Sinton',
                    style: TextStyle(
                      color: AppColors.whiteText,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                    children: [
                      TextSpan(
                        text: 'IA',
                        style: TextStyle(color: AppColors.sintoniaGreen),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              Expanded(
                flex: 7,
                child: ConversationSearchField(
                  controller: searchController,
                  onChanged: onSearchChanged,
                ),
              ),
              SizedBox(width: 6),
              Expanded(
                flex: 3,
                child: ElevatedButton.icon(
                  onPressed: onFinalize,
                  icon: Icon(Icons.cancel_outlined, size: 14),
                  label: Text('Finalizar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.violet,
                    foregroundColor: AppColors.whiteText,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.fromHeight(29),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
