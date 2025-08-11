import 'package:area_selector_app/widgets/multi_area_selector.dart';
import 'package:area_selector_app/widgets/single_area_selector.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Area Selector Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const AreaSelectorDemo(),
    );
  }
}

class AreaSelectorDemo extends StatelessWidget {
  const AreaSelectorDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Area Selector Demo'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.crop_square), text: 'Single Area'),
              Tab(icon: Icon(Icons.grid_on), text: 'Multiple Areas'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Single Area Selector
            Container(
              color: Colors.grey[200],
              child: const Center(
                child: SingleAreaSelectorWidget(),
              ),
            ),
            
            // Tab 2: Multiple Areas Selector
            Container(
              color: Colors.grey[200],
              child: const Center(
                child: MultiAreaSelectorWidget(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}