import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/branch_provider.dart';
import '../../domain/models/branch.dart';

class BranchManagementScreen extends ConsumerWidget {
  const BranchManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final branches = ref.watch(branchProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Maamulka Faracyada'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: branches.length,
        itemBuilder: (context, index) {
          final branch = branches[index];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: branch.isActive ? Colors.green : Colors.grey,
                child: const Icon(Icons.store, color: Colors.white),
              ),
              title: Text(branch.name),
              subtitle: Text('${branch.location} - ${branch.phone}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(
                      branch.isActive ? Icons.visibility : Icons.visibility_off,
                      color: branch.isActive ? Colors.blue : Colors.grey,
                    ),
                    onPressed: () => ref.read(branchProvider.notifier).toggleBranchStatus(branch.id),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.orange),
                    onPressed: () => _showBranchDialog(context, ref, branch: branch),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showBranchDialog(context, ref),
        child: const Icon(Icons.add_business),
      ),
    );
  }

  void _showBranchDialog(BuildContext context, WidgetRef ref, {Branch? branch}) {
    final nameController = TextEditingController(text: branch?.name);
    final locationController = TextEditingController(text: branch?.location);
    final phoneController = TextEditingController(text: branch?.phone);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(branch == null ? 'Ku dar Farac Cusub' : 'Wax ka baddel Faraca'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Magaca Faraca')),
            TextField(controller: locationController, decoration: const InputDecoration(labelText: 'Goobta/Location')),
            TextField(controller: phoneController, decoration: const InputDecoration(labelText: 'Taleefanka')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Ka noqo')),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                final newBranch = Branch(
                  id: branch?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text,
                  location: locationController.text,
                  phone: phoneController.text,
                  isActive: branch?.isActive ?? true,
                );

                if (branch == null) {
                  ref.read(branchProvider.notifier).addBranch(newBranch);
                } else {
                  ref.read(branchProvider.notifier).updateBranch(newBranch);
                }
                Navigator.pop(context);
              }
            },
            child: const Text('Xafid'),
          ),
        ],
      ),
    );
  }
}
