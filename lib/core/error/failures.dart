abstract class Failure {
  final String message;
  const Failure(this.message);

  @override
  String toString() => message;
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class InsufficientBalanceFailure extends Failure {
  const InsufficientBalanceFailure(super.message);
}

class InsufficientHoldingsFailure extends Failure {
  const InsufficientHoldingsFailure(super.message);
}

class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

class MarketFeedFailure extends Failure {
  const MarketFeedFailure(super.message);
}
