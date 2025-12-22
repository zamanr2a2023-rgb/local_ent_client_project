import 'package:flutter/material.dart';

void main() {
  debugPrint('Local Transport app starting');
  runApp(const LocalTransportApp());
}

class LocalTransportApp extends StatelessWidget {
  const LocalTransportApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: SizedBox.shrink(),
    );
  }
}
