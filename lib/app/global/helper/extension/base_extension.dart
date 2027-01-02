import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

extension RouteBasePathExt on String {
}

extension HeightWidthExt on int {
  Widget get heightWidth {
    return Gap(toDouble());
  }
}
