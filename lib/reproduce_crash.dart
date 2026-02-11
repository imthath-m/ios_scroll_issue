import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

void main() {
  runApp(const CrashApp());
}

class CrashApp extends StatelessWidget {
  const CrashApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Crash Repro')),
        body: const CrashList(),
      ),
    );
  }
}

class CrashList extends StatefulWidget {
  const CrashList({super.key});

  @override
  State<CrashList> createState() => _CrashListState();
}

class _CrashListState extends State<CrashList> {
  late final RiskyScrollController _controller;

  @override
  void initState() {
    super.initState();
    _controller = RiskyScrollController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Simulate a slow build or just a normal build.
    // The key is that the controller is attached, but layout hasn't happened yet.
    return ListView.builder(
      controller: _controller,
      itemCount: 100,
      itemBuilder: (context, index) => ListTile(title: Text('Item $index')),
    );
  }
}

class RiskyScrollController extends ScrollController {
  @override
  void attach(ScrollPosition position) {
    super.attach(position);
    
    // Simulate the race condition:
    // The position is attached, but layout (and thus dimensions) are not yet available.
    // We try to access minScrollExtent or animateTo immediately.
    // In a real scenario, this might happen via a PrimaryScrollController tap 
    // or status bar tap handling happening right as the view appears.
    
    // Using a microtask or just immediate execution to be aggressive.
    print('RiskyScrollController: Attached position. Trying to access metrics...');
    
    try {
      // This mimics the "scroll to top" action which checks minScrollExtent
      // If the dimensions aren't set, this should throw/assert.
      // The PR mentions: "The crash happens when minScrollExtent is accessed."
      
      // Specifically, ScrollPosition.minScrollExtent asserts 'minScrollExtent != null'
      // or 'hasContentDimensions'.
       if (position.hasContentDimensions) {
         print('Position has content dimensions. Safe.');
       } else {
         print('Position DOES NOT have content dimensions. Risky access coming...');
       }

      // Triggering a scroll to top (like status bar tap)
       position.animateTo(
         position.minScrollExtent, 
         duration: const Duration(milliseconds: 300), 
         curve: Curves.easeOut,
       );
       
    } catch (e, stack) {
      print('CAUGHT CRASH: $e');
      print(stack);
    }
  }
}
