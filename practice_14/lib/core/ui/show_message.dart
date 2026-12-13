import 'package:flutter/material.dart';

/// Shows a short SnackBar. Shared by every feature, so it lives in core/.
void showMessage(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
