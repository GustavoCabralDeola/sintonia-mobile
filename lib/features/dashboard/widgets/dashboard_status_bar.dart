import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class DashboardStatusBar extends StatelessWidget {
  DashboardStatusBar({
    required this.label,
    required this.value,
    required this.total,
    required this.color,
    required this.background,
    super.key,
  });

  final String label;
  final int value;
  final int total;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final fraction = total == 0 ? 0.0 : value / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: AppColors.darkPurple,
                  fontSize: 12,
                ),
              ),
            ),
            Text(
              value.toString(),
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 6,
            color: color,
            backgroundColor: background,
          ),
        ),
      ],
    );
  }
}
