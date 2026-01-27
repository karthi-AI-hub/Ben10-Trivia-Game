import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/game_provider.dart';
import '../models/achievement.dart';
import '../models/alien.dart';
import '../theme/app_colors.dart';
import 'gallery_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precacheImages();
  }

  void _precacheImages() {
    final game = context.read<GameProvider>();
    
    // Precache profile alien image
    if (game.profileAlien != null) {
      final alien = game.getAlienByName(game.profileAlien!);
      if (alien != null) {
        precacheImage(AssetImage(alien.imagePath), context);
      }
    }
    
    // Precache favorite aliens images
    for (final alienName in game.favoriteAliens) {
      final alien = game.getAlienByName(alienName);
      if (alien != null) {
        precacheImage(AssetImage(alien.imagePath), context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'HERO PROFILE',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _shareProfile(context),
            tooltip: 'Share Profile',
          ),
        ],
      ),
      body: Consumer<GameProvider>(
        builder: (context, game, child) {
          final totalAttempts = game.totalCorrect + game.totalWrong;
          final accuracy = totalAttempts == 0 ? 0.0 : (game.totalCorrect / totalAttempts) * 100;
          final unlockedCount = game.unlockedAchievements.length;
          final totalAchievements = Achievements.all.length;
          final medalCounts = Achievements.getUnlockedCountByTier(game.unlockedAchievements);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero Card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primary.withOpacity(0.3),
                        AppColors.surface,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      // Hero Avatar
                      GestureDetector(
                        onTap: () => _showProfilePicturePicker(context, game),
                        child: Stack(
                          children: [
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.primary.withOpacity(0.2),
                                border: Border.all(color: AppColors.primary, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.3),
                                    blurRadius: 20,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: game.profileAlien != null
                                    ? () {
                                        final alien = game.getAlienByName(game.profileAlien!);
                                        return alien != null
                                            ? Image.asset(
                                                alien.imagePath,
                                                fit: BoxFit.cover,
                                                errorBuilder: (context, error, stackTrace) =>
                                                    const Icon(
                                                      Icons.person_rounded,
                                                      size: 60,
                                                      color: AppColors.primary,
                                                    ),
                                              )
                                            : const Icon(
                                                Icons.person_rounded,
                                                size: 60,
                                                color: AppColors.primary,
                                              );
                                      }()
                                    : const Icon(
                                        Icons.person_rounded,
                                        size: 60,
                                        color: AppColors.primary,
                                      ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppColors.surface, width: 2),
                                ),
                                child: const Icon(
                                  Icons.edit,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'PLUMBER AGENT',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _getPlayerRank(unlockedCount, totalAchievements),
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      
                      // Stats Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatChip(
                            'Accuracy',
                            '${accuracy.toStringAsFixed(1)}%',
                            Icons.analytics_rounded,
                          ),
                          _buildStatChip(
                            'Correct',
                            '${game.totalCorrect}',
                            Icons.check_circle_rounded,
                          ),
                          _buildStatChip(
                            'Coins',
                            '${game.coins}',
                            Icons.monetization_on_rounded,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Achievements Progress
                _buildSectionTitle('Achievement Progress'),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Unlocked',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            '$unlockedCount / $totalAchievements',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      LinearProgressIndicator(
                        value: totalAchievements > 0 ? unlockedCount / totalAchievements : 0,
                        backgroundColor: Colors.white10,
                        color: AppColors.primary,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Medal Collection
                _buildSectionTitle('Medal Collection'),
                const SizedBox(height: 15),
                _buildMedalGrid(medalCounts),

                const SizedBox(height: 30),

                // Favorite Aliens
                _buildSectionTitle('Favorite Aliens (${game.favoriteAliens.length}/5)'),
                const SizedBox(height: 15),
                _buildFavoriteAliensSection(game),

                const SizedBox(height: 30),

                // Achievements List by Tier
                _buildSectionTitle('Achievements'),
                const SizedBox(height: 15),
                _buildAchievementsByTier(MedalTier.diamond, game),
                const SizedBox(height: 10),
                _buildAchievementsByTier(MedalTier.platinum, game),
                const SizedBox(height: 10),
                _buildAchievementsByTier(MedalTier.gold, game),
                const SizedBox(height: 10),
                _buildAchievementsByTier(MedalTier.silver, game),
                const SizedBox(height: 10),
                _buildAchievementsByTier(MedalTier.bronze, game),

                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  String _getPlayerRank(int unlocked, int total) {
    final percentage = (unlocked / total) * 100;
    if (percentage >= 90) return 'OMNITRIX MASTER 💎';
    if (percentage >= 70) return 'LEGENDARY HERO 🏆';
    if (percentage >= 50) return 'ELITE PLUMBER ⭐';
    if (percentage >= 30) return 'SKILLED AGENT 🎖️';
    if (percentage >= 10) return 'RISING HERO 🌟';
    return 'ROOKIE CADET 🔰';
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w900,
        color: AppColors.primary,
        letterSpacing: 2,
      ),
    );
  }

  Widget _buildStatChip(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildMedalGrid(Map<MedalTier, int> medalCounts) {
    final medals = [
      {'tier': MedalTier.diamond, 'count': medalCounts[MedalTier.diamond] ?? 0},
      {'tier': MedalTier.platinum, 'count': medalCounts[MedalTier.platinum] ?? 0},
      {'tier': MedalTier.gold, 'count': medalCounts[MedalTier.gold] ?? 0},
      {'tier': MedalTier.silver, 'count': medalCounts[MedalTier.silver] ?? 0},
      {'tier': MedalTier.bronze, 'count': medalCounts[MedalTier.bronze] ?? 0},
    ];

    return SizedBox(
      height: 70,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        itemCount: medals.length,
        separatorBuilder: (context, index) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final medalData = medals[index];
          return _buildMedalCard(
            medalData['tier'] as MedalTier,
            medalData['count'] as int,
          );
        },
      ),
    );
  }

  Widget _buildMedalCard(MedalTier tier, int count) {
    final achievement = Achievement(
      id: '',
      title: '',
      description: '',
      icon: Icons.military_tech_rounded,
      color: Colors.white,
      coinsReward: 0,
      medalTier: tier,
      unlockCondition: (_) => false,
    );

    final color = achievement.medalColor;
    final name = achievement.medalName;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.3), width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 2),
            ),
            child: Icon(
              Icons.military_tech_rounded,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            name,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsByTier(MedalTier tier, GameProvider game) {
    final achievements = Achievements.getByTier(tier);
    if (achievements.isEmpty) return const SizedBox.shrink();

    final tierAchievement = Achievement(
      id: '',
      title: '',
      description: '',
      icon: Icons.star,
      color: Colors.white,
      coinsReward: 0,
      medalTier: tier,
      unlockCondition: (_) => false,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Icon(
                Icons.military_tech_rounded,
                color: tierAchievement.medalColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                '${tierAchievement.medalName} Tier',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: tierAchievement.medalColor,
                ),
              ),
            ],
          ),
        ),
        ...achievements.map((achievement) {
          final isUnlocked = game.isAchievementUnlocked(achievement.id);
          return _buildAchievementTile(achievement, isUnlocked);
        }).toList(),
      ],
    );
  }

  Widget _buildAchievementTile(Achievement achievement, bool isUnlocked) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isUnlocked ? AppColors.surface : AppColors.surface.withOpacity(0.5),
        borderRadius: BorderRadius.circular(15),
        border: isUnlocked
            ? Border.all(color: achievement.medalColor.withOpacity(0.5), width: 2)
            : Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isUnlocked ? achievement.color.withOpacity(0.2) : Colors.black26,
              shape: BoxShape.circle,
            ),
            child: Icon(
              achievement.icon,
              color: isUnlocked ? achievement.color : Colors.grey[700],
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  achievement.title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: isUnlocked ? Colors.white : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  achievement.description,
                  style: TextStyle(
                    fontSize: 12,
                    color: isUnlocked ? Colors.grey[400] : Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              if (isUnlocked)
                Icon(
                  Icons.military_tech_rounded,
                  color: achievement.medalColor,
                  size: 28,
                )
              else
                Icon(Icons.lock_outline_rounded, color: Colors.grey[800], size: 24),
              if (isUnlocked) ...[
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.monetization_on, color: Colors.amber, size: 14),
                    const SizedBox(width: 2),
                    Text(
                      '${achievement.coinsReward}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.amber,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFavoriteAliensSection(GameProvider game) {
    if (game.favoriteAliens.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          children: [
            Icon(Icons.star_border, size: 48, color: Colors.grey[700]),
            const SizedBox(height: 15),
            Text(
              'No Favorite Aliens Yet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Visit the Alien Database and add up to 5 favorites!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[700],
              ),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      height: 140,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        itemCount: 5,
        separatorBuilder: (context, index) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          if (index < game.favoriteAliens.length) {
            final alienName = game.favoriteAliens[index];
            final alien = game.getAlienByName(alienName);
            
            return SizedBox(
              width: 110,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.amber.withOpacity(0.5), width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: Column(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: alien != null
                              ? Image.asset(
                                  alien.imagePath,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.help_outline, color: Colors.grey, size: 30),
                                )
                              : const Icon(Icons.help_outline, color: Colors.grey, size: 30),
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                        decoration: BoxDecoration(
                          color: Colors.amber.withOpacity(0.2),
                        ),
                        child: Text(
                          alienName,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          } else {
            // Empty slot - tappable to navigate to gallery
            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const GalleryScreen()),
                );
              },
              child: SizedBox(
                width: 110,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_circle_outline, color: Colors.grey[700], size: 36),
                        const SizedBox(height: 8),
                        Text(
                          'Add Favorite',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
        },
      ),
    );
  }

  void _shareProfile(BuildContext context) {
    final game = context.read<GameProvider>();
    final totalAttempts = game.totalCorrect + game.totalWrong;
    final accuracy = totalAttempts == 0 ? 0.0 : (game.totalCorrect / totalAttempts) * 100;
    final unlockedCount = game.unlockedAchievements.length;
    final totalAchievements = Achievements.all.length;
    final rank = _getPlayerRank(unlockedCount, totalAchievements);
    final medalCounts = Achievements.getUnlockedCountByTier(game.unlockedAchievements);

    final favoritesList = game.favoriteAliens.isEmpty
        ? 'None selected yet'
        : game.favoriteAliens.join(', ');

    final shareText = '''
🎮 MY BEN 10 TRIVIA PROFILE 🎮

👤 Rank: $rank
📊 Stats:
  • Accuracy: ${accuracy.toStringAsFixed(1)}%
  • Correct Answers: ${game.totalCorrect}
  • Total Coins: ${game.coins}

🏆 Achievements: $unlockedCount/$totalAchievements unlocked

🥇 Medals Earned:
  💎 Diamond: ${medalCounts[MedalTier.diamond] ?? 0}
  🏅 Platinum: ${medalCounts[MedalTier.platinum] ?? 0}
  🥇 Gold: ${medalCounts[MedalTier.gold] ?? 0}
  🥈 Silver: ${medalCounts[MedalTier.silver] ?? 0}
  🥉 Bronze: ${medalCounts[MedalTier.bronze] ?? 0}

⭐ Favorite Aliens:
$favoritesList

Can you beat my score? Download Ben 10 Trivia now!
📲 https://play.google.com/store/apps/details?id=com.nexera.ben10
''';

    Share.share(shareText, subject: 'My Ben 10 Trivia Profile');
  }

  void _showProfilePicturePicker(BuildContext context, GameProvider game) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          border: Border.all(color: AppColors.primary, width: 2),
        ),
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Choose Profile Picture',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            // Remove Picture Button
            if (game.profileAlien != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ElevatedButton.icon(
                  onPressed: () {
                    game.clearProfileAlien();
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Profile picture removed')),
                    );
                  },
                  icon: Icon(Icons.delete_outline),
                  label: Text('Remove Profile Picture'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[700],
                    foregroundColor: Colors.white,
                    minimumSize: Size(double.infinity, 45),
                  ),
                ),
              ),
            // Aliens Grid
            Expanded(
              child: Consumer<GameProvider>(
                builder: (context, game, _) {
                  // Get discovered aliens based on arena progress
                  final discoveredAliens = <Alien>[];
                  for (int i = 0; i < game.arenas.length; i++) {
                    final arena = game.arenas[i];
                    if (game.arenaProgress[i] != null && game.arenaProgress[i]! > 0) {
                      for (var alien in arena.aliens) {
                        if (!discoveredAliens.any((a) => a.answer == alien.answer)) {
                          discoveredAliens.add(alien);
                        }
                      }
                    }
                  }

                  if (discoveredAliens.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.lock_outline, size: 64, color: Colors.white70),
                          SizedBox(height: 16),
                          Text(
                            'No aliens discovered yet!',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Play the game to unlock aliens',
                            style: TextStyle(fontSize: 14, color: Colors.white70),
                          ),
                        ],
                      ),
                    );
                  }

                  return GridView.builder(
                    padding: EdgeInsets.all(16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: discoveredAliens.length,
                    itemBuilder: (context, index) {
                      final alien = discoveredAliens[index];
                      final isSelected = game.profileAlien == alien.answer;

                      return GestureDetector(
                        onTap: () {
                          game.setProfileAlien(alien.answer);
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Profile picture set to ${alien.answer}'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected 
                                ? Colors.white.withOpacity(0.3)
                                : Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected 
                                  ? Colors.amber 
                                  : Colors.white.withOpacity(0.2),
                              width: isSelected ? 3 : 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Image.asset(
                                    alien.imagePath,
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Icon(
                                        Icons.broken_image,
                                        size: 40,
                                        color: Colors.white70,
                                      );
                                    },
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(6),
                                child: Text(
                                  alien.answer,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.white,
                                    fontWeight: isSelected 
                                        ? FontWeight.bold 
                                        : FontWeight.normal,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (isSelected)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Icon(
                                    Icons.check_circle,
                                    color: Colors.amber,
                                    size: 20,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
