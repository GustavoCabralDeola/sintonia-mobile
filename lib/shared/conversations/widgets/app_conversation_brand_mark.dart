import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class AppConversationBrandMark extends StatelessWidget {
  const AppConversationBrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 26,
      height: 26,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 5,
            height: 13,
            decoration: BoxDecoration(
              color: AppColors.sintoniaBlue,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 3),
          Container(
            width: 5,
            height: 22,
            decoration: BoxDecoration(
              color: AppColors.sintoniaGreen,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 3),
          Container(
            width: 5,
            height: 17,
            decoration: BoxDecoration(
              color: AppColors.sintoniaBlue,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
      ),
    );
  }
}
