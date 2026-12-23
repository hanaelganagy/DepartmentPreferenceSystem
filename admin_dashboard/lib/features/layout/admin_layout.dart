import 'package:admin_dashboard/features/allocation/presentation/screens/allocation_screen.dart';
import 'package:admin_dashboard/features/results/data/repository/results_repository.dart';
import 'package:admin_dashboard/features/results/presentation/cubit/results_cubit.dart';
import 'package:admin_dashboard/features/results/presentation/screens/results_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/networking/api_service.dart';
import '../../core/theme/app_colors.dart';

// Authentication
import '../auth/cubit/admin_auth_cubit.dart';

// Registration
import '../registration/cubit/registration_cubit.dart';
import '../registration/repository/registration_repository.dart';
import '../registration/screens/registration_screen.dart';

// Dashboard
import '../dashboard/cubit/dashboard_cubit.dart';
import '../dashboard/repository/dashboard_repository.dart';
import '../dashboard/screens/dashboard_screen.dart';

// Students
import '../students/cubit/students_cubit.dart';
import '../students/repository/students_repository.dart';
import '../students/screens/students_screen.dart';

// Applications
import '../applications/presentation/cubit/application_cubit.dart';
import 'package:admin_dashboard/features/applications/data/repository/application_repository.dart';
import 'package:admin_dashboard/features/applications/presentation/screens/application_screen.dart';

// Allocation
import 'package:admin_dashboard/features/allocation/data/repository/allocation_repository.dart';
import 'package:admin_dashboard/features/allocation/presentation/cubit/allocation_cubit.dart';
// Layout Widgets
import 'widgets/admin_header.dart';
import 'widgets/admin_sidebar.dart';

class AdminLayout extends StatelessWidget {
  final String adminName;

  const AdminLayout({super.key, required this.adminName});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RegistrationCubit>(
      create: (context) =>
          RegistrationCubit(RegistrationRepository(context.read<ApiService>()))
            ..getStatus(),
      child: _AdminLayoutBody(adminName: adminName),
    );
  }
}

class _AdminLayoutBody extends StatefulWidget {
  final String adminName;

  const _AdminLayoutBody({required this.adminName});

  @override
  State<_AdminLayoutBody> createState() => _AdminLayoutBodyState();
}

class _AdminLayoutBodyState extends State<_AdminLayoutBody> {
  int _selectedIndex = 0;

  // Navigation
  void _changePage(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // Logout
  void _logout() {
    context.read<AdminAuthCubit>().logout();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1000;

        return Scaffold(
          backgroundColor: AppColors.background,

          // Mobile Drawer
          drawer: isDesktop
              ? null
              : Drawer(
                  width: 260,
                  child: AdminSidebar(
                    selectedIndex: _selectedIndex,
                    onItemSelected: (index) {
                      _changePage(index);
                      Navigator.of(context).pop();
                    },
                    onLogout: _logout,
                  ),
                ),

          body: SafeArea(
            child: Row(
              children: [
                // Desktop Sidebar
                if (isDesktop)
                  AdminSidebar(
                    selectedIndex: _selectedIndex,
                    onItemSelected: _changePage,
                    onLogout: _logout,
                  ),

                // Main Content
                Expanded(
                  child: Column(
                    children: [
                      // Admin Header
                      Builder(
                        builder: (context) {
                          return AdminHeader(
                            pageTitle: AdminSidebar.titles[_selectedIndex],
                            adminName: widget.adminName,
                            onMenuTap: isDesktop
                                ? null
                                : () {
                                    Scaffold.of(context).openDrawer();
                                  },
                          );
                        },
                      ),

                      // Selected Page
                      Expanded(child: _buildPage()),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Page Navigation
  Widget _buildPage() {
    switch (_selectedIndex) {
      // Dashboard
      case 0:
        return BlocProvider<DashboardCubit>(
          create: (context) => DashboardCubit(
            DashboardRepository(context.read<ApiService>()),
            StudentsRepository(context.read<ApiService>()),
            ApplicationRepository(context.read<ApiService>()),
          ),
          child: const DashboardScreen(),
        );

      // Registration Period
      case 1:
        return const RegistrationScreen();

      // Students
      case 2:
        return BlocProvider<StudentsCubit>(
          create: (context) =>
              StudentsCubit(StudentsRepository(context.read<ApiService>()))
                ..getStudents(),
          child: Builder(
            builder: (context) {
              return StudentsScreen(cubit: context.read<StudentsCubit>());
            },
          ),
        );

      // Applications
      case 3:
        return BlocProvider<ApplicationCubit>(
          create: (context) => ApplicationCubit(
            ApplicationRepository(context.read<ApiService>()),
          ),
          child: const ApplicationsScreen(),
        );

      // Allocation
      case 4:
        return BlocProvider<AllocationCubit>(
          create: (context) =>
              AllocationCubit(AllocationRepository(context.read<ApiService>())),
          child: const AllocationScreen(),
        );

      // Results
      case 5:
        return BlocProvider<ResultsCubit>(
          create: (context) =>
              ResultsCubit(ResultsRepository(context.read<ApiService>())),
          child: const ResultsScreen(),
        );

      // Other Pages
      default:
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Align(
            alignment: Alignment.topLeft,
            child: Text(
              AdminSidebar.titles[_selectedIndex],
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
    }
  }
}
