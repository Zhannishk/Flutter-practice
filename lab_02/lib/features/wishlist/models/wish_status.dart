/// R16: a derived state of a wish — computed by Wish.status(now),
/// never inside build().
enum WishStatus { bought, overdue, dueSoon, planned }
