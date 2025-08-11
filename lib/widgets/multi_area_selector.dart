import 'package:area_selector/multi_area_selector.dart';
import 'package:flutter/material.dart';

class MultiAreaSelectorWidget extends StatefulWidget {
  const MultiAreaSelectorWidget({super.key});

  @override
  State<MultiAreaSelectorWidget> createState() => _MultiAreaSelectorWidgetState();
}

class _MultiAreaSelectorWidgetState extends State<MultiAreaSelectorWidget> {
  List<Rect> _currentRects = [
    Rect.fromLTWH(40, 40, 120, 100),
    Rect.fromLTWH(200, 150, 160, 120),
  ];
  
  final List<List<Map<String, dynamic>>> _savedGroups = [];
  final GlobalKey _scaffoldKey = GlobalKey();

  void _handleRectsChange(List<Rect> rects) {
    setState(() {
      _currentRects = rects;
    });
  }

  void _saveCurrentGroup() {
    final groupData = _currentRects.map((rect) {
      return {
        'x': rect.left,
        'y': rect.top,
        'width': rect.width,
        'height': rect.height,
      };
    }).toList();
    
    setState(() {
      _savedGroups.add(groupData);
    });
    
    ScaffoldMessenger.of(_scaffoldKey.currentContext!).showSnackBar(
      SnackBar(
        content: Text('Group of ${groupData.length} areas saved'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _sendToApi() {
    final totalAreas = _savedGroups.fold(0, (sum, group) => sum + group.length);
    
    ScaffoldMessenger.of(_scaffoldKey.currentContext!).showSnackBar(
      SnackBar(
        content: Text('Sending $totalAreas areas to API'),
        duration: const Duration(seconds: 2),
      ),
    );
    
    // Simulate API call
    Future.delayed(const Duration(seconds: 2), () {
      ScaffoldMessenger.of(_scaffoldKey.currentContext!).showSnackBar(
        const SnackBar(
          content: Text('Data successfully sent to API!'),
          backgroundColor: Colors.green,
        ),
      );
    });
  }

  String _formatRect(Rect rect) {
    return '(${rect.left.toStringAsFixed(1)}, ${rect.top.toStringAsFixed(1)}) '
        '${rect.width.toStringAsFixed(1)}×${rect.height.toStringAsFixed(1)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      body: Stack(
        children: [
          // Grid background
          CustomPaint(
            painter: GridPainter(),
            size: Size.infinite,
          ),

          // Multi area selector
          MultiAreaSelector(
            initialRects: _currentRects,
            aspectRatio: 4 / 3,
            gridSize: 16,
            handleSize: 30,
            borderColor: Colors.blue,
            onChanged: _handleRectsChange,
          ),

          // Information panel
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Card(
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Current areas:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ..._currentRects.asMap().entries.map((entry) {
                      final i = entry.key;
                      final rect = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('Area ${i + 1}: ${_formatRect(rect)}'),
                      );
                    }),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ElevatedButton.icon(
                          icon: const Icon(Icons.save),
                          label: const Text('Save group'),
                          onPressed: _saveCurrentGroup,
                        ),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.send),
                          label: const Text('Send to API'),
                          onPressed: _savedGroups.isNotEmpty ? _sendToApi : null,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Saved groups list
          if (_savedGroups.isNotEmpty)
            Positioned(
              top: 20,
              right: 20,
              child: Container(
                width: 250,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Color(0xF9FFFFFF),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x20000000),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Saved groups:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ..._savedGroups.reversed.map((group) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Group with ${group.length} areas:',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            ...group.asMap().entries.map((entry) {
                              final i = entry.key;
                              final area = entry.value;
                              final rect = Rect.fromLTWH(
                                area['x'], area['y'], area['width'], area['height']);
                              return Padding(
                                padding: const EdgeInsets.only(left: 8, top: 2),
                                child: Text('• Area ${i + 1}: ${_formatRect(rect)}'),
                              );
                            }),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey[300]!
      ..strokeWidth = 1;

    // Vertical lines
    for (double x = 0; x < size.width; x += 20) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Horizontal lines
    for (double y = 0; y < size.height; y += 20) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}