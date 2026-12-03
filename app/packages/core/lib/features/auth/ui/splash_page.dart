import 'package:material_ui/material_ui.dart';

import '../../../core/theme/brand.dart';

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
