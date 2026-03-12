import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:doc_scanner/l10n/app_localizations.dart';
import '../../core/utils/image_utils.dart';
import '../../providers/filter_provider.dart';
import '../page_review/page_review_screen.dart';

class FilterScreen extends ConsumerStatefulWidget {
  final List<String> imagePaths;

  const FilterScreen({super.key, required this.imagePaths});

  @override
  ConsumerState<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends ConsumerState<FilterScreen> {
  int _currentPage = 0;
  bool _isProcessing = false;
  final Map<int, Map<FilterType, String>> _filteredPaths = {};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selectedFilter = ref.watch(selectedFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.filter),
        actions: [
          TextButton(
            onPressed: _isProcessing ? null : _applyAndContinue,
            child: Text(l10n.next, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              itemCount: widget.imagePaths.length,
              onPageChanged: (i) => setState(() => _currentPage = i),
              itemBuilder: (context, index) {
                final path = _getDisplayPath(index, selectedFilter);
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(File(path), fit: BoxFit.contain),
                    if (_isProcessing)
                      const Center(child: CircularProgressIndicator()),
                  ],
                );
              },
            ),
          ),
          if (widget.imagePaths.length > 1)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                '${_currentPage + 1} / ${widget.imagePaths.length}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: FilterType.values.map((filter) {
                final isSelected = selectedFilter == filter;
                return GestureDetector(
                  onTap: () => _selectFilter(filter),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey,
                            width: isSelected ? 3 : 1,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(7),
                          child: Image.file(
                            File(widget.imagePaths[_currentPage]),
                            fit: BoxFit.cover,
                            colorBlendMode: _getBlendMode(filter),
                            color: _getFilterColor(filter),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _getFilterName(filter, l10n),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected
                              ? Theme.of(context).colorScheme.primary
                              : null,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  String _getDisplayPath(int index, FilterType filter) {
    if (filter == FilterType.original) return widget.imagePaths[index];
    return _filteredPaths[index]?[filter] ?? widget.imagePaths[index];
  }

  BlendMode? _getBlendMode(FilterType filter) {
    switch (filter) {
      case FilterType.grayscale:
        return BlendMode.saturation;
      case FilterType.blackAndWhite:
        return BlendMode.saturation;
      default:
        return null;
    }
  }

  Color? _getFilterColor(FilterType filter) {
    switch (filter) {
      case FilterType.grayscale:
      case FilterType.blackAndWhite:
        return Colors.grey;
      case FilterType.enhanced:
        return Colors.white.withValues(alpha: 0.1);
      default:
        return null;
    }
  }

  String _getFilterName(FilterType filter, AppLocalizations l10n) {
    switch (filter) {
      case FilterType.original:
        return l10n.original;
      case FilterType.blackAndWhite:
        return l10n.blackAndWhite;
      case FilterType.grayscale:
        return l10n.grayscale;
      case FilterType.enhanced:
        return l10n.enhanced;
    }
  }

  Future<void> _selectFilter(FilterType filter) async {
    ref.read(selectedFilterProvider.notifier).state = filter;
    if (filter == FilterType.original) return;

    if (_filteredPaths[_currentPage]?.containsKey(filter) == true) return;

    setState(() => _isProcessing = true);
    try {
      final outputDir = File(widget.imagePaths[_currentPage]).parent.path;
      final processedPath = await ImageUtils.applyFilter(
        widget.imagePaths[_currentPage],
        filter,
        outputDir,
      );
      _filteredPaths.putIfAbsent(_currentPage, () => {});
      _filteredPaths[_currentPage]![filter] = processedPath;
    } catch (_) {}
    if (mounted) setState(() => _isProcessing = false);
  }

  void _applyAndContinue() {
    final selectedFilter = ref.read(selectedFilterProvider);
    final processedPaths = <String>[];

    for (var i = 0; i < widget.imagePaths.length; i++) {
      if (selectedFilter == FilterType.original) {
        processedPaths.add(widget.imagePaths[i]);
      } else {
        processedPaths.add(
          _filteredPaths[i]?[selectedFilter] ?? widget.imagePaths[i],
        );
      }
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => PageReviewScreen(
          originalPaths: widget.imagePaths,
          processedPaths: processedPaths,
          filterType: selectedFilter,
        ),
      ),
    );
  }
}
