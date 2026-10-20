import 'package:flutter/material.dart';
import 'app_bottom_nav.dart';

class BottomNavCliente extends StatelessWidget {
  const BottomNavCliente({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return AppBottomNav(currentIndex: currentIndex, onTap: onTap);
  }
}
