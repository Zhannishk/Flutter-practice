import 'package:flutter/material.dart';

import 'students_screen.dart';
import 'students_future_screen.dart';
import 'countdown_screen.dart';

void main() {
  runApp(const StudentsAsyncApp());
}

class StudentsAsyncApp extends StatelessWidget {
  const StudentsAsyncApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Practice 10 · Async',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4865A8)),
          scaffoldBackgroundColor: const Color(0xFFF8F9FD),
          appBarTheme: const AppBarTheme(centerTitle: false),
        ),
        home: const HomeScreen(),
      );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Practice 10')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'The Data Arrives Later',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            const Text('Explore loading, errors, retries, and streams.'),
            const SizedBox(height: 28),
            _destination(
              context,
              Icons.people_outline,
              'By hand',
              'Four states and Save',
              const StudentsScreen(),
            ),
            _destination(
              context,
              Icons.auto_awesome_outlined,
              'FutureBuilder',
              'Snapshot, Retry, and compact Switch',
              const StudentsFutureScreen(),
            ),
            _destination(
              context,
              Icons.timer_outlined,
              'Countdown',
              'StreamBuilder vs listen()',
              const CountdownScreen(),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const StudentsScreen(empty: true),
                ),
              ),
              child: const Text('Demo: empty students'),
            ),
          ],
        ),
      );

  Widget _destination(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    Widget destination,
  ) =>
      Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: Icon(icon, size: 30),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => destination),
          ),
        ),
      );
}
