import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class AppConversationHeaderTag extends StatelessWidget {
  AppConversationHeaderTag({
    required this.icon,
    required this.label,
    super.key,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: Color(0xFF322A49),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.lightPurple, size: 10),
          SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(color: AppColors.whiteText, fontSize: 9),
          ),
        ],
      ),
    );
  }
}
