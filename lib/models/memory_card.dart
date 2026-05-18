// lib/models/memory_card.dart
import 'package:flutter/material.dart';

class CardContent {
  final IconData icon;
  final String label;
  final Color color;

  const CardContent({
    required this.icon,
    required this.label,
    required this.color,
  });
}

class MemoryCard {
  final int id;             // unique index in the grid
  final int pairId;         // shared by the two matching cards
  final CardContent content;

  bool isFlipped;
  bool isMatched;

  MemoryCard({
    required this.id,
    required this.pairId,
    required this.content,
    this.isFlipped = false,
    this.isMatched = false,
  });
}
