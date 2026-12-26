/// The words that fit the time of day.
String greetingFor(DateTime time) => switch (time.hour) {
  < 12 => 'Good morning',
  < 18 => 'Good afternoon',
  _ => 'Good evening',
};
