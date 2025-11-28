import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/dictionary_entry.dart';
import '../services/dictionary_service.dart';

class DictionaryProvider extends ChangeNotifier {
  DictionaryProvider({DictionaryService? service})
    : _service = service ?? DictionaryService() {
    _restoreHistory();
  }

  static const _historyKey = 'search_history';
  static const _maxHistory = 10; // Giới hạn để phù hợp với 2 dòng hiển thị

  final DictionaryService _service;

  bool _isLoading = false;
  String? _error;
  List<DictionaryEntry> _entries = [];
  List<String> _history = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<DictionaryEntry> get entries => _entries;
  List<String> get history => List.unmodifiable(_history);
  bool get hasResult => _entries.isNotEmpty;

  Future<void> search(String term) async {
    final query = term.trim();
    if (query.isEmpty) {
      _setError('Please enter the word you want to look up.');
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await _service.fetchWord(query);
      _entries = results;
      _addToHistory(query);
    } on WordNotFoundException catch (error) {
      _entries = [];
      _setError(error.message);
    } on NoInternetException catch (error) {
      _entries = [];
      _setError(error.message);
    } catch (_) {
      _entries = [];
      _setError('An error has occurred, please try again.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> _addToHistory(String term) async {
    _history.remove(term);
    _history.insert(0, term);
    if (_history.length > _maxHistory) {
      _history = _history.sublist(0, _maxHistory);
    }
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_historyKey, _history);
  }

  Future<void> _restoreHistory() async {
    final prefs = await SharedPreferences.getInstance();
    _history = prefs.getStringList(_historyKey) ?? [];
    notifyListeners();
  }

  void _setError(String message) {
    _error = message;
    notifyListeners();
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }
}
