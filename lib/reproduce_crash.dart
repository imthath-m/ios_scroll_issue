import 'package:flutter/material.dart';

void main() {
  runApp(const CrashApp());
}

class CrashApp extends StatefulWidget {
  const CrashApp({super.key});

  @override
  State<CrashApp> createState() => _CrashAppState();
}

class _CrashAppState extends State<CrashApp> {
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
    return MaterialApp(
      // We wrap Scaffold with PrimaryScrollController so the Status Bar tap (handled by Scaffold)
      // can find OUR controller and try to scroll it.
      home: PrimaryScrollController(
        controller: _controller,
        child: Scaffold(
          appBar: AppBar(title: const Text('Tap Status Bar NOW!')),
          body: ListView.builder(
            // We do NOT provide a controller here. 
            // ListView will automatically find the PrimaryScrollController above (ours).
            itemCount: 100,
            itemBuilder: (context, index) => ListTile(title: Text('Item $index')),
          ),
        ),
      ),
    );
  }
}

class RiskyScrollController extends ScrollController {
  @override
  ScrollPosition createScrollPosition(ScrollPhysics physics, ScrollContext context, ScrollPosition? oldPosition) {
    return RiskyScrollPosition(
      physics: physics,
      context: context,
      initialPixels: 500.0, // Start scrolled down so "scroll to top" has somewhere to go
      keepScrollOffset: keepScrollOffset,
      oldPosition: oldPosition,
      debugLabel: debugLabel,
    );
  }

  @override
  Future<void> animateTo(double offset, {required Duration duration, required Curve curve}) {
    // LOGGING: verify that the status bar tap actually reached us
    print('>>> STATUS BAR TAP DETECTED <<< (Animating to $offset)');
    return super.animateTo(offset, duration: duration, curve: curve);
  }
}

class RiskyScrollPosition extends ScrollPositionWithSingleContext {
  RiskyScrollPosition({
    required super.physics,
    required super.context,
    super.initialPixels = 0.0,
    super.keepScrollOffset = true,
    super.oldPosition,
    super.debugLabel,
  });

  @override
  bool applyContentDimensions(double minScrollExtent, double maxScrollExtent) {
    // ARTIFICIALLY DELAY layout dimensions.
    // Return true to satisfy layout engine (prevent layout loops), 
    // but NEVER apply dimensions (don't call super).
    // This keeps hasContentDimensions = false forever.
    // The screen will look empty/white/stuck.
    print('RiskyScrollPosition: Dimensions calculated, but NOT applying them.');
    return true;
  }
}
