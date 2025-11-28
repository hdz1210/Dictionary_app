class DictionaryEntry {
  final String word;
  final List<Phonetic> phonetics;
  final List<Meaning> meanings;

  const DictionaryEntry({
    required this.word,
    required this.phonetics,
    required this.meanings,
  });

  factory DictionaryEntry.fromJson(Map<String, dynamic> json) {
    final phoneticsJson = json['phonetics'] as List<dynamic>? ?? [];
    final meaningsJson = json['meanings'] as List<dynamic>? ?? [];

    // Parse phonetics array
    final phoneticsList = phoneticsJson
        .map((item) => Phonetic.fromJson(item as Map<String, dynamic>))
        .toList();

    // If phonetics array is empty or has no text, try to use top-level 'phonetic' field
    final topLevelPhonetic = json['phonetic'] as String?;
    if (topLevelPhonetic != null && topLevelPhonetic.isNotEmpty) {
      // Check if we already have a phonetic with text
      final hasTextPhonetic = phoneticsList.any((p) => p.text.isNotEmpty);
      if (!hasTextPhonetic) {
        // Add the top-level phonetic as a fallback
        phoneticsList.insert(0, Phonetic(text: topLevelPhonetic, audio: ''));
      }
    }

    return DictionaryEntry(
      word: json['word'] as String? ?? '',
      phonetics: phoneticsList,
      meanings: meaningsJson
          .map((item) => Meaning.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  String? get firstPhoneticText {
    for (final phonetic in phonetics) {
      if (phonetic.text.isNotEmpty) {
        return phonetic.text;
      }
    }
    return null;
  }

  String? get firstAudioUrl {
    for (final phonetic in phonetics) {
      if (phonetic.audio.isNotEmpty) {
        return phonetic.audio;
      }
    }
    return null;
  }
}

class Phonetic {
  final String text;
  final String audio;

  const Phonetic({required this.text, required this.audio});

  factory Phonetic.fromJson(Map<String, dynamic> json) {
    return Phonetic(
      text: json['text'] as String? ?? '',
      audio: json['audio'] as String? ?? '',
    );
  }
}

class Meaning {
  final String partOfSpeech;
  final List<String> synonyms;
  final List<String> antonyms;
  final List<DefinitionEntry> definitions;

  const Meaning({
    required this.partOfSpeech,
    required this.synonyms,
    required this.antonyms,
    required this.definitions,
  });

  factory Meaning.fromJson(Map<String, dynamic> json) {
    final definitionsJson = json['definitions'] as List<dynamic>? ?? [];
    return Meaning(
      partOfSpeech: json['partOfSpeech'] as String? ?? '',
      synonyms: (json['synonyms'] as List<dynamic>? ?? [])
          .cast<String>()
          .toList(),
      antonyms: (json['antonyms'] as List<dynamic>? ?? [])
          .cast<String>()
          .toList(),
      definitions: definitionsJson
          .map((item) => DefinitionEntry.fromJson(item))
          .toList(),
    );
  }
}

class DefinitionEntry {
  final String definition;
  final String example;
  final List<String> synonyms;
  final List<String> antonyms;

  const DefinitionEntry({
    required this.definition,
    required this.example,
    required this.synonyms,
    required this.antonyms,
  });

  factory DefinitionEntry.fromJson(Map<String, dynamic> json) {
    return DefinitionEntry(
      definition: json['definition'] as String? ?? '',
      example: json['example'] as String? ?? '',
      synonyms: (json['synonyms'] as List<dynamic>? ?? [])
          .cast<String>()
          .toList(),
      antonyms: (json['antonyms'] as List<dynamic>? ?? [])
          .cast<String>()
          .toList(),
    );
  }
}
