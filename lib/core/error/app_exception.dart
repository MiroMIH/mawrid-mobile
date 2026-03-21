class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException(this.message, {this.statusCode});

  factory AppException.fromStatusCode(int statusCode, [String? serverMessage]) {
    switch (statusCode) {
      case 401:
        return const AppException('Email ou mot de passe incorrect', statusCode: 401);
      case 403:
        return const AppException('Vous n\'êtes pas autorisé', statusCode: 403);
      case 404:
        return const AppException('Ressource introuvable', statusCode: 404);
      case 409:
        return const AppException('Vous avez déjà répondu à cette demande', statusCode: 409);
      case 400:
        if (serverMessage?.contains('closed') == true || serverMessage?.contains('CLOSED') == true) {
          return const AppException('Cette demande n\'est plus disponible', statusCode: 400);
        }
        return AppException(serverMessage ?? 'Requête invalide', statusCode: 400);
      default:
        return AppException(serverMessage ?? 'Une erreur s\'est produite. Réessayez.', statusCode: statusCode);
    }
  }

  factory AppException.network() =>
      const AppException('Erreur de connexion. Vérifiez votre réseau.');

  @override
  String toString() => message;
}
