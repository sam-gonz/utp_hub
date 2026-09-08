abstract class Failure {
  final String message;
  const Failure(this.message);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = "Cache Failure"]);
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = "Server Failure"]);
}
