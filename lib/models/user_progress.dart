class LevelingSystem {
  static const int xpPerDiscovery = 20;
  static const int maxLevel = 20;
  static const int baseLevelXp = 40;

  static int xpForLevel(int level) {
    if (level <= 0) return 0;
    final clamped = level.clamp(1, maxLevel);
    return baseLevelXp << (clamped - 1);
  }

  static int levelForXp(int xp) {
    int level = 0;
    for (int candidate = 1; candidate <= maxLevel; candidate++) {
      if (xp >= xpForLevel(candidate)) {
        level = candidate;
      } else {
        break;
      }
    }
    return level;
  }

  static int xpToNextLevel(int xp) {
    final level = levelForXp(xp);
    if (level >= maxLevel) return 0;
    final nextThreshold = xpForLevel(level + 1);
    final remaining = nextThreshold - xp;
    return remaining < 0 ? 0 : remaining;
  }
}

class UserProgress {
  const UserProgress({required this.xp, required this.level});

  final int xp;
  final int level;

  factory UserProgress.initial() => const UserProgress(xp: 0, level: 0);

  factory UserProgress.fromXp(int xp, int level) {
    return UserProgress(xp: xp, level: level);
  }

  double get levelProgress {
    if (level >= LevelingSystem.maxLevel) return 1.0;
    final prevThreshold = level == 0 ? 0 : LevelingSystem.xpForLevel(level);
    final nextThreshold = LevelingSystem.xpForLevel(level + 1);
    final progressXp = xp - prevThreshold;
    final span = nextThreshold - prevThreshold;
    if (span == 0) return 0;
    return (progressXp / span).clamp(0.0, 1.0);
  }

  int get xpToNextLevel {
    if (level >= LevelingSystem.maxLevel) return 0;
    final nextThreshold = LevelingSystem.xpForLevel(level + 1);
    final remaining = nextThreshold - xp;
    return remaining < 0 ? 0 : remaining;
  }
}
