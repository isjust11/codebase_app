import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:codebase_app/app/router/app_router.dart';
import 'package:codebase_app/gen/i18n/generated_locales/l10n.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/core/widgets/widget.dart';

class HeaderTypingWidget extends StatefulWidget {
  const HeaderTypingWidget({super.key});

  @override
  State<HeaderTypingWidget> createState() => _HeaderTypingWidgetState();
}

class _HeaderTypingWidgetState extends State<HeaderTypingWidget> {
  late final List<String> _messages = [
    AppLocalizations.current.todayYouFeel,
    AppLocalizations.current.youCanSearch,
  ];
  int _messageIndex = 0;
  int _charIndex = 0;
  bool _deleting = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _tick(const Duration(milliseconds: 90));
  }

  void _tick(Duration interval) {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (timer) {
      if (!mounted) return;
      final text = _messages[_messageIndex];
      if (!_deleting) {
        if (_charIndex < text.length) {
          setState(() => _charIndex++);
          return;
        }
        timer.cancel();
        Future.delayed(const Duration(milliseconds: 1100), () {
          if (!mounted) return;
          setState(() => _deleting = true);
          _tick(const Duration(milliseconds: 36));
        });
        return;
      }
      if (_charIndex > 0) {
        setState(() => _charIndex--);
        return;
      }
      timer.cancel();
      setState(() {
        _deleting = false;
        _messageIndex = (_messageIndex + 1) % _messages.length;
      });
      Future.delayed(const Duration(milliseconds: 400), () {
        if (!mounted) return;
        _tick(const Duration(milliseconds: 90));
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final shown = _charIndex == 0
        ? ' '
        : _messages[_messageIndex].substring(0, _charIndex);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push(AppRoutes.search),
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tokens.border.withValues(alpha: 0.55)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: tokens.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: tokens.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: BaseTextLabel(
                    shown,
                    color: tokens.hint,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
