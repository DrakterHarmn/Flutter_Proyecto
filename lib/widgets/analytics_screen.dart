import 'dart:async';

import 'package:flutter/widgets.dart';

import '../services/app_analytics.dart';

/// Reports the currently visible route, including changes between bottom tabs.
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({
    super.key,
    required this.analytics,
    required this.screen,
    required this.child,
    this.onShown,
  });
  final AppAnalytics analytics;
  final AppScreen screen;
  final Widget child;
  final VoidCallback? onShown;
  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> with RouteAware {
  PageRoute<dynamic>? _route;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<dynamic> && route != _route) {
      widget.analytics.routes.unsubscribe(this);
      _route = route;
      widget.analytics.routes.subscribe(this, route);
    }
  }

  @override
  void didUpdateWidget(covariant AnalyticsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.analytics != widget.analytics) {
      oldWidget.analytics.routes.unsubscribe(this);
      if (_route != null) widget.analytics.routes.subscribe(this, _route!);
    } else if (oldWidget.screen != widget.screen && _route?.isCurrent == true) {
      _report();
    }
  }

  void _report() {
    unawaited(widget.analytics.screen(widget.screen));
    widget.onShown?.call();
  }

  @override
  void didPush() {
    if (_route?.isCurrent == true) _report();
  }

  @override
  void didPopNext() => _report();
  @override
  void dispose() {
    widget.analytics.routes.unsubscribe(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
