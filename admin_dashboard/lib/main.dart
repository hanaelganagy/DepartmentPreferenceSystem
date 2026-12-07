import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/networking/api_service.dart';
import 'core/theme/app_theme.dart';

import 'features/auth/cubit/admin_auth_cubit.dart';
import 'features/auth/cubit/admin_auth_state.dart';
import 'features/auth/repository/admin_auth_repository.dart';
import 'features/auth/screens/admin_login_screen.dart';
import 'features/layout/admin_layout.dart';

void main() {
  runApp(const DeptPickHubApp());
}

class DeptPickHubApp extends StatelessWidget {
  const DeptPickHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<ApiService>(
      create: (_) => ApiService(),
      child: RepositoryProvider<AdminAuthRepository>(
        create: (context) => AdminAuthRepository(context.read<ApiService>()),
        child: BlocProvider<AdminAuthCubit>(
          create: (context) =>
              AdminAuthCubit(context.read<AdminAuthRepository>()),
          child: MaterialApp(
            title: 'DeptPick Hub',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            home: BlocBuilder<AdminAuthCubit, AdminAuthState>(
              builder: (context, state) {
                if (state is AdminAuthSuccess) {
                  return AdminLayout(adminName: state.auth.admin.fullName);
                }

                return const AdminLoginScreen();
              },
            ),
          ),
        ),
      ),
    );
  }
}
