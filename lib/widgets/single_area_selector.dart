import 'package:area_selector/area_selector.dart';
import 'package:flutter/material.dart';

class SingleAreaSelectorWidget extends StatefulWidget {
  const SingleAreaSelectorWidget({super.key});

  @override
  State<SingleAreaSelectorWidget> createState() => _SingleAreaSelectorWidgetState();
}

class _SingleAreaSelectorWidgetState extends State<SingleAreaSelectorWidget> {
  Rect _currentRect = Rect.fromLTWH(50, 50, 150, 150);
  final List<Map<String, dynamic>> _savedAreas = [];
  final GlobalKey _scaffoldKey = GlobalKey();

  void _handleRectChange(Rect rect) {
    setState(() {
      _currentRect = rect;
    });
  }

  void _saveCurrentArea() {
    final areaData = {
      'x': _currentRect.left,
      'y': _currentRect.top,
      'width': _currentRect.width,
      'height': _currentRect.height,
      'timestamp': DateTime.now().toIso8601String(),
    };
    
    setState(() {
      _savedAreas.add(areaData);
    });
    
    ScaffoldMessenger.of(_scaffoldKey.currentContext!).showSnackBar(
      SnackBar(
        content: Text('Area saved: ${_formatRect(_currentRect)}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _sendToApi() {
    final totalAreas = _savedAreas.length;
    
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
          // Grid background for reference
          CustomPaint(
            painter: GridPainter(),
            size: Size.infinite,
          ),

          // Area selector
          AreaSelector(
            initialRect: _currentRect,
            aspectRatio: 1.0,
            gridSize: 20,
            borderColor: Colors.blue,
            onChanged: _handleRectChange,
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
                    Text(
                      'Current area: ${_formatRect(_currentRect)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ElevatedButton.icon(
                          icon: const Icon(Icons.save),
                          label: const Text('Save area'),
                          onPressed: _saveCurrentArea,
                        ),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.send),
                          label: const Text('Send to API'),
                          onPressed: _savedAreas.isNotEmpty ? _sendToApi : null,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Saved areas list
          if (_savedAreas.isNotEmpty)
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
                      'Saved areas:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ..._savedAreas.reversed.map((area) {
                      final rect = Rect.fromLTWH(
                        area['x'], area['y'], area['width'], area['height']);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text('• ${_formatRect(rect)}'),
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