import 'dart:async';

import 'package:flutter/material.dart';
import 'package:yanyana_p/core/services/profile_service.dart';
import 'package:yanyana_p/core/services/recent_accounts_service.dart';
import 'package:yanyana_p/core/theme/theme.dart';
import 'package:yanyana_p/core/utils/app_utils.dart';

/// E-posta önerileri — giriş: Firestore + cihaz (1 harf, gecikmesiz); kayıt: cihaz (2 harf).
class RecentEmailField extends StatefulWidget {
  const RecentEmailField({
    super.key,
    required this.controller,
    this.validator,
    this.label = 'E-posta',
    this.hint = 'ornek@mail.com',
    this.forLogin = false,
  });

  final TextEditingController controller;
  final String? Function(String?)? validator;
  final String label;
  final String hint;
  final bool forLogin;

  @override
  State<RecentEmailField> createState() => _RecentEmailFieldState();
}

class _RecentEmailFieldState extends State<RecentEmailField> {
  final _focusNode = FocusNode();
  Timer? _debounce;
  Timer? _hideSuggestionsTimer;
  List<String> _suggestions = const [];
  bool _loading = false;
  bool _pickingSuggestion = false;
  List<String> _cachedLocal = const [];
  int _searchGeneration = 0;

  int get _minChars => widget.forLogin ? 1 : 2;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
    _focusNode.addListener(_onFocusChanged);
    _reloadLocalCache();
  }

  Future<void> _reloadLocalCache() async {
    final list = await RecentAccountsService.instance.getRecentEmails();
    if (mounted) setState(() => _cachedLocal = list);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _hideSuggestionsTimer?.cancel();
    widget.controller.removeListener(_onTextChanged);
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus) {
      _hideSuggestionsTimer?.cancel();
      _onTextChanged();
      return;
    }
    if (_pickingSuggestion) return;

    _hideSuggestionsTimer?.cancel();
    _hideSuggestionsTimer = Timer(const Duration(milliseconds: 180), () {
      if (!mounted || _focusNode.hasFocus || _pickingSuggestion) return;
      setState(() => _suggestions = const []);
    });
  }

  List<String> _filterLocalSync(String text) {
    final prefix = text.trim().toLowerCase();
    if (prefix.length < _minChars) return [];
    return _cachedLocal
        .where((e) => e.toLowerCase().startsWith(prefix))
        .take(8)
        .toList();
  }

  void _onTextChanged() {
    _debounce?.cancel();
    final text = widget.controller.text;
    if (text.trim().length < _minChars) {
      setState(() {
        _suggestions = const [];
        _loading = false;
      });
      return;
    }

    if (widget.forLogin) {
      final instant = _filterLocalSync(text);
      setState(() {
        _suggestions = _excludeCurrent(instant);
        _loading = true;
      });
      _fetchLoginSuggestions(text);
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 200), () {
      _fetchLocalOnly(text);
    });
  }

  List<String> _excludeCurrent(List<String> emails) {
    final current = widget.controller.text.trim().toLowerCase();
    return emails.where((e) => e.toLowerCase() != current).toList();
  }

  Future<void> _fetchLocalOnly(String text) async {
    setState(() => _loading = true);
    try {
      final emails = await RecentAccountsService.instance.filterByPrefix(
        text,
        minLength: 1,
      );
      if (!mounted) return;
      setState(() {
        _suggestions = _excludeCurrent(emails);
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _suggestions = const [];
        _loading = false;
      });
    }
  }

  Future<void> _fetchLoginSuggestions(String text) async {
    final generation = ++_searchGeneration;
    try {
      final server =
          await ProfileService.instance.searchRegisteredEmails(text);
      if (!mounted || generation != _searchGeneration) return;
      final local = _filterLocalSync(text);
      final merged = <String>{
        ...local,
        ...server,
      }.toList()
        ..sort();
      setState(() {
        _suggestions = _excludeCurrent(merged.take(8).toList());
        _loading = false;
      });
    } catch (_) {
      if (!mounted || generation != _searchGeneration) return;
      final local = _filterLocalSync(text);
      setState(() {
        _suggestions = _excludeCurrent(local);
        _loading = false;
      });
    }
  }

  void hideSuggestions() {
    _hideSuggestionsTimer?.cancel();
    setState(() => _suggestions = const []);
  }

  List<String> get _autofillHints => widget.forLogin
      ? const [AutofillHints.username, AutofillHints.email]
      : const [AutofillHints.email];

  void _pick(String email) {
    _pickingSuggestion = true;
    _hideSuggestionsTimer?.cancel();
    _searchGeneration++;

    widget.controller.value = TextEditingValue(
      text: email,
      selection: TextSelection.collapsed(offset: email.length),
    );

    setState(() {
      _suggestions = const [];
      _loading = false;
    });

    _focusNode.requestFocus();

    Future.microtask(() {
      _pickingSuggestion = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final showSuggestions =
        _focusNode.hasFocus && (_suggestions.isNotEmpty || _loading);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: widget.controller,
          focusNode: _focusNode,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          enableSuggestions: false,
          autofillHints: _autofillHints,
          textInputAction: TextInputAction.next,
          onEditingComplete: () {
            if (widget.forLogin) {
              FocusScope.of(context).nextFocus();
            }
          },
          validator: widget.validator ?? AppUtils.validateEmailField,
          style: const TextStyle(
            color: YanYanaColors.textDark,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.hint,
            prefixIcon: const Icon(
              Icons.email_outlined,
              color: YanYanaColors.primary,
              size: 21,
            ),
            suffixIcon: _loading && widget.forLogin
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : (_loading
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : null),
            filled: true,
            fillColor: YanYanaColors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: YanYanaColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: YanYanaColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(
                color: YanYanaColors.primary,
                width: 1.8,
              ),
            ),
          ),
        ),
        if (showSuggestions) ...[
          const SizedBox(height: 6),
          ExcludeSemantics(
            child: Material(
              elevation: 6,
              shadowColor: Colors.black26,
              borderRadius: BorderRadius.circular(16),
              color: YanYanaColors.surface,
              clipBehavior: Clip.antiAlias,
              child: _loading && _suggestions.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(14),
                      child: Text(
                        'Eşleşen hesaplar aranıyor…',
                        style: TextStyle(
                          color: YanYanaColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < _suggestions.length; i++) ...[
                          if (i > 0) const Divider(height: 1),
                          _SuggestionTile(
                            email: _suggestions[i],
                            onSelect: () => _pick(_suggestions[i]),
                          ),
                        ],
                      ],
                    ),
            ),
          ),
        ],
      ],
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({
    required this.email,
    required this.onSelect,
  });

  final String email;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => onSelect(),
      child: InkWell(
        onTap: onSelect,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              const Icon(
                Icons.person_outline_rounded,
                color: YanYanaColors.primary,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  email,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: YanYanaColors.textDark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
