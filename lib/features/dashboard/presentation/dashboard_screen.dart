import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../../auth/domain/models/app_user.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);

    if (user == null) {
      return const Scaffold(body: Center(child: Text('Please login')));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard - ${user.name} (${user.role.name.toUpperCase()})'),
        actions: [
          IconButton(
            onPressed: () {
              ref.read(authProvider.notifier).logout();
              context.go('/login');
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
        children: [
          _DashboardCard(
            title: 'POS',
            icon: Icons.point_of_sale,
            color: Colors.blue,
            onTap: () => context.go('/pos'),
          ),
          if (user.isManager)
            _DashboardCard(
              title: 'Inventory',
              icon: Icons.inventory,
              color: Colors.orange,
              onTap: () => context.go('/inventory'),
            ),
          if (user.isManager)
            _DashboardCard(
              title: 'Expenses',
              icon: Icons.money_off,
              color: Colors.redAccent,
              onTap: () => context.go('/expenses'),
            ),
          if (user.isManager)
            _DashboardCard(
              title: 'Shifts',
              icon: Icons.history_toggle_off,
              color: Colors.brown,
              onTap: () => context.go('/shifts'),
            ),
          if (user.isManager)
            _DashboardCard(
              title: 'Reports',
              icon: Icons.bar_chart,
              color: Colors.green,
              onTap: () => context.go('/reports'),
            ),
          if (user.isManager)
            _DashboardCard(
              title: 'Customers',
              icon: Icons.people,
              color: Colors.purple,
              onTap: () => context.go('/customers'),
            ),
          if (user.isAdmin) ...[
            _DashboardCard(
              title: 'Staff',
              icon: Icons.admin_panel_settings,
              color: Colors.teal,
              onTap: () => context.go('/users'),
            ),
            _DashboardCard(
              title: 'Branches',
              icon: Icons.store_mall_directory,
              color: Colors.indigo,
              onTap: () => context.go('/branches'),
            ),
            _DashboardCard(
              title: 'Categories',
              icon: Icons.category,
              color: Colors.orange,
              onTap: () => context.go('/categories'),
            ),
            _DashboardCard(
              title: 'Suppliers',
              icon: Icons.local_shipping,
              color: Colors.blueGrey,
              onTap: () => context.go('/suppliers'),
            ),
            _DashboardCard(
              title: 'Audit Logs',
              icon: Icons.security,
              color: Colors.red,
              onTap: () => context.go('/audit'),
            ),
          ],
          _DashboardCard(
            title: 'Settings',
            icon: Icons.settings,
            color: Colors.grey,
            onTap: () => context.go('/settings'),
          ),
        ],
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _DashboardCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
