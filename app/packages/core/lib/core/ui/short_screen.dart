import 'package:flutter/widgets.dart';

const shortScreenHeight = 500.0;

bool isShortScreen(BuildContext context) => MediaQuery.sizeOf(context).height < shortScreenHeight;
