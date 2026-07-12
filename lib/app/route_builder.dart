import 'package:go_router/go_router.dart';

/// Contract every feature module must implement.
/// Return the [RouteBase] list (GoRoute / ShellRoute) for that feature,
/// including any BlocProvider wrappers at the page level.
///
/// Named [FeatureRouteBuilder] to avoid collision with go_router's own
/// internal RouteBuilder class.
abstract class FeatureRouteBuilder {
  List<RouteBase> build();
}