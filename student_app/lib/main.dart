import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:student_app/features/application/data/services/application_service.dart';
import 'package:student_app/features/application/presentation/cubit/application_cubit.dart';
import 'package:student_app/features/splash/splash_screen.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const DeptPickApp());
}

class DeptPickApp extends StatelessWidget {
  const DeptPickApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ApplicationCubit>(
      create: (_) => ApplicationCubit(
        applicationService: ApplicationService(),
      ),
      child: MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DeptPick',
      theme: AppTheme.lightTheme,
      home: SplashScreen()
      )
    );
  }
}

