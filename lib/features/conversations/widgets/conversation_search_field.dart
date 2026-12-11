import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class ConversationSearchField extends StatelessWidget {
  ConversationSearchField({
    required this.controller,
    required this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      padding: EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: Color(0xFF322A49),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.search, color: AppColors.lightPurple, size: 15),
          SizedBox(width: 6),
          Expanded(
            child: TextField(
              key: Key('conversation-search-field'),
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: TextStyle(
                color: AppColors.whiteText,
                fontSize: 10,
              ),
              decoration: InputDecoration(
                hintText: 'Buscar na conversa',
                hintStyle: TextStyle(
                  color: AppColors.lightGray,
                  fontSize: 10,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                controller.clear();
                onChanged('');
              },
              child: Icon(
                Icons.close,
                color: AppColors.lightGray,
                size: 14,
              ),
            ),
        ],
      ),
    );
  }
}
