import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/features/dashboard/widgets/dashboard_status_bar.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class DashboardStatusDistribution extends StatelessWidget {
  DashboardStatusDistribution({
    required this.queued,
    required this.transferred,
    required this.unresolved,
    required this.expired,
    required this.resolved,
    super.key,
  });

  final int queued;
  final int transferred;
  final int unresolved;
  final int expired;
  final int resolved;

  @override
  Widget build(BuildContext context) {
    final total = queued + transferred + unresolved + expired + resolved;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(14, 14, 14, 13),
      decoration: BoxDecoration(
        color: AppColors.inputBackground,
        border: Border.all(color: AppColors.inputBorder),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Distribuição por status',
            style: TextStyle(
              color: AppColors.darkPurple,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 10),
          DashboardStatusBar(
            label: 'Na fila',
            value: queued,
            total: total,
            color: Color(0xFF91600A),
            background: Color(0xFFFFEBC9),
          ),
          SizedBox(height: 10),
          DashboardStatusBar(
            label: 'Transferido',
            value: transferred,
            total: total,
            color: Color(0xFF6845DB),
            background: Color(0xFFE9E2F8),
          ),
          SizedBox(height: 10),
          DashboardStatusBar(
            label: 'Não resolvida',
            value: unresolved,
            total: total,
            color: Color(0xFF6245A6),
            background: Color(0xFFE9E2F8),
          ),
          SizedBox(height: 10),
          DashboardStatusBar(
            label: 'Expiradas',
            value: expired,
            total: total,
            color: Color(0xFFAD3D50),
            background: Color(0xFFF9E2E6),
          ),
          SizedBox(height: 10),
          DashboardStatusBar(
            label: 'Encerradas',
            value: resolved,
            total: total,
            color: Color(0xFF19765F),
            background: Color(0xFFDDF2EB),
          ),
        ],
      ),
    );
  }
}
