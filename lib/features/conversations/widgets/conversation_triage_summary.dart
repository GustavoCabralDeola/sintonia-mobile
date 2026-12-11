import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/features/conversations/models/conversation_session.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class ConversationTriageSummary extends StatelessWidget {
  const ConversationTriageSummary({required this.session, super.key});

  final ConversationSession session;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.fromLTRB(14, 14, 14, 16),
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.whiteText,
        border: Border.all(color: Color(0xFFEAE5F0)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Resumo da triagem',
            style: TextStyle(
              color: AppColors.darkPurple,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 7),
          Text(
            session.triageSummary ?? 'Resumo não disponível.',
            style: TextStyle(
              color: AppColors.darkPurple,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          SizedBox(height: 11),
          Wrap(
            spacing: 8,
            runSpacing: 7,
            children: [
              _TriageAttribute(
                icon: Icons.mood_outlined,
                label: 'Sentimento',
                value: _formatValue(session.sentiment),
              ),
              _TriageAttribute(
                icon: Icons.priority_high,
                label: 'Urgência',
                value: _formatValue(session.urgency),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatValue(String? value) {
    final normalized = value?.trim().replaceAll('_', ' ').toLowerCase();
    if (normalized == null || normalized.isEmpty) return 'Não informado';
    switch (normalized) {
      case 'positive':
      case 'positivo':
        return 'Positivo';
      case 'negative':
      case 'negativo':
        return 'Negativo';
      case 'neutral':
      case 'neutro':
        return 'Neutro';
      case 'low':
      case 'baixa':
      case 'baixo':
        return 'Baixa';
      case 'medium':
      case 'média':
      case 'media':
      case 'médio':
      case 'medio':
        return 'Média';
      case 'high':
      case 'alta':
      case 'alto':
        return 'Alta';
      case 'urgent':
      case 'urgente':
        return 'Urgente';
      case 'critical':
      case 'crítica':
      case 'critica':
        return 'Crítica';
    }
    return normalized[0].toUpperCase() + normalized.substring(1);
  }
}

class _TriageAttribute extends StatelessWidget {
  const _TriageAttribute({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: Color(0xFFF3F0F8),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.violet),
          SizedBox(width: 5),
          Text(
            '$label: $value',
            style: TextStyle(
              color: AppColors.darkPurple,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
