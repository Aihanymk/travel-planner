import 'dart:async';

import 'package:flutter/material.dart';

/// Debounced: the API is asked 400 ms after the last keystroke, or at once
/// on Done.
class SearchField extends StatefulWidget {
  const SearchField({super.key, required this.query, required this.onSearch});

  final String query;
  final ValueChanged<String> onSearch;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  late final _controller = TextEditingController(text: widget.query);
  Timer? _debounce;

  @override
  void didUpdateWidget(SearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query != _controller.text.trim()) {
      _controller.text = widget.query;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _changed(String text) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 400),
      () => widget.onSearch(text),
    );
  }

  void _submitted(String text) {
    _debounce?.cancel();
    widget.onSearch(text);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: TextField(
        controller: _controller,
        onChanged: _changed,
        onSubmitted: _submitted,
        textInputAction: TextInputAction.search,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search),
          hintText: 'Search countries',
          border: OutlineInputBorder(),
          isDense: true,
        ),
      ),
    );
  }
}
