import '../models/wish.dart';

/// What the form route receives: the wish to show (a draft or an existing
/// one) and whether saving should POST (new) or PUT (edit).
class WishFormArgs {
  const WishFormArgs({required this.wish, required this.isNew});

  final Wish wish;
  final bool isNew;
}
