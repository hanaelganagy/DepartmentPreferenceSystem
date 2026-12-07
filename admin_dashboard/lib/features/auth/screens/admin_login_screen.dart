import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../cubit/admin_auth_cubit.dart';
import '../cubit/admin_auth_state.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Email Validation
  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email';
    }

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email';
    }

    return null;
  }

  // Password Validation
  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }

    return null;
  }

  // Login
  void _login() {
    if (_formKey.currentState!.validate()) {
      context.read<AdminAuthCubit>().login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdminAuthCubit, AdminAuthState>(
      listener: (context, state) {
        if (state is AdminAuthFailure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
        }
      },

      builder: (context, state) {
        final isLoading = state is AdminAuthLoading;

        return Scaffold(
          backgroundColor: AppColors.white,

          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth >= 900;

                if (isDesktop) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,

                    children: [
                      Expanded(flex: 45, child: _buildBrandPanel()),

                      Expanded(
                        flex: 55,
                        child: _buildLoginPanel(isLoading, isDesktop: true),
                      ),
                    ],
                  );
                }

                return _buildLoginPanel(isLoading, isDesktop: false);
              },
            ),
          ),
        );
      },
    );
  }

  // =================================
  // Logo
  // =================================

  Widget _buildLogo({double height = 76}) {
    return Image.asset(
      'assets/images/deptpick-hub-logo.png',
      height: height,
      fit: BoxFit.contain,

      errorBuilder: (context, error, stackTrace) {
        return const Text(
          'DeptPick Hub',
          textAlign: TextAlign.center,

          style: TextStyle(
            color: AppColors.primary,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        );
      },
    );
  }

  // =================================
  // Left Brand Panel
  // =================================

  Widget _buildBrandPanel() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,

          colors: [AppColors.primary, AppColors.textPrimary],
        ),
      ),

      child: Stack(
        children: [
          // Decorative Circle
          Positioned(
            top: -100,
            right: -100,

            child: Container(
              width: 300,
              height: 300,

              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),

          // Decorative Circle
          Positioned(
            bottom: -150,
            left: -100,

            child: Container(
              width: 400,
              height: 400,

              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),

          // Brand Content
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(40),

              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    // Main Logo
                    Container(
                      width: 220,
                      height: 220,
                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(28),
                      ),

                      child: _buildLogo(height: 188),
                    ),

                    const SizedBox(height: 40),

                    // Main Heading
                    const Text(
                      'Manage smarter.\nAllocate better.',

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                        letterSpacing: -1,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Description
                    Text(
                      'A centralized platform for managing '
                      'student preferences, registration periods, '
                      'and department allocation.',

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 16,
                        height: 1.7,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =================================
  // Right Login Panel
  // =================================

  Widget _buildLoginPanel(bool isLoading, {required bool isDesktop}) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 48 : 24,
          vertical: 32,
        ),

        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),

          child: AutofillGroup(
            child: Form(
              key: _formKey,

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  // Logo for Small Screens
                  if (!isDesktop) ...[_buildLogo(), const SizedBox(height: 40)],

                  // Admin Icon
                  Container(
                    width: 56,
                    height: 56,

                    decoration: BoxDecoration(
                      color: AppColors.lightBlue,
                      borderRadius: BorderRadius.circular(14),
                    ),

                    child: const Icon(
                      Icons.admin_panel_settings_outlined,
                      color: AppColors.primary,
                      size: 30,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Welcome Title
                  const Text(
                    'Welcome back',

                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -1,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Sign in to your administrator account.',

                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 36),

                  // Email Label
                  const Text(
                    'Email address',

                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Email Field
                  TextFormField(
                    controller: _emailController,
                    validator: _validateEmail,
                    enabled: !isLoading,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,

                    autofillHints: const [AutofillHints.username],

                    decoration: const InputDecoration(
                      hintText: 'Enter your email address',

                      prefixIcon: Icon(
                        Icons.email_outlined,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Password Label
                  const Text(
                    'Password',

                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Password Field
                  TextFormField(
                    controller: _passwordController,
                    validator: _validatePassword,
                    enabled: !isLoading,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,

                    autofillHints: const [AutofillHints.password],

                    onFieldSubmitted: (_) {
                      if (!isLoading) {
                        _login();
                      }
                    },

                    decoration: InputDecoration(
                      hintText: 'Enter your password',

                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),

                      suffixIcon: IconButton(
                        onPressed: isLoading
                            ? null
                            : () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },

                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,

                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Sign In Button
                  SizedBox(
                    width: double.infinity,
                    height: 54,

                    child: ElevatedButton(
                      onPressed: isLoading ? null : _login,

                      child: isLoading
                          ? const SizedBox(
                              width: 23,
                              height: 23,

                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primary,
                              ),
                            )
                          : const Text(
                              'Sign in',

                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  const Divider(),

                  const SizedBox(height: 20),

                  // Authorized Administrators
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,

                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        color: AppColors.textSecondary,
                        size: 17,
                      ),

                      SizedBox(width: 8),

                      Flexible(
                        child: Text(
                          'Authorized administrators only',

                          textAlign: TextAlign.center,

                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
