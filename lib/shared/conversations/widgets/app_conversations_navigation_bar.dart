import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/core/routes/app_route_paths.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

import 'app_conversations_navigation_item.dart';

class AppConversationsNavigationBar extends StatelessWidget {
  AppConversationsNavigationBar({
    required this.bottomInset,
    this.selectedLabel = 'Conversas',
    this.onItemSelected,
    super.key,
  });

  final double bottomInset;
  final String selectedLabel;
  final ValueChanged<String>? onItemSelected;

  void _handleSelection(BuildContext context, String label) {
    if (onItemSelected != null) {
      onItemSelected!(label);
      return;
    }

    final route = switch (label) {
      'Conversas' => AppRoutePaths.conversations,
      'Contatos' => AppRoutePaths.contacts,
      'Dashboard' => AppRoutePaths.dashboard,
      'Conta' => AppRoutePaths.account,
      _ => null,
    };
    if (route != null && label != selectedLabel) {
      Navigator.of(context).pushReplacementNamed(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(16, 10, 16, bottomInset + 10),
      padding: EdgeInsets.symmetric(vertical: 11, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.deepViolet,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          AppConversationsNavigationItem(
            label: 'Conversas',
            icon: Icons.chat_bubble_outline,
            selected: selectedLabel == 'Conversas',
            onTap: () => _handleSelection(context, 'Conversas'),
          ),
          AppConversationsNavigationItem(
            label: 'Contatos',
            icon: Icons.people_outline,
            selected: selectedLabel == 'Contatos',
            onTap: () => _handleSelection(context, 'Contatos'),
          ),
          AppConversationsNavigationItem(
            label: 'Dashboard',
            icon: Icons.grid_view_outlined,
            selected: selectedLabel == 'Dashboard',
            onTap: () => _handleSelection(context, 'Dashboard'),
          ),
          AppConversationsNavigationItem(
            label: 'Conta',
            icon: Icons.person_outline,
            selected: selectedLabel == 'Conta',
            onTap: () => _handleSelection(context, 'Conta'),
          ),
        ],
      ),
    );
  }
}
