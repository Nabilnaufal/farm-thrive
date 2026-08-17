import 'package:flutter/material.dart';

/// Farm Thrive's supplied transparent logo for use inside the app UI.
class AppBrandMark extends StatelessWidget {
  const AppBrandMark({this.size = 44, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        'assets/icon-logo/logo_nobg.png',
        fit: BoxFit.contain,
        semanticLabel: 'Logo Farm Thrive',
      ),
    );
  }
}
