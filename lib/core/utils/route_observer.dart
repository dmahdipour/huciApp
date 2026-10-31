import 'package:flutter/material.dart';

/// Global observer so screens know when they're covered / uncovered.
final RouteObserver<ModalRoute<void>> routeObserver =
    RouteObserver<ModalRoute<void>>();
