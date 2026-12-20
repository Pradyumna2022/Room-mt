import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rentmt/core/constants/app_colors.dart';
import 'package:rentmt/core/theme/app_theme_palette.dart';
import 'package:rentmt/features/access/presentation/bloc/access_bloc.dart';
import 'package:rentmt/features/access/presentation/bloc/access_event.dart';
import 'package:rentmt/features/access/presentation/bloc/access_state.dart';
import 'package:rentmt/features/access/presentation/screens/access_locked_screen.dart';
import 'package:rentmt/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rentmt/features/auth/presentation/bloc/auth_event.dart';
import 'package:rentmt/features/auth/presentation/screens/login_screen.dart';
import 'package:rentmt/features/business/presentation/bloc/business_bloc.dart';
import 'package:rentmt/features/business/presentation/screens/business_selection_screen.dart';
import 'package:rentmt/features/dashboard/presentation/screens/dashboard_screen.dart';

class AccessGate extends StatefulWidget {
  const AccessGate({super.key});

  @override
  State<AccessGate> createState() => _AccessGateState();
}

class _AccessGateState extends State<AccessGate> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    context.read<AccessBloc>().add(CheckDeviceAccess());
    context.read<BusinessBloc>().add(LoadBusinessTypeEvent());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<AccessBloc>().add(CheckDeviceAccess());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AccessBloc, AccessState>(
      listener: (context, state) {
        if (state is AccessResolved && state.access.authRevoked) {
          context.read<AuthBloc>().add(SignOutRequested());
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
          );
        }
      },
      builder: (context, state) {
        if (state is AccessInitial || state is AccessChecking) {
          return Scaffold(
            backgroundColor: context.palette.background,
            body: const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        if (state is AccessResolved) {
          if (!state.access.hasAccess) {
            return AccessLockedScreen(access: state.access);
          }
          return _buildBusinessGate();
        }

        return _buildBusinessGate();
      },
    );
  }

  Widget _buildBusinessGate() {
    return BlocBuilder<BusinessBloc, BusinessState>(
      builder: (context, businessState) {
        if (businessState is BusinessInitial ||
            businessState is BusinessLoading) {
          return Scaffold(
            backgroundColor: context.palette.background,
            body: const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }
        if (businessState is BusinessNotSelected) {
          return BusinessSelectionScreen(
            previousType: businessState.previousType,
          );
        }
        return const MainNavigationScreen();
      },
    );
  }
}
