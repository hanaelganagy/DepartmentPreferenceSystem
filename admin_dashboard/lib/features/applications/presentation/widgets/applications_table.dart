import 'package:admin_dashboard/core/theme/app_colors.dart';
import 'package:admin_dashboard/features/applications/data/models/application_model.dart';
import 'package:admin_dashboard/features/applications/presentation/widgets/application_status_badge.dart';
import 'package:flutter/material.dart';

class ApplicationsTable extends StatelessWidget {
  final List<ApplicationModel> applications;

  const ApplicationsTable({super.key, required this.applications});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFC)),
        headingRowHeight: 50,
        dataRowMinHeight: 56,
        dataRowMaxHeight: 60,
        columnSpacing: 48,
        horizontalMargin: 18,
        dividerThickness: 0.7,
        border: const TableBorder(
          horizontalInside: BorderSide(color: AppColors.border, width: 0.7),
        ),
        headingTextStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        dataTextStyle: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 13,
        ),
        columns: const [
          DataColumn(label: SizedBox(width: 295, child: Text('Student'))),
          DataColumn(label: SizedBox(width: 200, child: Text('University ID'))),
          DataColumn(label: SizedBox(width: 95, child: Text('GPA'))),
          DataColumn(label: SizedBox(width: 170, child: Text('Status'))),
          DataColumn(label: SizedBox(width: 220, child: Text('Preferences'))),
        ],
        rows: applications.map((application) {
          return DataRow(
            cells: [
              DataCell(
                SizedBox(
                  width: 295,
                  child: Text(
                    application.fullName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              DataCell(
                SizedBox(width: 200, child: Text(application.universityId)),
              ),
              DataCell(
                SizedBox(
                  width: 95,
                  child: Text(application.cumulativeGpa.toStringAsFixed(2)),
                ),
              ),
              DataCell(
                SizedBox(
                  width: 170,
                  child: ApplicationStatusBadge(status: application.status),
                ),
              ),
              DataCell(
                SizedBox(
                  width: 220,
                  child: Text(
                    application.preferences,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
