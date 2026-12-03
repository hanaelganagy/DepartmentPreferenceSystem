import 'package:flutter/material.dart';
import 'package:student_app/features/departments/presentation/screens/departments_screen.dart';
import 'package:student_app/features/splash/splash_screen.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const DeptPickApp());
}

class DeptPickApp extends StatelessWidget {
  const DeptPickApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DeptPick',
      theme: AppTheme.lightTheme,
      home: AvailableDepartmentsScreen(),
    );
  }
}

