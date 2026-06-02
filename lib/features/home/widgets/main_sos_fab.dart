import 'package:flutter/material.dart';
import 'package:yanyana_p/features/home/home_palette.dart';
/// Ortada yükseltilmiş SOS / PTT butonu ([MainPage] floatingActionButton).
class MainSosFab extends StatefulWidget {
  const MainSosFab({
    super.key,
    required this.onPressed,
    required this.busy,
    this.onPttStart,
    this.onPttEnd,
  });

  final VoidCallback onPressed;
  final bool busy;
  final VoidCallback? onPttStart;
  final VoidCallback? onPttEnd;

  @override
  State<MainSosFab> createState() => _MainSosFabState();
}

class _MainSosFabState extends State<MainSosFab> {
  static const _holdThreshold = Duration(milliseconds: 380);

  bool _pressed = false;
  bool _pttActive = false;
  DateTime? _pointerDownAt;
  bool _pointerDown = false;

  void _startPtt() {
    if (_pttActive || widget.busy || widget.onPttStart == null) return;
    _pttActive = true;
    widget.onPttStart!();
  }

  void _endPtt() {
    if (!_pttActive) return;
    _pttActive = false;
    widget.onPttEnd?.call();
  }

  void _onPointerDown() {
    _pointerDown = true;
    _pointerDownAt = DateTime.now();
    setState(() => _pressed = true);
    Future<void>.delayed(_holdThreshold, () {
      if (!_pointerDown || !mounted) return;
      _startPtt();
    });
  }

  void _onPointerUp() {
    final wasPtt = _pttActive;
    final downAt = _pointerDownAt;
    _pointerDown = false;
    _pointerDownAt = null;
    setState(() => _pressed = false);

    if (wasPtt) {
      _endPtt();
      return;
    }

    final elapsed = downAt != null
        ? DateTime.now().difference(downAt)
        : _holdThreshold;
    if (elapsed < _holdThreshold && !widget.busy) {
      widget.onPressed();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'SOS acil butonu. Basılı tut: telsiz modu.',
      child: Listener(
        onPointerDown: (_) => _onPointerDown(),
        onPointerUp: (_) => _onPointerUp(),
        onPointerCancel: (_) => _onPointerUp(),
        child: AnimatedScale(
          scale: _pressed ? 0.94 : 1,
          duration: const Duration(milliseconds: 100),
          child: FloatingActionButton(
            onPressed: null,
            elevation: 8,
            backgroundColor: _pttActive
                ? HomePalette.softCoral.withValues(alpha: 0.85)
                : HomePalette.softCoral,
            child: widget.busy
                ? const SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : _pttActive
                    ? const Icon(Icons.mic_rounded, color: Colors.white, size: 30)
                    : const Text(
                        'SOS',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 17,
                          letterSpacing: 0.5,
                        ),
                      ),
          ),
        ),
      ),
    );
  }
}
