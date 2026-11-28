import 'package:flutter/material.dart';

class SalesHeaderRow extends StatelessWidget {
  final String leftText;
  final String centerText;
  final String rightText;
  final TextStyle? textStyle;
  final Color backgroundColor;
  final double borderRadius;
  final EdgeInsets padding;

  const SalesHeaderRow({
    super.key,
    required this.leftText,
    required this.centerText,
    required this.rightText,
    this.textStyle,
    this.backgroundColor = Colors.black,
    this.borderRadius = 15.0,
    this.padding = const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.all(Radius.circular(borderRadius)),
      ),
      padding: padding,
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              leftText,
              style: textStyle ??
                  const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              centerText,
              style: textStyle ??
                  const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              rightText,
              style: textStyle ??
                  const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
