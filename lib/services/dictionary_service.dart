import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/dictionary_entry.dart';

class WordNotFoundException implements Exception {
  final String message;
  WordNotFoundException([this.message = 'Word not found']);

  @override
  String toString() => message;
}

class NoInternetException implements Exception {
  final String message;
  NoInternetException([this.message = 'No internet connection']);

  @override
  String toString() => message;
}

class DictionaryService {
  DictionaryService({http.Client? client}) : _client = client ?? http.Client();

  static const _baseAuthority = 'api.dictionaryapi.dev';
  final http.Client _client;

  Future<List<DictionaryEntry>> fetchWord(String term) async {
    final query = term.trim().toLowerCase();
    if (query.isEmpty) {
      throw ArgumentError('The word to search cannot be empty');
    }

    final uri = Uri.https(_baseAuthority, '/api/v2/entries/en/$query');
    try {
      final response = await _client.get(uri);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List<dynamic>;
        return data
            .map(
              (item) => DictionaryEntry.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      }
      if (response.statusCode == 404) {
        throw WordNotFoundException();
      }
      throw Exception(
        'Cannot search for words at the moment. Error code: ${response.statusCode}',
      );
    } on SocketException {
      throw NoInternetException();
    }
  }

  void dispose() {
    _client.close();
  }
}
