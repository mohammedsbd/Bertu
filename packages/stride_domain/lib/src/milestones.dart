const _milestones = [1, 5, 10, 25, 50, 100, 200, 365, 500, 1000];

typedef MilestoneProgress = ({int? reached, int? next, double fraction});

/// Where [totalWorkouts] sits between the last milestone and the next one.
MilestoneProgress milestoneProgress(int totalWorkouts) {
  final reached = _milestones.where((m) => m <= totalWorkouts).lastOrNull;
  final next = _milestones.where((m) => m > totalWorkouts).firstOrNull;
  return (
    reached: reached,
    next: next,
    fraction: next == null ? 1 : totalWorkouts / next,
  );
}
