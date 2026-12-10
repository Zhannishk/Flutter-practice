import 'package:flutter/material.dart';

import 'api/fake_api.dart';
import 'widgets/student_views.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key, this.empty = false});
  final bool empty;
  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  late final FakeApi _api = FakeApi(empty: widget.empty);
  List<Student>? _students;
  Object? _error;
  bool _saving = false;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _load(); // initState is synchronous: do not await here.
  }

  Future<void> _load() async {
    final id = ++_requestId;
    setState(() {
      _students = null;
      _error = null;
    });
    try {
      final list = await _api.fetchStudents();
      if (!mounted || id != _requestId) return;
      setState(() => _students = list);
    } catch (e) {
      if (!mounted || id != _requestId) return;
      setState(() => _error = e);
    }
  }

  Future<void> _save() async {
    if (_saving || _students == null) return;
    setState(() => _saving = true);
    try {
      await _api.save(_students!.length);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Saved successfully')));
      // Successful save closes the page. An error keeps it open.
      Navigator.pop(context);
    } on StateError catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (_error != null) {
      body = ErrorView(onRetry: _load);
    } else if (_students == null) {
      body = const LoadingView();
    } else if (_students!.isEmpty) {
      body = const EmptyView();
    } else {
      body = StudentList(_students!);
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Students · By hand'),
        actions: [
          IconButton(
            tooltip: 'Reload',
            onPressed: _saving ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: body,
      floatingActionButton: _students != null && _students!.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(_saving ? 'Saving…' : 'Save'),
            )
          : null,
    );
  }
}
