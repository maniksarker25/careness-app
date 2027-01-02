import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// Lets a horizontal list scroll with a vertical mouse wheel (desktop).
class WheelHorizontalScroll extends StatefulWidget {
  const WheelHorizontalScroll({super.key, required this.builder});

  final Widget Function(ScrollController controller) builder;

  @override
  State<WheelHorizontalScroll> createState() => _WheelHorizontalScrollState();
}

class _WheelHorizontalScrollState extends State<WheelHorizontalScroll> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || !_controller.hasClients) return;
    final delta = event.scrollDelta;
    // Only vertical wheel movement; horizontal is handled by the scrollable
    if (delta.dy.abs() <= delta.dx.abs()) return;
    final position = _controller.position;
    final target = (position.pixels + delta.dy)
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    if (target != position.pixels) {
      GestureBinding.instance.pointerSignalResolver.register(event, (_) {
        _controller.jumpTo(target);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerSignal: _onPointerSignal,
      child: widget.builder(_controller),
    );
  }
}
