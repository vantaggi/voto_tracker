import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';
import 'package:voto_tracker/theme/app_motion.dart';

/// Pagina che nasce dal pulsante o dalla riga che la apre e ci rientra quando
/// si chiude (UI Constitution, N10 "Page from its button" e N6 "Row to
/// detail"). Il contenitore cresce dai bordi e dal raggio di [origin] a tutto
/// lo schermo con la molla di superficie, in tutti e due i versi; la pagina è
/// già alla sua misura finale, mai scalata, e compare in dissolvenza dopo il
/// contenitore. Il pulsante si rimisura a ogni fotogramma: se alla chiusura
/// non c'è più, la pagina si chiude con una dissolvenza. Con "Rimuovi
/// animazioni" solo dissolvenza. Controllo UI del 31/12, voce 4.
class GrowFromRoute<T> extends PageRoute<T> {
  GrowFromRoute({
    required this.origin,
    required this.builder,
    this.originRadius = 24,
    super.settings,
  });

  /// Il pulsante o la riga da cui cresce la pagina.
  final BuildContext origin;
  final WidgetBuilder builder;
  final double originRadius;
  Rect? _lastRect;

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
  Duration get reverseTransitionDuration => AppMotion.surface;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => builder(context);

  Rect? _originRect(BuildContext context) {
    if (!origin.mounted) return null;
    final box = origin.findRenderObject();
    final overlay = Navigator.of(context).overlay?.context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return _lastRect =
        box.localToGlobal(Offset.zero, ancestor: overlay) & box.size;
  }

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
    final space = CurvedAnimation(
      parent: animation,
      curve: AppMotion.springSurface,
      reverseCurve: AppMotion.springSurface.flipped,
    );
    // Il contenuto entra quando il contenitore ha già preso spazio, ed esce
    // per primo.
    final body = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.15, 0.6, curve: AppMotion.enter),
    );
    return LayoutBuilder(
      // La misura vera della pagina, non quella del MediaQuery: possono
      // differire (finestre, test) e il ritaglio taglierebbe la pagina.
      builder: (context, constraints) => AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (context, child) {
          // Sempre la stessa struttura, anche a pagina aperta: cambiarla
          // ricreerebbe la pagina e ne perderebbe lo stato.
          final full = Offset.zero & constraints.biggest;
          final settled = animation.isCompleted;
          final from = settled ? full : (_originRect(context) ?? _lastRect);
          final t = from == null || settled ? 1.0 : space.value;
          final rect = Rect.lerp(from ?? full, full, t)!;
          final radius = lerpDouble(originRadius, 0, t.clamp(0.0, 1.0))!;
          final opacity = settled
              ? 1.0
              : from == null
              ? animation.value
              : body.value;
          return ClipRRect(
            clipper: _RectClipper(rect, radius),
            child: ColoredBox(
              // Vicino al pulsante il contenitore diventa trasparente: a fine
              // chiusura si rivede il pulsante vero, non una macchia.
              color: Theme.of(context).colorScheme.surface
                  .withValues(alpha: (t * 4).clamp(0.0, 1.0)),
              child: Opacity(opacity: opacity, child: child),
            ),
          );
        },
      ),
    );
  }
}

class _RectClipper extends CustomClipper<RRect> {
  _RectClipper(this.rect, this.radius);

  final Rect rect;
  final double radius;

  @override
  RRect getClip(Size size) =>
      RRect.fromRectAndRadius(rect, Radius.circular(radius));

  @override
  bool shouldReclip(_RectClipper old) =>
      old.rect != rect || old.radius != radius;
}

/// Finestra che compare con opacità e scala da `scale-popover` (0,96), con il
/// punto di partenza spostato verso ciò che è stato toccato ([context]), su un
/// velo che si scurisce (UI Constitution, M5). Si chiude più in fretta, con
/// `ease-exit`. Controllo UI del 31/12, voce 4.
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  final navigator = Navigator.of(context);
  final overlay = navigator.overlay?.context.findRenderObject();
  final box = context.findRenderObject();
  var origin = Alignment.center;
  if (box is RenderBox && box.hasSize && overlay is RenderBox) {
    final c = box.localToGlobal(
      box.size.center(Offset.zero),
      ancestor: overlay,
    );
    final s = overlay.size;
    // Solo uno spostamento verso il punto toccato: la finestra resta al
    // centro, cambia da dove cresce.
    origin = Alignment(
      ((c.dx / s.width) * 2 - 1).clamp(-1.0, 1.0),
      ((c.dy / s.height) * 2 - 1).clamp(-1.0, 1.0),
    );
  }
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.5),
    transitionDuration: AppMotion.fast,
    pageBuilder: (context, _, _) => SafeArea(child: Builder(builder: builder)),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.enter,
        reverseCurve: AppMotion.exit.flipped,
      );
      if (MediaQuery.disableAnimationsOf(context)) {
        return FadeTransition(opacity: curved, child: child);
      }
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          alignment: origin,
          scale: Tween(begin: 0.96, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}
