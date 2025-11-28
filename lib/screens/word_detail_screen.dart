import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../models/dictionary_entry.dart';

class WordDetailScreen extends StatefulWidget {
  const WordDetailScreen({super.key, required this.entry});

  final DictionaryEntry entry;

  @override
  State<WordDetailScreen> createState() => _WordDetailScreenState();
}

class _WordDetailScreenState extends State<WordDetailScreen> {
  late final AudioPlayer _player;
  bool _isPlaying = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _player.onPlayerComplete.listen((_) {
      setState(() => _isPlaying = false);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _playAudio() async {
    final url = widget.entry.firstAudioUrl;
    if (url == null || url.isEmpty) {
      setState(() => _error = 'No audio available.');
      return;
    }
    try {
      setState(() {
        _isPlaying = true;
        _error = null;
      });
      await _player.stop();
      await _player.play(UrlSource(url));
    } catch (_) {
      setState(() {
        _isPlaying = false;
        _error = 'Cannot play audio.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final accentColor = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: Text(entry.word), elevation: 0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Word title
              Text(
                entry.word,
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              // Phonetics
              if (entry.phonetics.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: entry.phonetics
                      .where((p) => p.text.isNotEmpty)
                      .map(
                        (p) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            p.text,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              const SizedBox(height: 20),
              // Audio button
              if (entry.firstAudioUrl != null)
                Material(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _isPlaying ? null : _playAudio,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _isPlaying ? Icons.pause : Icons.volume_up,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _isPlaying
                                ? 'Playing...'
                                : 'Listen to pronunciation',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _error!,
                    style: TextStyle(color: Colors.red.shade600, fontSize: 14),
                  ),
                ),
              const SizedBox(height: 32),
              // Meanings
              ...entry.meanings.map(
                (meaning) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _MeaningTile(meaning: meaning),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MeaningTile extends StatelessWidget {
  const _MeaningTile({required this.meaning});

  final Meaning meaning;

  @override
  Widget build(BuildContext context) {
    final accentColor = Theme.of(context).colorScheme.primary;
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        title: Text(
          meaning.partOfSpeech.isEmpty ? 'Meaning' : meaning.partOfSpeech,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...meaning.definitions.asMap().entries.map(
                (entry) => Padding(
                  padding: EdgeInsets.only(
                    bottom: entry.key < meaning.definitions.length - 1 ? 20 : 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 4, right: 8),
                            child: Text(
                              '•',
                              style: TextStyle(
                                fontSize: 16,
                                color: accentColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              entry.value.definition,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.black87,
                                height: 1.6,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (entry.value.example.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8, left: 24),
                          child: Text(
                            '"${entry.value.example}"',
                            style: TextStyle(
                              fontSize: 14,
                              fontStyle: FontStyle.italic,
                              color: Colors.grey.shade600,
                              height: 1.5,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (meaning.synonyms.isNotEmpty) ...[
                const SizedBox(height: 16),
                _ChipsSection(
                  label: 'Synonyms',
                  items: meaning.synonyms,
                  color: accentColor,
                ),
              ],
              if (meaning.antonyms.isNotEmpty) ...[
                const SizedBox(height: 12),
                _ChipsSection(
                  label: 'Antonyms',
                  items: meaning.antonyms,
                  color: Colors.red.shade400,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ChipsSection extends StatelessWidget {
  const _ChipsSection({
    required this.label,
    required this.items,
    required this.color,
  });

  final String label;
  final List<String> items;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: items
              .take(15)
              .map(
                (word) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: color.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    word,
                    style: TextStyle(
                      fontSize: 14,
                      color: color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
