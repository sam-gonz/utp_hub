import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:utp_hub/core/theme/app_theme.dart';

class DrawingPoint {
  final Offset offset;
  final Paint paint;

  DrawingPoint({required this.offset, required this.paint});
}

class SpenCanvasModal extends StatefulWidget {
  final String title;

  const SpenCanvasModal({super.key, required this.title});

  static void show(
    BuildContext context, {
    String title = "Notas Rápidas Campus",
  }) {
    HapticFeedback.mediumImpact();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SpenCanvasModal(title: title),
        fullscreenDialog: true,
      ),
    );
  }

  @override
  State<SpenCanvasModal> createState() => _SpenCanvasModalState();
}

class _SpenCanvasModalState extends State<SpenCanvasModal> {
  final List<DrawingPoint?> _points = [];
  Color _selectedColor = AppTheme.textPrimary;
  double _strokeWidth = 2.5;
  int _selectedTool = 0; // 0: Pen, 1: Highlighter, 2: Marker, 3: Eraser

  void _selectTool(int tool) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedTool = tool;
      if (tool == 0) {
        _selectedColor = AppTheme.textPrimary;
        _strokeWidth = 2.5;
      } else if (tool == 1) {
        _selectedColor = const Color(0x66FBBF24); // Amarillo pastel translúcido
        _strokeWidth = 18.0;
      } else if (tool == 2) {
        _selectedColor = const Color(0xFF3B82F6); // Azul UTP
        _strokeWidth = 4.0;
      } else if (tool == 3) {
        _selectedColor = const Color(0xFFFBFBFA); // Color del fondo
        _strokeWidth = 24.0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFA),
      body: Stack(
        children: [
          // Cuadrícula milimetrada de fondo
          Positioned.fill(child: CustomPaint(painter: GridBackgroundPainter())),

          // Lienzo de dibujo interactivo
          Positioned.fill(
            child: GestureDetector(
              onPanStart: (details) {
                final box = context.findRenderObject() as RenderBox;
                final point = box.globalToLocal(details.globalPosition);
                final paint = Paint()
                  ..color = _selectedColor
                  ..strokeCap = StrokeCap.round
                  ..strokeWidth = _strokeWidth
                  ..isAntiAlias = true;

                setState(() {
                  _points.add(DrawingPoint(offset: point, paint: paint));
                });
              },
              onPanUpdate: (details) {
                final box = context.findRenderObject() as RenderBox;
                final point = box.globalToLocal(details.globalPosition);
                final paint = Paint()
                  ..color = _selectedColor
                  ..strokeCap = StrokeCap.round
                  ..strokeWidth = _strokeWidth
                  ..isAntiAlias = true;

                setState(() {
                  _points.add(DrawingPoint(offset: point, paint: paint));
                });
              },
              onPanEnd: (details) {
                setState(() {
                  _points.add(null);
                });
              },
              child: CustomPaint(
                painter: CanvasDrawingPainter(points: _points),
              ),
            ),
          ),

          // Barra Superior
          Positioned(
            top: topInset > 0 ? topInset + 8 : 16,
            left: 16,
            right: 16,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppTheme.bgCard,
                      border: Border.all(
                        color: AppTheme.borderSubtle,
                        width: 1.0,
                      ),
                    ),
                    child: Icon(
                      LucideIcons.x,
                      size: 16,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: TextStyle(
                          fontFamily: 'HubSans',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        "S-Pen / Stylus & Touch Canvas (S24 Ultra)",
                        style: TextStyle(
                          fontFamily: 'HubSans',
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    if (_points.isNotEmpty) {
                      setState(() {
                        // Undo last stroke
                        if (_points.last == null) _points.removeLast();
                        final lastNull = _points.lastIndexOf(null);
                        if (lastNull != -1) {
                          _points.removeRange(lastNull, _points.length);
                        } else {
                          _points.clear();
                        }
                      });
                    }
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppTheme.bgCard,
                      border: Border.all(
                        color: AppTheme.borderSubtle,
                        width: 1.0,
                      ),
                    ),
                    child: Icon(
                      LucideIcons.undo,
                      size: 16,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    setState(() => _points.clear());
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppTheme.bgCard,
                      border: Border.all(
                        color: AppTheme.borderSubtle,
                        width: 1.0,
                      ),
                    ),
                    child: Icon(
                      LucideIcons.trash2,
                      size: 16,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Barra de Herramientas Flotante Minimalista
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.bgCard,
                  border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildToolButton(0, LucideIcons.penTool, "Pluma"),
                    const SizedBox(width: 4),
                    _buildToolButton(1, LucideIcons.highlighter, "Resaltador"),
                    const SizedBox(width: 4),
                    _buildToolButton(2, LucideIcons.edit3, "Marcador"),
                    const SizedBox(width: 6),
                    Container(
                      width: 1,
                      height: 24,
                      color: AppTheme.borderSubtle,
                    ),
                    const SizedBox(width: 6),
                    _buildToolButton(3, LucideIcons.eraser, "Borrador"),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolButton(int index, IconData icon, String tooltip) {
    final isSel = _selectedTool == index;
    return GestureDetector(
      onTap: () => _selectTool(index),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isSel ? AppTheme.pastelSage : Colors.transparent,
          border: Border.all(
            color: isSel ? AppTheme.pastelSageText : AppTheme.borderSubtle,
            width: 1.0,
          ),
        ),
        child: Icon(
          icon,
          size: 16,
          color: isSel ? AppTheme.pastelSageText : AppTheme.textPrimary,
        ),
      ),
    );
  }
}

class GridBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFEBEAE5)
      ..strokeWidth = 0.8;

    const step = 28.0;

    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CanvasDrawingPainter extends CustomPainter {
  final List<DrawingPoint?> points;

  CanvasDrawingPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(
          points[i]!.offset,
          points[i + 1]!.offset,
          points[i]!.paint,
        );
      } else if (points[i] != null && points[i + 1] == null) {
        canvas.drawCircle(
          points[i]!.offset,
          points[i]!.paint.strokeWidth / 2,
          points[i]!.paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CanvasDrawingPainter oldDelegate) => true;
}
