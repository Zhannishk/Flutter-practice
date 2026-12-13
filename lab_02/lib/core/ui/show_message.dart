import 'package:flutter/material.dart';

/// A short SnackBar. Shared by every feature, so it lives in core/.
void showMessage(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
