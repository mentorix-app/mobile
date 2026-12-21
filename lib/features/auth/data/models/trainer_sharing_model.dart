abstract final class TrainerSharingModel {
  static bool fromJson(Map<String, dynamic> json, {required String trainerId}) {
    final shares = json['shares_health'];
    if (json['trainer_id'] != trainerId || shares is! bool) {
      throw const FormatException('invalid trainer sharing response');
    }
    return shares;
  }
}
