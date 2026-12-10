import 'package:admin_dashboard/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class ApplicationsFilterBar extends StatelessWidget {
  final TextEditingController searchController;
  final String selectedStatus;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onStatusChanged;

  const ApplicationsFilterBar({
    super.key,
    required this.searchController,
    required this.selectedStatus,
    required this.onSearchChanged,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 650;

          final searchField = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Search by Name or University ID',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 46,
                child: TextField(
                  controller: searchController,
                  onChanged: onSearchChanged,
                  decoration: const InputDecoration(
                    hintText: 'Search name or University ID...',
                    prefixIcon: Icon(Icons.search, size: 20),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
            ],
          );

          final statusFilter = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Application status',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, constraints) {
                  return MenuAnchor(
                    alignmentOffset: const Offset(0, 4),

                    style: MenuStyle(
                      backgroundColor: const WidgetStatePropertyAll(
                        AppColors.white,
                      ),
                      elevation: const WidgetStatePropertyAll(4),

                      minimumSize: WidgetStatePropertyAll(
                        Size(constraints.maxWidth, 0),
                      ),

                      maximumSize: WidgetStatePropertyAll(
                        Size(constraints.maxWidth, 250),
                      ),

                      padding: const WidgetStatePropertyAll(
                        EdgeInsets.symmetric(vertical: 4),
                      ),

                      shape: WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),

                    menuChildren: [
                      for (final status in [
                        'All statuses',
                        'Confirmed',
                        'Draft',
                        'Not Started',
                      ])
                        MenuItemButton(
                          onPressed: () => onStatusChanged(status),
                          style: ButtonStyle(
                            backgroundColor: WidgetStateProperty.resolveWith(
                              (states) => status == selectedStatus
                                  ? const Color(0xFF777777)
                                  : AppColors.white,
                            ),
                            foregroundColor: WidgetStateProperty.resolveWith(
                              (states) => status == selectedStatus
                                  ? AppColors.white
                                  : AppColors.textPrimary,
                            ),
                            minimumSize: const WidgetStatePropertyAll(
                              Size(double.infinity, 40),
                            ),
                          ),
                          child: SizedBox(
                            width: constraints.maxWidth - 32,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(status),
                            ),
                          ),
                        ),
                    ],
                    builder: (context, controller, child) {
                      return SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: OutlinedButton(
                          onPressed: () {
                            controller.isOpen
                                ? controller.close()
                                : controller.open();
                          },
                          style: OutlinedButton.styleFrom(
                            backgroundColor: AppColors.white,
                            foregroundColor: AppColors.textPrimary,
                            side: BorderSide(
                              color: controller.isOpen
                                  ? AppColors.primary
                                  : AppColors.border,
                              width: controller.isOpen ? 1.5 : 1,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  selectedStatus,
                                  textAlign: TextAlign.start,
                                ),
                              ),
                              const Icon(Icons.keyboard_arrow_down),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          );

          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: searchField),
                const SizedBox(width: 16),
                Expanded(flex: 1, child: statusFilter),
              ],
            );
          }

          return Column(
            children: [searchField, const SizedBox(height: 16), statusFilter],
          );
        },
      ),
    );
  }
}
