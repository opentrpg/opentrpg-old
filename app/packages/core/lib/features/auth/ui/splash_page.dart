import 'package:flutter/material.dart';

import '../../../core/theme/brand.dart';

/// Shown while the stored session is being restored.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [BrandMark(size: 96), SizedBox(height: 32), CircularProgressIndicator()],
        ),
      ),
    );
  }
}
