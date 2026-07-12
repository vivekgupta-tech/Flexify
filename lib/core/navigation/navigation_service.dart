import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// App-wide navigation service.
///
/// Prefer [go] / [push] for normal navigation (GoRouter, deep-link safe).
/// Use [navigatorKey] / [popUntil] / [pushNamedAndRemoveUntil] only when a
/// BuildContext is unavailable (e.g. from a BLoC, service, or notification
/// handler).
///
/// Usage from anywhere (no BuildContext needed):
///
/// ```dart
/// final nav = sl<NavigationService>();
/// nav.go('/inbox');
/// nav.push('/thread/42', extra: 'Alice');
/// nav.pop();
/// nav.popUntil('/inbox');
/// nav.pushAndRemoveUntil('/inbox');
/// ```
///
/// Usage from a widget (with BuildContext — preferred):
///   context.go('/inbox');
///   context.push('/thread/42', extra: 'Alice');
class NavigationService {
  NavigationService(this._router);

  final GoRouter _router;

  /// The underlying navigator key — pass to [MaterialApp.router] is handled
  /// automatically by GoRouter; expose here for edge-case imperative access.
  GlobalKey<NavigatorState> get navigatorKey =>
      _router.routerDelegate.navigatorKey;

  NavigatorState get _navigator => navigatorKey.currentState!;

  /// Current matched route path (e.g. `/thread/42`), if available.
  String? get currentLocation {
    final config = _router.routerDelegate.currentConfiguration;
    if (config.isEmpty) return null;
    return config.uri.path;
  }

  // ── GoRouter-based (preferred) ─────────────────────────────────────────────

  /// Replace the current location. Cannot be popped back.
  void go(String path, {Object? extra}) => _router.go(path, extra: extra);

  /// Push a new route on top of the stack. Can be popped.
  Future<T?> push<T>(String path, {Object? extra}) =>
      _router.push<T>(path, extra: extra);

  /// Replace the current route, keeping the stack below it.
  void replace(String path, {Object? extra}) =>
      _router.replace(path, extra: extra);

  /// Pop the top-most route if the stack has more than one entry.
  void pop<T>([T? result]) {
    if (_navigator.canPop()) _navigator.pop(result);
  }

  /// Pop routes until [path] is the top of the stack.
  ///
  /// Example:
  ///   nav.popUntil('/inbox');
  void popUntil(String path) =>
      _navigator.popUntil(ModalRoute.withName(path));

  /// Push [path] and remove all routes below it that satisfy [predicate].
  /// Defaults to removing everything (clear stack to [path]).
  ///
  /// Example — go to inbox and wipe the whole back-stack:
  ///   nav.pushAndRemoveUntil('/inbox');
  ///
  /// Example — go to thread and keep only the inbox behind it:
  ///   nav.pushAndRemoveUntil(
  ///     '/thread/42',
  ///     predicate: ModalRoute.withName('/inbox'),
  ///   );
  Future<T?> pushAndRemoveUntil<T>(
    String path, {
    RoutePredicate? predicate,
    Object? extra,
  }) =>
      _navigator.pushNamedAndRemoveUntil<T>(
        path,
        predicate ?? (route) => false,
        arguments: extra,
      );

  /// True if there is at least one route below the current one.
  bool get canPop => _navigator.canPop();
}