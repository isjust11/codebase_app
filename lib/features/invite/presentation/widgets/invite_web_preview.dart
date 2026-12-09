import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:codebase_app/core/network/api_constant.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/core/widgets/widget.dart';

typedef InviteFieldChangeCallback = void Function(String key, String value);
typedef InviteFieldFocusCallback = void Function(String key);

/// Modes:
/// - [url]: load a full page (template demo / published invite)
/// - [live]: EventLab `/preview?bare` + postMessage draft payload
///
/// [phoneFrame]:
/// - `null` (default): auto — no frame on phone, frame on tablet/wide
/// - `true` / `false`: force on/off
///
/// Live mode with [editable] pushes `editable: true` so Host enables
/// contentEditable TEXT slots and posts `eventlab:field-change` back.
class InviteWebPreview extends StatefulWidget {
  final String? url;
  final Map<String, dynamic>? livePayload;
  final bool? phoneFrame;
  final bool editable;
  final InviteFieldChangeCallback? onFieldChange;
  final InviteFieldFocusCallback? onFieldFocus;

  /// Shortest side above this → show decorative phone frame (tablet/desktop).
  static const double tabletShortestSide = 600;

  const InviteWebPreview.url({
    super.key,
    required this.url,
    this.phoneFrame,
  })  : livePayload = null,
        editable = false,
        onFieldChange = null,
        onFieldFocus = null;

  const InviteWebPreview.live({
    super.key,
    required Map<String, dynamic> this.livePayload,
    this.phoneFrame,
    this.editable = true,
    this.onFieldChange,
    this.onFieldFocus,
  }) : url = null;

  static bool shouldShowPhoneFrame(BuildContext context, {bool? override}) {
    if (override != null) return override;
    final shortest = MediaQuery.sizeOf(context).shortestSide;
    return shortest >= tabletShortestSide;
  }

  @override
  State<InviteWebPreview> createState() => _InviteWebPreviewState();
}

class _InviteWebPreviewState extends State<InviteWebPreview> {
  late final WebViewController _controller;
  bool _loading = true;
  String? _error;
  Timer? _pushTimer;
  DateTime? _lastInboundAt;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..addJavaScriptChannel(
        'EventLabBridge',
        onMessageReceived: _onBridgeMessage,
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) {
              setState(() {
                _loading = true;
                _error = null;
              });
            }
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
            _scheduleLivePush();
          },
          onWebResourceError: (err) {
            if (mounted) {
              setState(() {
                _loading = false;
                _error = err.description;
              });
            }
          },
        ),
      );
    _load();
  }

  void _onBridgeMessage(JavaScriptMessage message) {
    try {
      final raw = jsonDecode(message.message);
      if (raw is! Map) return;
      final type = raw['type']?.toString();
      if (type == 'eventlab:field-change') {
        final key = raw['key']?.toString();
        if (key == null || key.isEmpty) return;
        final value = raw['value']?.toString() ?? '';
        _lastInboundAt = DateTime.now();
        widget.onFieldChange?.call(key, value);
      } else if (type == 'eventlab:field-focus') {
        final key = raw['key']?.toString();
        if (key != null) widget.onFieldFocus?.call(key);
      }
    } catch (_) {}
  }

  @override
  void didUpdateWidget(covariant InviteWebPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.url != null && widget.url != oldWidget.url) {
      _load();
      return;
    }
    if (widget.livePayload == null) return;
    final changed =
        jsonEncode(widget.livePayload) != jsonEncode(oldWidget.livePayload) ||
            widget.editable != oldWidget.editable;
    if (!changed) return;

    // Avoid echo loop: Host just sent FIELD_CHANGE → Flutter updated values.
    final inboundRecent = _lastInboundAt != null &&
        DateTime.now().difference(_lastInboundAt!) <
            const Duration(milliseconds: 900);
    if (inboundRecent) return;

    _scheduleLivePush();
  }

  @override
  void dispose() {
    _pushTimer?.cancel();
    super.dispose();
  }

  void _load() {
    final target = widget.url ?? ApiConstant.livePreviewUrl;
    _controller.loadRequest(Uri.parse(target));
  }

  void _scheduleLivePush() {
    if (widget.livePayload == null) return;
    _pushTimer?.cancel();
    _pushTimer = Timer(const Duration(milliseconds: 350), _pushLivePayload);
  }

  Future<void> _pushLivePayload() async {
    final base = widget.livePayload;
    if (base == null) return;
    final payload = Map<String, dynamic>.from(base);
    if (widget.editable) {
      payload['editable'] = true;
    } else {
      payload.remove('editable');
    }
    final json = jsonEncode({
      'source': 'eventlab-admin',
      'type': 'eventlab:live-preview',
      'payload': payload,
    });
    final script = '''
(function(){
  try {
    window.postMessage($json, '*');
  } catch (e) {}
})();
''';
    try {
      await _controller.runJavaScript(script);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final showFrame = InviteWebPreview.shouldShowPhoneFrame(
      context,
      override: widget.phoneFrame,
    );

    final web = Stack(
      fit: StackFit.expand,
      children: [
        WebViewWidget(controller: _controller),
        if (_loading)
          ColoredBox(
            color: tokens.surface.withValues(alpha: 0.7),
            child: const Center(child: LoadingTemplate()),
          ),
        if (_error != null)
          ColoredBox(
            color: tokens.surface,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BaseTextLabel(
                      'Không tải được thiệp',
                      color: tokens.error,
                      fontWeight: FontWeight.w700,
                    ),
                    const SizedBox(height: 8),
                    BaseTextLabel(
                      _error!,
                      color: tokens.hint,
                      textAlign: TextAlign.center,
                      fontSize: 12,
                    ),
                    const SizedBox(height: 12),
                    BaseButton(
                      type: BaseButtonType.outline,
                      title: 'Thử lại',
                      animateOnInit: false,
                      onTap: _load,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );

    if (!showFrame) {
      return ClipRRect(child: web);
    }

    return Center(
      child: AspectRatio(
        aspectRatio: 9 / 18,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 360),
          decoration: BoxDecoration(
            color: tokens.title,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: tokens.border, width: 2),
          ),
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: web,
          ),
        ),
      ),
    );
  }
}
