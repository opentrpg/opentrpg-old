import 'package:material_ui/material_ui.dart';

import '../theme/stripe.dart';

const appMessageDuration = Duration(seconds: 3);

void showAppMessage(
  BuildContext context,
  String message, {
  SnackBarAction? action,
  Widget? icon,
  Color? stripe,
  Key? key,
  Duration duration = appMessageDuration,
  bool? persist,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  showAppMessageWith(
    messenger,
    message,
    action: action,
    icon: icon,
    stripe: stripe,
    key: key,
    duration: duration,
    persist: persist,
  );
}

void showAppMessageWith(
  ScaffoldMessengerState messenger,
  String message, {
  SnackBarAction? action,
  Widget? icon,
  Color? stripe,
  Key? key,
  Duration duration = appMessageDuration,
  bool? persist,
}) {
  final themed = Theme.of(messenger.context).snackBarTheme.shape;
  final shape = stripe != null && themed is StripeBorder ? themed.copyWith(stripe: stripe) : null;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        key: key,
        duration: duration,
        persist: persist,
        shape: shape,
        content: icon == null
            ? Text(message)
            : Row(
                children: [
                  icon,
                  const SizedBox(width: 10),
                  Expanded(child: Text(message)),
                ],
              ),
        action: action,
      ),
    );
}
