// lib/providers/game_provider.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/memory_card.dart';

class GameProvider extends ChangeNotifier {
  // ── 8 mobile-programming themed card faces ──────────────────────────────────
  static const _contents = [
    CardContent(
      icon: Icons.android,
      label: 'Android',
      color: Color(0xFF3DDC84),
    ),
    CardContent(
      icon: Icons.phone_iphone,
      label: 'iOS',
      color: Color(0xFF007AFF),
    ),
    CardContent(
      icon: Icons.developer_mode,
      label: 'Flutter',
      color: Color(0xFF54C5F8),
    ),
    CardContent(
      icon: Icons.bug_report,
      label: 'Debug',
      color: Color(0xFFFF6B6B),
    ),
    CardContent(
      icon: Icons.api,
      label: 'REST API',
      color: Color(0xFFFF9800),
    ),
    CardContent(
      icon: Icons.cloud,
      label: 'Firebase',
      color: Color(0xFFFFC107),
    ),
    CardContent(
      icon: Icons.storage,
      label: 'Database',
      color: Color(0xFF9C27B0),
    ),
    CardContent(
      icon: Icons.wifi,
      label: 'Network',
      color: Color(0xFF00BCD4),
    ),
  ];

  List<MemoryCard> _cards = [];
  List<MemoryCard> get cards => List.unmodifiable(_cards);

  int _moves = 0;
  int get moves => _moves;

  int _matches = 0;
  int get matches => _matches;

  bool get isGameWon => _matches == _contents.length;

  // At most two cards can be "flipped but not yet matched"
  final List<MemoryCard> _flippedPending = [];
  bool _lockBoard = false;

  GameProvider() {
    _init();
  }

  // ── Build & shuffle the deck ────────────────────────────────────────────────
  void _init() {
    _moves   = 0;
    _matches = 0;
    _flippedPending.clear();
    _lockBoard = false;

    final deck = <MemoryCard>[];
    for (int i = 0; i < _contents.length; i++) {
      deck.add(MemoryCard(id: i * 2,     pairId: i, content: _contents[i]));
      deck.add(MemoryCard(id: i * 2 + 1, pairId: i, content: _contents[i]));
    }
    deck.shuffle();

    // Re-assign sequential IDs after shuffling so indices match the list
    _cards = List.generate(
      deck.length,
      (idx) => MemoryCard(
        id:      idx,
        pairId:  deck[idx].pairId,
        content: deck[idx].content,
      ),
    );

    notifyListeners();
  }

  // ── Player taps a card ──────────────────────────────────────────────────────
  void flipCard(int cardId) {
    if (_lockBoard) return;

    final card = _cards[cardId];
    if (card.isFlipped || card.isMatched) return;

    card.isFlipped = true;
    _flippedPending.add(card);
    notifyListeners();

    if (_flippedPending.length == 2) {
      _moves++;
      _checkMatch();
    }
  }

  void _checkMatch() {
    final a = _flippedPending[0];
    final b = _flippedPending[1];

    if (a.pairId == b.pairId) {
      // ✅ Match
      a.isMatched = true;
      b.isMatched = true;
      _matches++;
      _flippedPending.clear();
      notifyListeners();
    } else {
      // ❌ No match – flip back after short delay
      _lockBoard = true;
      Timer(const Duration(milliseconds: 900), () {
        a.isFlipped = false;
        b.isFlipped = false;
        _flippedPending.clear();
        _lockBoard = false;
        notifyListeners();
      });
    }
  }

  // ── Restart ─────────────────────────────────────────────────────────────────
  void restart() => _init();
}
