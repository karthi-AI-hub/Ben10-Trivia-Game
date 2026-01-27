import 'package:flutter/material.dart';

enum MedalTier {
  bronze,
  silver,
  gold,
  platinum,
  diamond,
}

class Achievement {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final int coinsReward;
  final MedalTier medalTier;
  final bool Function(GameStats stats) unlockCondition;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.coinsReward,
    required this.medalTier,
    required this.unlockCondition,
  });

  Color get medalColor {
    switch (medalTier) {
      case MedalTier.bronze:
        return const Color(0xFFCD7F32);
      case MedalTier.silver:
        return const Color(0xFFC0C0C0);
      case MedalTier.gold:
        return const Color(0xFFFFD700);
      case MedalTier.platinum:
        return const Color(0xFFE5E4E2);
      case MedalTier.diamond:
        return const Color(0xFFB9F2FF);
    }
  }

  String get medalName {
    switch (medalTier) {
      case MedalTier.bronze:
        return 'Bronze';
      case MedalTier.silver:
        return 'Silver';
      case MedalTier.gold:
        return 'Gold';
      case MedalTier.platinum:
        return 'Platinum';
      case MedalTier.diamond:
        return 'Diamond';
    }
  }
}

class GameStats {
  final int totalCorrect;
  final int totalWrong;
  final int totalLivesLost;
  final int selectedArenaIndex;
  final Map<int, int> arenaProgress;
  final int coins;

  GameStats({
    required this.totalCorrect,
    required this.totalWrong,
    required this.totalLivesLost,
    required this.selectedArenaIndex,
    required this.arenaProgress,
    required this.coins,
  });

  double get accuracy {
    final total = totalCorrect + totalWrong;
    return total == 0 ? 0.0 : (totalCorrect / total) * 100;
  }
}

