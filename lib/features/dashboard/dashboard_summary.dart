// Small helpers for the Home screen.

enum DayPart { morning, afternoon, evening }

/// Which greeting fits an hour of the day (0–23).
DayPart dayPartAt(int hour) => hour < 12
    ? DayPart.morning
    : hour < 17
    ? DayPart.afternoon
    : DayPart.evening;
