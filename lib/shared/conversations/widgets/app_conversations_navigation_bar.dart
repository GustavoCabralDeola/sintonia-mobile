import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

import 'app_conversations_navigation_item.dart';

class AppConversationsNavigationBar extends StatelessWidget {
  const AppConversationsNavigationBar({required this.bottomInset, super.key});

  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(16, 10, 16, bottomInset + 10),
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.deepViolet,
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Row(
        children: [
          AppConversationsNavigationItem(
            label: 'Conversas',
            icon: Icons.chat_bubble_outline,
            selected: true,
          ),
          AppConversationsNavigationItem(
            label: 'Contatos',
            icon: Icons.people_outline,
          ),
          AppConversationsNavigationItem(
            label: 'Dashboard',
            icon: Icons.grid_view_outlined,
          ),
          AppConversationsNavigationItem(
            label: 'Conta',
            icon: Icons.person_outline,
          ),
        ],
      ),
    );
  }
}
