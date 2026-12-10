import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class AppFieldLabel extends StatelessWidget {
  const AppFieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: const TextStyle(color: AppColors.deepViolet, fontSize: 14),
  );
}
