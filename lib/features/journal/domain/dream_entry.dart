import 'package:flutter_riverpod/flutter_riverpod.dart';

class DreamEntry {
  final String id;
  final DateTime date;
  final String text;
  final String? insight;
  final List<Map<String, String>>? chatHistory;

  DreamEntry({
    required this.id,
    required this.date,
    required this.text,
    this.insight,
    this.chatHistory,
  });

  DreamEntry copyWith({
    String? id,
    DateTime? date,
    String? text,
    String? insight,
    List<Map<String, String>>? chatHistory,
  }) {
    return DreamEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      text: text ?? this.text,
      insight: insight ?? this.insight,
      chatHistory: chatHistory ?? this.chatHistory,
    );
  }
}

class JournalNotifier extends StateNotifier<List<DreamEntry>> {
  JournalNotifier() : super([]);

  void addDream(DreamEntry dream) {
    state = [...state, dream];
  }

  void updateDreamChat(String dreamId, List<Map<String, String>> history) {
    final index = state.indexWhere((d) => d.id == dreamId);
    if (index != -1) {
      final list = List<DreamEntry>.from(state);
      list[index] = list[index].copyWith(chatHistory: history);
      state = list;
    }
  }

  List<DreamEntry> getDreamsForDay(DateTime day) {
    return state.where((d) => 
        d.date.year == day.year && 
        d.date.month == day.month && 
        d.date.day == day.day).toList();
  }
}

// Provider global para manejar los sueños en memoria RAM (Local)
final journalProvider = StateNotifierProvider<JournalNotifier, List<DreamEntry>>((ref) {
  return JournalNotifier();
});
