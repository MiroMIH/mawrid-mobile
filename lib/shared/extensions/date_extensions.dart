import 'package:intl/intl.dart';

extension DateExtensions on String {
  DateTime? toDate() {
    try {
      return DateTime.parse(this);
    } catch (_) {
      return null;
    }
  }

  String toDeadlineLabel() {
    final date = toDate();
    if (date == null) return this;
    final now = DateTime.now();
    final diff = date.difference(now).inDays;
    if (diff < 0) return 'Expiré';
    if (diff == 0) return 'Aujourd\'hui';
    if (diff == 1) return 'Demain';
    return 'Dans $diff jours';
  }

  bool get isUrgent {
    final date = toDate();
    if (date == null) return false;
    return date.difference(DateTime.now()).inDays < 3;
  }

  bool get isWarning {
    final date = toDate();
    if (date == null) return false;
    final diff = date.difference(DateTime.now()).inDays;
    return diff >= 3 && diff < 7;
  }

  String toRelativeTime() {
    final date = toDate();
    if (date == null) return '';
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'à l\'instant';
    if (diff.inMinutes < 60) return 'il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'il y a ${diff.inHours}h';
    if (diff.inDays < 7) return 'il y a ${diff.inDays}j';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  bool get canEdit {
    final date = toDate();
    if (date == null) return false;
    return DateTime.now().difference(date).inHours < 1;
  }
}