// Predefined achievements
class Achievements {
  static final List<Achievement> all = [
    // Beginner Tier (Bronze)
    Achievement(
      id: 'first_steps',
      title: 'First Steps',
      description: 'Complete your first level',
      icon: Icons.directions_walk_rounded,
      color: const Color(0xFFCD7F32),
      coinsReward: 10,
      medalTier: MedalTier.bronze,
      unlockCondition: (stats) => stats.totalCorrect >= 1,
    ),
    Achievement(
      id: 'omnitrix_recruit',
      title: 'Omnitrix Recruit',
      description: 'Identify 10 Aliens correctly',
      icon: Icons.watch_rounded,
      color: const Color(0xFFCD7F32),
      coinsReward: 10,
      medalTier: MedalTier.bronze,
      unlockCondition: (stats) => stats.totalCorrect >= 10,
    ),
    Achievement(
      id: 'quick_learner',
      title: 'Quick Learner',
      description: 'Get 5 correct answers in a row',
      icon: Icons.school_rounded,
      color: const Color(0xFFCD7F32),
      coinsReward: 15,
      medalTier: MedalTier.bronze,
      unlockCondition: (stats) => stats.totalCorrect >= 5 && stats.totalWrong == 0,
    ),

    // Silver Tier
    Achievement(
      id: 'hero_time',
      title: 'Hero Time',
      description: 'Reach 50 correct identifications',
      icon: Icons.bolt_rounded,
      color: const Color(0xFFC0C0C0),
      coinsReward: 25,
      medalTier: MedalTier.silver,
      unlockCondition: (stats) => stats.totalCorrect >= 50,
    ),
    Achievement(
      id: 'series_veteran',
      title: 'Series Veteran',
      description: 'Complete the Classic Arena',
      icon: Icons.stars_rounded,
      color: const Color(0xFFC0C0C0),
      coinsReward: 30,
      medalTier: MedalTier.silver,
      unlockCondition: (stats) => stats.selectedArenaIndex > 0,
    ),
    Achievement(
      id: 'persistent',
      title: 'Persistent Hero',
      description: 'Play 50 total levels',
      icon: Icons.trending_up_rounded,
      color: const Color(0xFFC0C0C0),
      coinsReward: 35,
      medalTier: MedalTier.silver,
      unlockCondition: (stats) => (stats.totalCorrect + stats.totalWrong) >= 50,
    ),
    Achievement(
      id: 'coin_collector',
      title: 'Coin Collector',
      description: 'Earn 1000 coins',
      icon: Icons.monetization_on_rounded,
      color: const Color(0xFFC0C0C0),
      coinsReward: 50,
      medalTier: MedalTier.silver,
      unlockCondition: (stats) => stats.coins >= 1000,
    ),

    // Gold Tier
    Achievement(
      id: 'unstoppable',
      title: 'Unstoppable',
      description: 'Complete 100 levels correctly',
      icon: Icons.flash_on_rounded,
      color: const Color(0xFFFFD700),
      coinsReward: 75,
      medalTier: MedalTier.gold,
      unlockCondition: (stats) => stats.totalCorrect >= 100,
    ),
    Achievement(
      id: 'perfect_sync',
      title: 'Perfect Sync',
      description: 'Maintain 90%+ Accuracy (min 20 levels)',
      icon: Icons.sync_rounded,
      color: const Color(0xFFFFD700),
      coinsReward: 60,
      medalTier: MedalTier.gold,
      unlockCondition: (stats) => stats.accuracy >= 90 && stats.totalCorrect >= 20,
    ),
    Achievement(
      id: 'arena_master',
      title: 'Arena Master',
      description: 'Complete 2 different arenas',
      icon: Icons.emoji_events_rounded,
      color: const Color(0xFFFFD700),
      coinsReward: 80,
      medalTier: MedalTier.gold,
      unlockCondition: (stats) => stats.selectedArenaIndex >= 2,
    ),
    Achievement(
      id: 'wealthy_hero',
      title: 'Wealthy Hero',
      description: 'Accumulate 2500 coins',
      icon: Icons.account_balance_wallet_rounded,
      color: const Color(0xFFFFD700),
      coinsReward: 100,
      medalTier: MedalTier.gold,
      unlockCondition: (stats) => stats.coins >= 2500,
    ),

    // Platinum Tier
    Achievement(
      id: 'elite_player',
      title: 'Elite Player',
      description: 'Answer 200 questions correctly',
      icon: Icons.military_tech_rounded,
      color: const Color(0xFFE5E4E2),
      coinsReward: 150,
      medalTier: MedalTier.platinum,
      unlockCondition: (stats) => stats.totalCorrect >= 200,
    ),
    Achievement(
      id: 'perfectionist',
      title: 'Perfectionist',
      description: '95%+ Accuracy (min 50 levels)',
      icon: Icons.verified_rounded,
      color: const Color(0xFFE5E4E2),
      coinsReward: 125,
      medalTier: MedalTier.platinum,
      unlockCondition: (stats) => stats.accuracy >= 95 && stats.totalCorrect >= 50,
    ),
    Achievement(
      id: 'omniverse_explorer',
      title: 'Omniverse Explorer',
      description: 'Complete 3 different arenas',
      icon: Icons.explore_rounded,
      color: const Color(0xFFE5E4E2),
      coinsReward: 150,
      medalTier: MedalTier.platinum,
      unlockCondition: (stats) => stats.selectedArenaIndex >= 3,
    ),

    // Diamond Tier
    Achievement(
      id: 'galactic_legend',
      title: 'Galactic Legend',
      description: 'Complete all 4 Arenas',
      icon: Icons.workspace_premium_rounded,
      color: const Color(0xFFB9F2FF),
      coinsReward: 250,
      medalTier: MedalTier.diamond,
      unlockCondition: (stats) => stats.selectedArenaIndex >= 4,
    ),
    Achievement(
      id: 'master_of_aliens',
      title: 'Master of Aliens',
      description: 'Answer 500 questions correctly',
      icon: Icons.psychology_rounded,
      color: const Color(0xFFB9F2FF),
      coinsReward: 300,
      medalTier: MedalTier.diamond,
      unlockCondition: (stats) => stats.totalCorrect >= 500,
    ),
    Achievement(
      id: 'treasure_hunter',
      title: 'Treasure Hunter',
      description: 'Collect 5000 coins',
      icon: Icons.diamond_rounded,
      color: const Color(0xFFB9F2FF),
      coinsReward: 200,
      medalTier: MedalTier.diamond,
      unlockCondition: (stats) => stats.coins >= 5000,
    ),
    Achievement(
      id: 'flawless_victory',
      title: 'Flawless Victory',
      description: '98%+ Accuracy (min 100 levels)',
      icon: Icons.auto_awesome_rounded,
      color: const Color(0xFFB9F2FF),
      coinsReward: 400,
      medalTier: MedalTier.diamond,
      unlockCondition: (stats) => stats.accuracy >= 98 && stats.totalCorrect >= 100,
    ),
  ];

  // Get achievements by tier
  static List<Achievement> getByTier(MedalTier tier) {
    return all.where((a) => a.medalTier == tier).toList();
  }

  // Get total unlocked per tier
  static Map<MedalTier, int> getUnlockedCountByTier(Set<String> unlockedIds) {
    final counts = <MedalTier, int>{
      MedalTier.bronze: 0,
      MedalTier.silver: 0,
      MedalTier.gold: 0,
      MedalTier.platinum: 0,
      MedalTier.diamond: 0,
    };

    for (final achievement in all) {
      if (unlockedIds.contains(achievement.id)) {
        counts[achievement.medalTier] = (counts[achievement.medalTier] ?? 0) + 1;
      }
    }

    return counts;
  }
}
