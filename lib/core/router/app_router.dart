import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/pos/presentation/pos_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';

import '../../features/reports/presentation/reports_screen.dart';
import '../../core/settings/presentation/pages/settings_screen.dart';
import '../../features/customers/presentation/pages/customer_screen.dart';
import '../../features/expenses/presentation/pages/expenses_screen.dart';
import '../../features/auth/presentation/pages/user_management_screen.dart';
import '../../features/pos/presentation/pages/inventory_screen.dart';
import '../../features/pos/presentation/pages/shift_management_screen.dart';
import '../../features/branches/presentation/pages/branch_management_screen.dart';
import '../../features/suppliers/presentation/pages/supplier_management_screen.dart';
import '../../features/audit/presentation/pages/audit_log_screen.dart';
import '../../features/categories/presentation/pages/category_management_screen.dart';

final goRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/',
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/pos',
      builder: (context, state) => const PosScreen(),
    ),
    GoRoute(
      path: '/inventory',
      builder: (context, state) => const InventoryScreen(),
    ),
    GoRoute(
      path: '/reports',
      builder: (context, state) => const ReportsScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/customers',
      builder: (context, state) => const CustomerScreen(),
    ),
    GoRoute(
      path: '/expenses',
      builder: (context, state) => const ExpensesScreen(),
    ),
    GoRoute(
      path: '/users',
      builder: (context, state) => const UserManagementScreen(),
    ),
    GoRoute(
      path: '/shifts',
      builder: (context, state) => const ShiftManagementScreen(),
    ),
    GoRoute(
      path: '/branches',
      builder: (context, state) => const BranchManagementScreen(),
    ),
    GoRoute(
      path: '/suppliers',
      builder: (context, state) => const SupplierManagementScreen(),
    ),
    GoRoute(
      path: '/audit',
      builder: (context, state) => const AuditLogScreen(),
    ),
    GoRoute(
      path: '/categories',
      builder: (context, state) => const CategoryManagementScreen(),
    ),
  ],
);
