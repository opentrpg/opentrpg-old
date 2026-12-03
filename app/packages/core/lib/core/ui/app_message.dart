import 'package:material_ui/material_ui.dart';

const appMessageDuration = Duration(seconds: 3);

void showAppMessage(
  BuildContext context,
  String message, {
  SnackBarAction? action,
  Widget? icon,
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
  Key? key,
  Duration duration = appMessageDuration,
  bool? persist,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        key: key,
        duration: duration,
        persist: persist,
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
