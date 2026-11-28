import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// Lets a horizontal list react to a vertical mouse wheel (macOS / desktop),
/// which Flutter does not do by default. Touch and trackpad dragging keep
/// working as before.
///
/// Usage: `WheelHorizontalScroll(builder: (controller) => ListView(controller: controller, scrollDirection: Axis.horizontal, ...))`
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
    // only translate mostly-vertical wheel movement; horizontal deltas are
    // already handled by the scrollable itself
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
