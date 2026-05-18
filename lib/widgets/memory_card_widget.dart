// lib/widgets/memory_card_widget.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/memory_card.dart';

class MemoryCardWidget extends StatefulWidget {
  final MemoryCard card;
  final VoidCallback onTap;

  const MemoryCardWidget({
    super.key,
    required this.card,
    required this.onTap,
  });

  @override
  State<MemoryCardWidget> createState() => _MemoryCardWidgetState();
}

class _MemoryCardWidgetState extends State<MemoryCardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _rotation;
  bool _wasFlipped = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _rotation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
    if (widget.card.isFlipped || widget.card.isMatched) {
      _ctrl.value = 1;
      _wasFlipped = true;
    }
  }

  @override
  void didUpdateWidget(MemoryCardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final flipped = widget.card.isFlipped || widget.card.isMatched;
    if (flipped != _wasFlipped) {
      flipped ? _ctrl.forward() : _ctrl.reverse();
      _wasFlipped = flipped;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Back-face colour cycles through a vibrant palette
    const backColors = [
      Color(0xFF5C6BC0), Color(0xFF42A5F5), Color(0xFF26A69A),
      Color(0xFFFF7043), Color(0xFF66BB6A), Color(0xFFAB47BC),
    ];
    final backColor = backColors[widget.card.pairId % backColors.length];

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _rotation,
        builder: (_, __) {
          final angle    = _rotation.value * math.pi;
          final showFront = angle > math.pi / 2;

          final transform = Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(angle);

          return Transform(
            transform: transform,
            alignment: Alignment.center,
            child: showFront
                ? Transform(
                    transform: Matrix4.identity()..rotateY(math.pi),
                    alignment: Alignment.center,
                    child: _buildFront(),
                  )
                : _buildBack(backColor),
          );
        },
      ),
    );
  }

  // ── Card back – question mark ──────────────────────────────────────────────
  Widget _buildBack(Color color) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, color.withOpacity(0.65)],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.45),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Center(
        child: Text(
          '?',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // ── Card front – icon + label ──────────────────────────────────────────────
  Widget _buildFront() {
    final content = widget.card.content;
    final matched  = widget.card.isMatched;
    final iconColor = matched ? Colors.white : content.color;
    final bgColor   = matched
        ? content.color
        : content.color.withOpacity(0.08);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: bgColor,
        border: Border.all(
          color: matched ? content.color : content.color.withOpacity(0.4),
          width: matched ? 2.5 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: matched
                ? content.color.withOpacity(0.35)
                : Colors.black.withOpacity(0.06),
            blurRadius: matched ? 12 : 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            content.icon,
            size: 36,
            color: iconColor,
          ),
          const SizedBox(height: 5),
          Text(
            content.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: matched ? Colors.white : content.color,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
