
import 'dart:async';

import 'package:flutter/material.dart';

import 'api/countdown.dart';

class CountdownScreen extends StatefulWidget {
  const CountdownScreen({super.key});

  @override
  State<CountdownScreen> createState() => _CountdownScreenState();
}

class _CountdownScreenState extends State<CountdownScreen> {
  int _selected = 0;

  late Stream<int> _stream;
  StreamSubscription<int>? _sub;

  int _left = 10;

  @override
  void initState() {
    super.initState();
    _stream = countdown(10);
  }

  void _startManual() {
    _left = 10;

    _sub = countdown(10).listen((value) {
      if (!mounted) return;

      setState(() {
        _left = value;
      });
    });
  }

  void _changeMode(int mode) {
    if (_selected == mode) return;

    // Cancel the previous manual subscription.
    _sub?.cancel();
    _sub = null;

    setState(() {
      _selected = mode;

      if (mode == 0) {
        // Create a fresh Stream for StreamBuilder.
        _stream = countdown(10);
      } else {
        // Start a new manual subscription.
        _left = 10;
      }
    });

    if (mode == 1) {
      _startManual();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Countdown'),
      ),
      body: Column(
        children: [
          const SizedBox(height: 24),

          SegmentedButton<int>(
            segments: const [
              ButtonSegment(
                value: 0,
                label: Text('StreamBuilder'),
              ),
              ButtonSegment(
                value: 1,
                label: Text('listen()'),
              ),
            ],
            selected: {_selected},
            onSelectionChanged: (values) {
              _changeMode(values.first);
            },
          ),

          Expanded(
            child: Center(
              child: _selected == 0
                  ? StreamBuilder<int>(
                stream: _stream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Text('Countdown failed');
                  }

                  return _number(
                    context,
                    snapshot.data ?? 10,
                  );
                },
              )
                  : _number(context, _left),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(bottom: 32),
            child: Text(
              _selected == 0
                  ? 'StreamBuilder manages the subscription'
                  : 'Manual subscription is cancelled in dispose()',
            ),
          ),
        ],
      ),
    );
  }

  Widget _number(BuildContext context, int value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$value',
          style: Theme.of(context).textTheme.displayLarge,
        ),
        const SizedBox(height: 8),
        const Text('seconds left'),
      ],
    );
  }
}
