import 'package:material_ui/material_ui.dart';
import 'package:voto_tracker/theme/app_motion.dart';

/// Pagina di un compito aperto da un menu (UI Constitution, "Modal page"):
/// sale dal bordo in basso sopra la pagina, che si scurisce, e ci torna quando
/// si chiude con la X o con Salva. Con "Rimuovi animazioni" solo dissolvenza.
class ModalPageRoute<T> extends PageRoute<T> {
  ModalPageRoute({required this.builder, super.settings})
    : super(fullscreenDialog: true);

  final WidgetBuilder builder;

  @override
  bool get opaque => false;

  @override
  bool get maintainState => true;

  @override
  Color? get barrierColor => Colors.black.withValues(alpha: 0.32);

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration => AppMotion.surface;

  @override
  Duration get reverseTransitionDuration => AppMotion.standard;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => builder(context);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return FadeTransition(opacity: animation, child: child);
    }
    return SlideTransition(
      position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
        CurvedAnimation(
          parent: animation,
          curve: AppMotion.springSurface,
          reverseCurve: AppMotion.exit.flipped,
        ),
      ),
      child: child,
    );
  }
}
