import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/shared/conversations/widgets/app_conversation_brand_mark.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class AppConversationsPageHeader extends StatelessWidget {
  AppConversationsPageHeader({
    required this.title,
    this.bottomPadding = 12,
    super.key,
  });

  final String title;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle(
      style: TextStyle(fontFamily: 'Inter'),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 18, bottomPadding),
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
                        fontVariations: [FontVariation('wght', 700)],
                      ),
                      children: [
                        TextSpan(
                          text: 'IA',
                          style: TextStyle(color: AppColors.sintoniaGreen),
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
              title,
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
    );
  }
}
