/// Аватар в тизере закрытого рейтинга (R-1.11): без имени и `user_id`. Без фото —
/// нейтральный кружок; [initials] бэкенд может прислать, но в закрытом рейтинге
/// мобилка их не рисует.
class TeaserAvatar {
  const TeaserAvatar({this.avatarUrl, this.initials});

  final String? avatarUrl;
  final String? initials;
}
