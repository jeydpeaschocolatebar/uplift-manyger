import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../auth/auth_provider.dart';
import 'applications_provider.dart';
import 'application_model.dart';

class ApplicationsListScreen extends ConsumerWidget {
  const ApplicationsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appsAsync = ref.watch(applicationsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('UpLift Manyger'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authStateProvider.notifier).logout(),
          ),
        ],
      ),
      body: appsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (apps) => apps.isEmpty
            ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('No applications yet. Add your first one!'),
                  ],
                ),
              )
            : RefreshIndicator(
                onRefresh: () => ref.read(applicationsProvider.notifier).fetch(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: apps.length,
                  itemBuilder: (_, i) => _AppCard(app: apps[i]),
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/applications/new'),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }
}

class _AppCard extends StatelessWidget {
  final Application app;
  const _AppCard({required this.app});

  Color _statusColor(String status) => switch (status) {
        'Applied' => Colors.blue,
        'Interviewing' => Colors.orange,
        'Offer Received' => Colors.green,
        'Rejected' => Colors.red,
        'Ghosted' => Colors.grey,
        'Withdrawn' => Colors.purple,
        _ => Colors.grey,
      };

  @override
  Widget build(BuildContext context) {
    final displayStatus = app.latestStatus ?? app.status;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        onTap: () => context.push('/applications/${app.id}'),
        title: Text(
          '${app.company} — ${app.role}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(app.createdAt.substring(0, 10)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Chip(
              label: Text(app.type, style: const TextStyle(fontSize: 11)),
              padding: EdgeInsets.zero,
            ),
            const SizedBox(width: 8),
            Chip(
              label: Text(displayStatus, style: const TextStyle(fontSize: 11, color: Colors.white)),
              backgroundColor: _statusColor(displayStatus),
              padding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }
}
