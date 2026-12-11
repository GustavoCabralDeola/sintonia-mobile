import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class ContactsSearchField extends StatelessWidget {
  ContactsSearchField({required this.onChanged, super.key});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.inputBackground,
        border: Border.all(color: AppColors.inputBorder),
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextField(
        onChanged: onChanged,
        style: TextStyle(color: AppColors.darkPurple, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Buscar por nome ou e-mail',
          hintStyle: TextStyle(color: AppColors.mutedText, fontSize: 13),
          prefixIcon: Icon(Icons.search, color: AppColors.mutedText, size: 20),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 11),
          isDense: true,
        ),
      ),
    );
  }
}
