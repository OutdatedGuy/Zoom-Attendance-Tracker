import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_ui/material_ui.dart';

/// A widget that provides a loading overlay for its child widget.
class OverlayLoader extends StatelessWidget {
  /// Creates an [OverlayLoader] widget.
  const OverlayLoader({super.key, required this.child});

  /// The child widget over which the loader overlay will be displayed.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LoaderOverlay(
      overlayColor: const Color.fromARGB(128, 0, 0, 0),
      overlayWidgetBuilder: (progress) {
        return const Center(
          child: SizedBox(width: 69, height: 69, child: LoadingIndicator()),
        );
      },
      child: child,
    );
  }
}
