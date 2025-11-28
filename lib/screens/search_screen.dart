import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/dictionary_entry.dart';
import '../providers/dictionary_provider.dart';
import 'word_detail_screen.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import '../services/analytics_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() {
        _hasText = _controller.text.isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submitSearch(DictionaryProvider provider) async {
    final searchTerm = _controller.text.trim();
    if (searchTerm.isEmpty) return;
    _focusNode.unfocus();
    await AnalyticsService.instance.logSearch(searchTerm);
    provider.search(searchTerm);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DictionaryProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Dictionary Lookup')),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      decoration: InputDecoration(
                        hintText: 'Enter the word to look up...',
                        // prefixIcon: const Icon(
                        //   Icons.search,
                        //   color: Colors.grey,
                        // ),
                        suffixIcon: _hasText
                            ? IconButton(
                                icon: const Icon(
                                  Icons.clear,
                                  color: Colors.grey,
                                ),
                                onPressed: () {
                                  _controller.clear();
                                  _focusNode.unfocus();
                                },
                              )
                            : IconButton(
                                icon: Icon(
                                  Icons.search,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                onPressed: provider.isLoading
                                    ? null
                                    : () => _submitSearch(provider),
                              ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: Theme.of(context).colorScheme.primary,
                            width: 2,
                          ),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _submitSearch(provider),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (provider.history.isNotEmpty)
                    _HistorySection(
                      history: provider.history,
                      onSelect: (value) {
                        _controller.text = value;
                        _submitSearch(provider);
                      },
                    ),
                  const SizedBox(height: 16),
                  Expanded(child: _buildResultArea(provider)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildResultArea(DictionaryProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null) {
      return Center(
        child: Card(
          color: Colors.red.shade50,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              provider.error!,
              style: TextStyle(color: Colors.red.shade600, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    if (!provider.hasResult) {
      return Center(
        child: Text(
          'Enter a word and press Search to see its meaning.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
        ),
      );
    }

    return AnimatedOpacity(
      opacity: provider.hasResult ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      child: ListView.separated(
        itemCount: provider.entries.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final entry = provider.entries[index];
          return _WordCard(
            entry: entry,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => WordDetailScreen(entry: entry)),
            ),
          );
        },
      ),
    );
  }
}

class _HistorySection extends StatelessWidget {
  const _HistorySection({required this.history, required this.onSelect});

  final List<String> history;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent search history',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade800,
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            // Tính toán số items có thể hiển thị trong 2 dòng
            // Giả sử mỗi chip trung bình ~80-100px width (bao gồm padding và text)
            // Spacing: 8px
            final availableWidth = constraints.maxWidth;
            final chipSpacing = 8.0;
            final estimatedChipWidth =
                90.0; // Ước tính width trung bình của mỗi chip

            // Tính số items có thể fit trong 1 dòng
            final itemsPerLine =
                ((availableWidth + chipSpacing) /
                        (estimatedChipWidth + chipSpacing))
                    .floor();

            // Giới hạn trong 2 dòng, tối thiểu 4 items, tối đa 12 items
            final maxItems = (itemsPerLine * 2).clamp(4, 12);

            // Lấy số items tối đa có thể hiển thị (chỉ lấy items mới nhất)
            final displayHistory = history.take(maxItems).toList();

            // Chia thành 2 dòng để đảm bảo chỉ hiển thị trong 2 dòng
            final firstLineItems = displayHistory.take(itemsPerLine).toList();
            final secondLineItems = displayHistory
                .skip(itemsPerLine)
                .take(itemsPerLine)
                .toList();

            Widget buildChip(String term) {
              return Material(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => onSelect(term),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Text(
                      term,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade800,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (firstLineItems.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: firstLineItems.map(buildChip).toList(),
                  ),
                if (secondLineItems.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: secondLineItems.map(buildChip).toList(),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _WordCard extends StatelessWidget {
  const _WordCard({required this.entry, required this.onTap});

  final DictionaryEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      entry.word,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),
              if (entry.firstPhoneticText != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    entry.firstPhoneticText!,
                    style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                entry.meanings.isNotEmpty &&
                        entry.meanings.first.definitions.isNotEmpty
                    ? entry.meanings.first.definitions.first.definition
                    : 'No definition available.',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade800,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
