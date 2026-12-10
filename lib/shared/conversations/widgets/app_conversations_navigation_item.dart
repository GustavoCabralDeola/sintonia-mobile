import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class AppConversationsNavigationItem extends StatelessWidget {
  const AppConversationsNavigationItem({
    required this.label,
    required this.icon,
    this.selected = false,
    super.key,
  });

  final String label;
  final IconData icon;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? AppColors.lightPurple : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: selected ? AppColors.violet : AppColors.whiteText,
              size: 22,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: TextStyle(
              color: AppColors.whiteText,
              fontSize: 11,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
