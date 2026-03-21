class ReponseRequest {
  final String status; // DISPONIBLE | INDISPONIBLE
  final String? note;

  const ReponseRequest({required this.status, this.note});

  Map<String, dynamic> toJson() => {
        'status': status,
        if (note != null && note!.isNotEmpty) 'note': note,
      };
}
