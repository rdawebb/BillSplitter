/// The main entry point for the Bill Splitter application

library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'screens/splitter_screen.dart';

void main() => runApp(const ProviderScope(child: BillSplitterApp()));

class BillSplitterApp extends StatelessWidget {
  const BillSplitterApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Bill Splitter',
        theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
        home: const SplitterScreen(),
      );
}
