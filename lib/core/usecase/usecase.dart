/// A generic contract for all use cases in the domain layer.
///
/// This ensures a consistent signature for invoking business logic from
/// application layer providers without exposing implementation details.
abstract class UseCase<Type, Params> {
  Future<Type> call(Params params);
}

/// Used when a use case does not require any parameters.
class NoParams {
  const NoParams();
}


