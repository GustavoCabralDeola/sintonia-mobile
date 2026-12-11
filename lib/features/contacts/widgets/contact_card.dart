import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/features/contacts/models/contact.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class ContactCard extends StatelessWidget {
  ContactCard({
    required this.contact,
    required this.colorIndex,
    this.onDelete,
    super.key,
  });

  final Contact contact;
  final int colorIndex;

  /// Toque longo no card: excluir o contato.
  final VoidCallback? onDelete;

  static final _avatarColors = [
    (Color(0xFFEAE5F8), Color(0xFF6950B5)),
    (Color(0xFFF7E4EB), Color(0xFF87475E)),
    (Color(0xFFDDF3EC), Color(0xFF137A66)),
    (Color(0xFFE1EBF7), Color(0xFF234A79)),
    (Color(0xFFFFF0D8), Color(0xFFA96200)),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = _avatarColors[colorIndex % _avatarColors.length];
    return GestureDetector(
      onLongPress: onDelete,
      child: Container(
        padding: EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: AppColors.inputBackground,
          border: Border.all(color: AppColors.inputBorder),
          borderRadius: BorderRadius.circular(17),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.$1,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                contact.initials,
                style: TextStyle(
                  color: colors.$2,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.darkPurple,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    contact.phone == null
                        ? contact.email
                        : contact.email.isEmpty
                        ? '+${contact.phone}'
                        : '${contact.email} · +${contact.phone}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: AppColors.mutedText, fontSize: 12),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8),
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Color(0xFFEFE9FF),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                Icons.chat_bubble_outline,
                color: AppColors.violet,
                size: 17,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
