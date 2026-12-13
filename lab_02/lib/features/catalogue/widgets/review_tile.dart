import 'package:flutter/material.dart';

import '../../../core/ui/open_link.dart';
import '../models/review.dart';

/// One review. The reviewer's e-mail opens with mailto: (R27).
class ReviewTile extends StatelessWidget {
  const ReviewTile({super.key, required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final email = review.reviewerEmail;
    final d = review.date;
    return ListTile(
      isThreeLine: true,
      title: Text('${review.stars}  ${review.reviewerName}'),
      subtitle: Text('${review.comment}\n'
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}'),
      trailing: email == null
          ? null
          : IconButton(
              tooltip: 'Write to $email',
              icon: const Icon(Icons.mail_outline),
              onPressed: () =>
                  openLink(context, Uri(scheme: 'mailto', path: email)),
            ),
    );
  }
}
