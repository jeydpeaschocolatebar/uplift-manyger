import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'applications_provider.dart';
import '../history/history_model.dart';
import '../history/add_history_form.dart';
import '../../core/api_client.dart';

class ApplicationDetailScreen extends ConsumerStatefulWidget {
  final int id;
  const ApplicationDetailScreen({super.key, required this.id});

  @override
  ConsumerState<ApplicationDetailScreen> createState() => _ApplicationDetailScreenState();
}

class _ApplicationDetailScreenState extends ConsumerState<ApplicationDetailScreen> {
  List<HistoryEntry> _history = [];
  bool _historyLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _historyLoading = true);
    try {
      final dio = ref.read(apiClientProvider);
      final res = await dio.get('/applications/${widget.id}/history');
      setState(() {
        _history = (res.data as List)
            .map((e) => HistoryEntry.fromJson(e as Map<String, dynamic>))
            .toList();
        _historyLoading = false;
      });
    } catch (_) {
      setState(() => _historyLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appAsync = ref.watch(applicationDetailProvider(widget.id));
    return Scaffold(
      appBar: AppBar(title: const Text('Application Detail')),
      body: appAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (app) => SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(app.company, style: Theme.of(context).textTheme.headlineMedium),
                Text(app.role, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Chip(label: Text(app.type)),
                    const SizedBox(width: 8),
                    Chip(label: Text(app.status)),
                  ],
                ),
                if (app.resumeVersion != null) ...[
                  const SizedBox(height: 8),
                  Text('Resume: ${app.resumeVersion}'),
                ],
                if (app.notes != null) ...[
                  const SizedBox(height: 8),
                  Text(app.notes!),
                ],
                if (app.contacts.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text('Contacts', style: Theme.of(context).textTheme.titleMedium),
                  ...app.contacts.map(
                    (c) => ListTile(
                      dense: true,
                      leading: const Icon(Icons.person_outline),
                      title: Text(c.name),
                      subtitle: Text([c.role, c.email].whereType<String>().join(' · ')),
                    ),
                  ),
                ],
                const Divider(height: 32),
                Text('History', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                AddHistoryForm(
                  applicationId: widget.id,
                  onAdded: _loadHistory,
                ),
                const SizedBox(height: 16),
                if (_historyLoading)
                  const CircularProgressIndicator()
                else
                  ..._history.map((h) => _HistoryTile(entry: h)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final HistoryEntry entry;
  const _HistoryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.timeline),
        title: Text(entry.status),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (entry.notes != null) Text(entry.notes!),
            if (entry.followUpDate != null) Text('Follow up: ${entry.followUpDate}'),
            Text(entry.createdAt.substring(0, 10), style: const TextStyle(fontSize: 11)),
          ],
        ),
        isThreeLine: entry.notes != null,
      ),
    );
  }
}
