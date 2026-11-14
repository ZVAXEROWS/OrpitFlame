import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/models.dart';

class HistoryEntry {
  final String key, title, kind;
  final DateTime at;
  final Evidence? evidence;
  final Study? study;
  HistoryEntry({
    required this.key,
    required this.title,
    required this.kind,
    DateTime? at,
    this.evidence,
    this.study,
  }) : at = at ?? DateTime.now();
  Json toJson() => {
    'key': key,
    'title': title,
    'kind': kind,
    'at': at.toIso8601String(),
    'evidence': evidence?.toJson(),
    'study': study?.toJson(),
  };
  factory HistoryEntry.fromJson(Json j) => HistoryEntry(
    key: j['key'],
    title: j['title'],
    kind: j['kind'],
    at: DateTime.parse(j['at']),
    evidence: j['evidence'] == null ? null : Evidence.fromJson(j['evidence']),
    study: j['study'] == null ? null : Study.fromJson(j['study']),
  );
}

class LibraryState {
  final List<Study> bookmarks;
  final List<Evidence> highlights;
  final List<HistoryEntry> history;
  final bool ready;
  final String? error;
  const LibraryState({
    this.bookmarks = const [],
    this.highlights = const [],
    this.history = const [],
    this.ready = false,
    this.error,
  });
  bool saved(String id) => bookmarks.any((s) => s.id == id);
}

class LibraryCubit extends Cubit<LibraryState> {
  static const storageKey = 'orbitflame.library.v1';
  SharedPreferences? _storage;
  late final Future<void> _ready;
  Future<void> _writes = Future.value();
  LibraryCubit() : super(const LibraryState()) {
    _ready = _load();
  }
  Future<void> _load() async {
    try {
      _storage = await SharedPreferences.getInstance();
      final raw = _storage!.getString(storageKey);
      if (raw != null) {
        final j = jsonDecode(raw) as Json;
        if (!isClosed) {
          emit(
            LibraryState(
              ready: true,
              bookmarks: (j['bookmarks'] as List)
                  .map((x) => Study.fromJson(x))
                  .toList(),
              highlights: (j['highlights'] as List)
                  .map((x) => Evidence.fromJson(x))
                  .toList(),
              history: (j['history'] as List)
                  .map((x) => HistoryEntry.fromJson(x))
                  .toList(),
            ),
          );
        }
        return;
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          const LibraryState(
            ready: true,
            error:
                'Local storage is unavailable. Changes will last for this session.',
          ),
        );
        return;
      }
    }
    if (!isClosed) emit(const LibraryState(ready: true));
  }

  Future<void> _save(LibraryState next) async {
    if (isClosed) return;
    emit(next);
    final raw = jsonEncode({
      'bookmarks': next.bookmarks.map((s) => s.toJson()).toList(),
      'highlights': next.highlights.map((e) => e.toJson()).toList(),
      'history': next.history.map((h) => h.toJson()).toList(),
    });
    _writes = _writes
        .then((_) async {
          if (_storage != null && !await _storage!.setString(storageKey, raw)) {
            throw StateError('Storage failed');
          }
        })
        .catchError((Object _) {
          if (!isClosed) {
            emit(
              LibraryState(
                ready: true,
                bookmarks: state.bookmarks,
                highlights: state.highlights,
                history: state.history,
                error: 'Changes could not be saved on this device.',
              ),
            );
          }
        });
    await _writes;
  }

  LibraryState _next({
    List<Study>? bookmarks,
    List<Evidence>? highlights,
    List<HistoryEntry>? history,
  }) => LibraryState(
    ready: true,
    bookmarks: bookmarks ?? state.bookmarks,
    highlights: highlights ?? state.highlights,
    history: history ?? state.history,
    error: state.error,
  );
  Future<void> toggleBookmark(Study study) async {
    await _ready;
    await _save(
      _next(
        bookmarks: state.saved(study.id)
            ? state.bookmarks.where((s) => s.id != study.id).toList()
            : [study, ...state.bookmarks],
      ),
    );
  }

  Future<void> highlight(Evidence source) async {
    await _ready;
    await _save(
      _next(
        highlights: [
          source,
          ...state.highlights.where(
            (e) =>
                !(e.documentId == source.documentId &&
                    e.pdfPage == source.pdfPage &&
                    e.text == source.text &&
                    jsonEncode(e.regions) == jsonEncode(source.regions)),
          ),
        ],
      ),
    );
  }

  Future<void> removeHighlight(Evidence source) async {
    await _ready;
    await _save(
      _next(highlights: state.highlights.where((e) => e != source).toList()),
    );
  }

  Future<void> record(HistoryEntry entry) async {
    await _ready;
    await _save(
      _next(
        history: [
          entry,
          ...state.history.where((e) => e.key != entry.key),
        ].take(100).toList(),
      ),
    );
  }

  Future<void> search(String query) async {
    if (query.trim().isEmpty) return;
    await record(
      HistoryEntry(
        key: 'search:${query.trim()}',
        title: query.trim(),
        kind: 'search',
      ),
    );
  }

  Future<void> clearHistory() async {
    await _ready;
    await _save(_next(history: []));
  }
}
