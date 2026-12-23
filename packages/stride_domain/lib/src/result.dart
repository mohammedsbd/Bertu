/// The outcome of an action that can fail in a way the user should read about.
sealed class Result<T> {
  const Result();
}

class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

class Err<T> extends Result<T> {
  const Err(this.message);

  /// Plain words: what happened and what to do next.
  final String message;
}
