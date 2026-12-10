import 'package:material_ui/material_ui.dart';

class AppConversationStatusChip extends StatelessWidget {
  const AppConversationStatusChip({
    required this.label,
    required this.count,
    required this.color,
    required this.background,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final int count;
  final Color color;
  final Color background;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(14),
          border: selected
              ? Border.all(color: color.withValues(alpha: 0.25))
              : null,
        ),
        child: Text(
          '$label $count',
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
