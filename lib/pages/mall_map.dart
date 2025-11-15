import 'package:flutter/material.dart';

import 'mall_map_clean.dart';

/// Simple wrapper that forwards to the clean implementation.
class MallMapPage extends StatelessWidget {
  const MallMapPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => const MallMapCleanPage();
}
