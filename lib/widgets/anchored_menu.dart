import 'package:material_ui/material_ui.dart';
import 'package:voto_tracker/theme/app_motion.dart';
import 'package:voto_tracker/utils/app_constants.dart';

/// Una voce di [AnchoredMenuButton]; [AnchoredMenuEntry.divider] separa i
/// gruppi (le voci distruttive vanno per ultime, dopo un separatore).
class AnchoredMenuEntry<T> {
  const AnchoredMenuEntry({
    required T this.value,
    required this.label,
    this.icon,
    this.enabled = true,
    this.destructive = false,
  });

  const AnchoredMenuEntry.divider()
    : value = null,
      label = '',
      icon = null,
      enabled = false,
      destructive = false;

  final T? value;
  final String label;
  final IconData? icon;
  final bool enabled;
  final bool destructive;

  bool get isDivider => value == null;
}

/// Pulsante ⋮ con il suo menu (UI Constitution, M1 e `Menus`): il menu si
/// apre subito sotto il pulsante senza coprirlo (sopra, se sotto non c'è
/// posto), cresce dall'angolo che tocca il pulsante con opacità e scala da
/// `scale-popover` in `duration-fast`, torna lì in `duration-instant`. Le voci
/// compaiono insieme. Controllo UI del 31/12, voce 27.
class AnchoredMenuButton<T> extends StatelessWidget {
  const AnchoredMenuButton({
    super.key,
    required this.tooltip,
    required this.entries,
    required this.onSelected,
    this.icon = Icons.more_vert,
  });

  final String tooltip;
  final List<AnchoredMenuEntry<T>> Function() entries;
  final ValueChanged<T> onSelected;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon),
      tooltip: tooltip,
      onPressed: () async {
        final picked = await showAnchoredMenu<T>(context, entries());
        if (picked != null) onSelected(picked);
      },
    );
  }
}

/// Apre il menu accanto al widget di [anchor] e restituisce la voce scelta.
Future<T?> showAnchoredMenu<T>(
  BuildContext anchor,
  List<AnchoredMenuEntry<T>> entries,
) {
  final box = anchor.findRenderObject()! as RenderBox;
  final navigator = Navigator.of(anchor);
  final overlay = navigator.overlay!.context.findRenderObject()! as RenderBox;
  final rect = box.localToGlobal(Offset.zero, ancestor: overlay) & box.size;
  return navigator.push(
    _AnchoredMenuRoute<T>(
      anchor: rect,
      entries: entries,
      barrierLabel: MaterialLocalizations.of(anchor).modalBarrierDismissLabel,
    ),
  );
}

class _AnchoredMenuRoute<T> extends PopupRoute<T> {
  _AnchoredMenuRoute({
    required this.anchor,
    required this.entries,
    required this.barrierLabel,
  });

  final Rect anchor;
  final List<AnchoredMenuEntry<T>> entries;

  @override
  final String barrierLabel;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  Duration get transitionDuration => AppMotion.fast;

  @override
  Duration get reverseTransitionDuration => AppMotion.instant;

  /// Sopra il pulsante se il pulsante sta nella metà bassa dello schermo.
  bool _above(Size screen) => anchor.center.dy > screen.height / 2;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final media = MediaQuery.of(context);
    final above = _above(media.size);
    final reduced = MediaQuery.disableAnimationsOf(context);
    final opacity = CurvedAnimation(
      parent: animation,
      curve: AppMotion.enter,
      reverseCurve: AppMotion.exit.flipped,
    );
    final menu = _MenuSurface<T>(entries: entries);
    return CustomSingleChildLayout(
      delegate: _MenuLayout(
        anchor: anchor,
        above: above,
        padding: media.padding,
      ),
      child: FadeTransition(
        opacity: opacity,
        child: reduced
            ? menu
            : ScaleTransition(
                // Dall'angolo che tocca il pulsante.
                alignment: above
                    ? AlignmentDirectional.bottomEnd.resolve(
                        Directionality.of(context),
                      )
                    : AlignmentDirectional.topEnd.resolve(
                        Directionality.of(context),
                      ),
                scale: Tween(begin: 0.96, end: 1.0).animate(opacity),
                child: menu,
              ),
      ),
    );
  }
}

class _MenuLayout extends SingleChildLayoutDelegate {
  _MenuLayout({
    required this.anchor,
    required this.above,
    required this.padding,
  });

  final Rect anchor;
  final bool above;
  final EdgeInsets padding;

  static const double _gap = 4;
  static const double _edge = 8;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final room = above
        ? anchor.top - _gap - padding.top - _edge
        : constraints.maxHeight - anchor.bottom - _gap - padding.bottom - _edge;
    return BoxConstraints(
      minWidth: 0,
      maxWidth: (constraints.maxWidth - 2 * _edge).clamp(0, 320),
      maxHeight: room.clamp(0, constraints.maxHeight),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final x = (anchor.right - childSize.width).clamp(
      _edge,
      (size.width - childSize.width - _edge).clamp(_edge, size.width),
    );
    final y = above
        ? anchor.top - _gap - childSize.height
        : anchor.bottom + _gap;
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_MenuLayout old) =>
      old.anchor != anchor || old.above != above || old.padding != padding;
}

class _MenuSurface<T> extends StatelessWidget {
  const _MenuSurface({required this.entries});

  final List<AnchoredMenuEntry<T>> entries;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    var focused = false;
    return Material(
      color: cs.surfaceContainer,
      elevation: 3,
      shadowColor: cs.shadow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppShapes.medium),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 200),
        child: IntrinsicWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in entries)
                  if (e.isDivider)
                    const Divider(height: AppSpacing.l)
                  else
                    Builder(
                      builder: (context) {
                        final autofocus = !focused && e.enabled;
                        if (autofocus) focused = true;
                        final color = !e.enabled
                            ? cs.onSurface.withValues(alpha: 0.38)
                            : e.destructive
                            ? cs.error
                            : cs.onSurface;
                        return InkWell(
                          autofocus: autofocus,
                          onTap: e.enabled
                              ? () => Navigator.pop(context, e.value)
                              : null,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minHeight: AppTouch.minTarget,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.l,
                                vertical: AppSpacing.s,
                              ),
                              child: Row(
                                children: [
                                  if (e.icon != null) ...[
                                    Icon(e.icon, color: color),
                                    const SizedBox(width: AppSpacing.m),
                                  ],
                                  Flexible(
                                    child: Text(
                                      e.label,
                                      style: tt.bodyLarge?.copyWith(
                                        color: color,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
