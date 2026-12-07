import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/networking/api_service.dart';
import '../../core/theme/app_colors.dart';

import '../auth/cubit/admin_auth_cubit.dart';

import '../registration/cubit/registration_cubit.dart';
import '../registration/repository/registration_repository.dart';
import '../registration/screens/registration_screen.dart';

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

  void _changePage(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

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
                if (isDesktop)
                  AdminSidebar(
                    selectedIndex: _selectedIndex,
                    onItemSelected: _changePage,
                    onLogout: _logout,
                  ),

                Expanded(
                  child: Column(
                    children: [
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

  Widget _buildPage() {
    switch (_selectedIndex) {
      case 1:
        return const RegistrationScreen();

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
