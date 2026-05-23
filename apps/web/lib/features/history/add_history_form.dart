import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api_client.dart';

const _statuses = ['Applied', 'Interviewing', 'Offer Received', 'Rejected', 'Ghosted', 'Withdrawn'];

class AddHistoryForm extends ConsumerStatefulWidget {
  final int applicationId;
  final VoidCallback onAdded;

  const AddHistoryForm({super.key, required this.applicationId, required this.onAdded});

  @override
  ConsumerState<AddHistoryForm> createState() => _AddHistoryFormState();
}

class _AddHistoryFormState extends ConsumerState<AddHistoryForm> {
  final _notesCtrl = TextEditingController();
  final _followUpCtrl = TextEditingController();
  String _status = 'Interviewing';
  bool _loading = false;

  @override
  void dispose() {
    _notesCtrl.dispose();
    _followUpCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      final dio = ref.read(apiClientProvider);
      await dio.post('/applications/${widget.applicationId}/history', data: {
        'status': _status,
        if (_notesCtrl.text.isNotEmpty) 'notes': _notesCtrl.text.trim(),
        if (_followUpCtrl.text.isNotEmpty) 'follow_up_date': _followUpCtrl.text.trim(),
      });
      _notesCtrl.clear();
      _followUpCtrl.clear();
      widget.onAdded();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add Update', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'New Status', isDense: true),
              items: _statuses
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _status = v!),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _notesCtrl,
              decoration: const InputDecoration(labelText: 'Notes', isDense: true),
              maxLines: 2,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _followUpCtrl,
              decoration: const InputDecoration(
                labelText: 'Follow-up Date (YYYY-MM-DD)',
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: _loading ? null : _submit,
              child: _loading
                  ? const SizedBox(
                      height: 14,
                      width: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Add Update'),
            ),
          ],
        ),
      ),
    );
  }
}
