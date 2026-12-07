import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../auth/cubit/admin_auth_cubit.dart';
import 'widgets/admin_header.dart';
import 'widgets/admin_sidebar.dart';

class AdminLayout extends StatefulWidget {
  final String adminName;

  const AdminLayout({super.key, required this.adminName});

  @override
  State<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends State<AdminLayout> {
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

          // Sidebar for small screens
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
