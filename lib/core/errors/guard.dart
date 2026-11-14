import 'package:dio/dio.dart';

import '../network/dio_client.dart';
import 'failure.dart';
import 'result.dart';

/// Runs [body] and converts every exception into a typed [Failure], so
/// repositories never leak raw exceptions to the presentation layer.
Future<Result<T>> guardResult<T>(Future<T> Function() body) async {
  try {
    return Ok(await body());
  } on DioException catch (e) {
    return Err(mapDioException(e));
  } on FormatException catch (e) {
    return Err(UnexpectedFailure('Invalid data: ${e.message}'));
  } on Failure catch (f) {
    return Err(f);
  } catch (e) {
    return Err(UnexpectedFailure(e.toString()));
  }
}
