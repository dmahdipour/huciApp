import 'package:flutter/material.dart';

/// Global observer so screens know when they're covered / uncovered.
final RouteObserver<PageRoute<dynamic>> routeObserver =
    RouteObserver<PageRoute<dynamic>>();
