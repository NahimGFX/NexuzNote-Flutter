import 'package:dio/dio.dart';

class CatalogError {
  static String message(Object error) {
    if (error is DioException) {
      final status = error.response?.statusCode;

      if (status == 401) {
        return 'Tu sesión no es válida o ha caducado. '
            'Cierra sesión y vuelve a ingresar.';
      }

      if (status == 403) {
        return 'No tienes permisos para acceder a estos datos.';
      }

      if (status == 400) {
        return 'No se pudo procesar la solicitud. '
            'Inténtalo nuevamente.';
      }

      if (status == 404) {
        return 'No se encontraron los datos solicitados.';
      }

      if (status == 429) {
        return 'Se realizaron demasiadas solicitudes. '
            'Inténtalo más tarde.';
      }

      if (status != null && status >= 500) {
        return 'El servidor presenta inconvenientes. '
            'Inténtalo nuevamente más tarde.';
      }

      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'La conexión tardó demasiado. '
              'Comprueba tu internet e inténtalo nuevamente.';

        case DioExceptionType.connectionError:
          return 'No se pudo establecer conexión. '
              'Comprueba tu acceso a internet.';

        case DioExceptionType.badCertificate:
          return 'No se pudo establecer una conexión segura.';

        case DioExceptionType.cancel:
          return 'La solicitud fue cancelada.';

        case DioExceptionType.badResponse:
          return 'El servidor devolvió una respuesta incorrecta. '
              'Inténtalo nuevamente.';

        case DioExceptionType.unknown:
        default:
          return 'No se pudo consultar el servicio remoto. '
              'Comprueba tu conexión e inténtalo nuevamente.';
      }
    }

    if (error is FormatException || error is TypeError) {
      return 'El servidor devolvió datos inesperados.';
    }

    return 'Ocurrió un error inesperado. Inténtalo nuevamente.';
  }
}
