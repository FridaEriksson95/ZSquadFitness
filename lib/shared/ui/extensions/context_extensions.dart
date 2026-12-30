import 'package:flutter/material.dart';
import 'package:zsquadfitness/core/constants/gaps_styles.dart';

//Size helpers for responsive layout calculations
extension ContextExtensions on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;

  /// Desktop layout: top menu and multi-column content
  bool get isWide => screenWidth >= wideBreakpoint;

  double widthPercent(double percent) => screenWidth * percent;
  double heightPercent(double percent) => screenHeight * percent;
}
