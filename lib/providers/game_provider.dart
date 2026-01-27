import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/alien.dart';
import '../models/achievement.dart';
import '../services/prefs_service.dart';
import '../services/game_services_helper.dart';

class Arena {
  final String name;
  final String jsonPath;
  final String arenaImage;
  final String watchImage;
  List<Alien> aliens;

  Arena({
    required this.name, 
    required this.jsonPath, 
    required this.arenaImage,
    required this.watchImage,
    this.aliens = const []
  });
}

class GameProvider with ChangeNotifier {
  final List<Arena> _arenas = [
    Arena(
      name: 'Ben 10: Classic', 
      jsonPath: 'assets/data/classic.json',
      arenaImage: 'assets/classic/classic_ben.webp',
      watchImage: 'assets/classic/classic_watch.webp',
    ),
    Arena(
      name: 'Ben 10: Alien Force', 
      jsonPath: 'assets/data/af.json',
      arenaImage: 'assets/af/af_ben.webp',
      watchImage: 'assets/af/af_watch.webp',
    ),
    Arena(
      name: 'Ben 10: Ultimate Alien', 
      jsonPath: 'assets/data/ua.json',
      arenaImage: 'assets/ua/ua_ben.webp',
      watchImage: 'assets/ua/ua_watch.webp',
    ),
    Arena(
      name: 'Ben 10: Omniverse', 
      jsonPath: 'assets/data/ov.json',
      arenaImage: 'assets/ov/ov_ben.webp',
      watchImage: 'assets/ov/ov_watch.webp',
    ),
  ];

  int _selectedArenaIndex = 0;
  int _currentLevel = 1;
  int _lives = 5;
  int _coins = 0;
  int _totalCorrect = 0;
  int _totalWrong = 0;
  int _totalLivesLost = 0;
  bool _isLoading = true;
  bool _soundEnabled = true;
  Set<String> _unlockedAchievements = {};
  List<String> _favoriteAliens = [];
  String? _profileAlien;

  // Track highest level completed per arena
  Map<int, int> _arenaProgress = {0: 1, 1: 0, 2: 0, 3: 0}; 

  List<Arena> get arenas => _arenas;
  int get selectedArenaIndex => _selectedArenaIndex;
  int get currentLevel => _currentLevel;
  int get lives => _lives;
  int get coins => _coins;
  int get totalCorrect => _totalCorrect;
  int get totalWrong => _totalWrong;
  int get totalLivesLost => _totalLivesLost;
  bool get isLoading => _isLoading;
  bool get soundEnabled => _soundEnabled;
  Map<int, int> get arenaProgress => _arenaProgress;
  Set<String> get unlockedAchievements => _unlockedAchievements;
  List<String> get favoriteAliens => _favoriteAliens;
  String? get profileAlien => _profileAlien;

  Alien? get currentAlien {
    final arena = _arenas[_selectedArenaIndex];
    if (arena.aliens.isEmpty || _currentLevel > arena.aliens.length) return null;
    return arena.aliens[_currentLevel - 1];
  }

  Future<void> initGame() async {
    if (!_isLoading) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      // Load data for all arenas
      for (var arena in _arenas) {
        try {
          final String response = await rootBundle.loadString(arena.jsonPath);
          final data = await json.decode(response) as List;
          arena.aliens = data.map((e) => Alien.fromJson(e)).toList();
        } catch (e) {
          debugPrint('Error loading arena ${arena.name}: $e');
          // If a specific arena fails, we continue with others
          arena.aliens = []; 
        }
      }

      // Load progress
      _selectedArenaIndex = await _loadArenaIndex();
      _arenaProgress = await _loadArenaProgress();
      _currentLevel = _arenaProgress[_selectedArenaIndex] ?? 1;

      if (_currentLevel == 0) _currentLevel = 1;

      _lives = await PrefsService.getLives();
      _coins = await PrefsService.getCoins(); // You might need to add getCoins to PrefsService if not there, or use shared prefs directly
      _soundEnabled = await PrefsService.isSoundEnabled();
      _shareCount = await PrefsService.getShareCount();
    
    await _checkDailyRewardStatus();
    await _loadAchievements();
    await _loadFavoriteAliens();
    await _loadProfileAlien();

    // Load stats
      final stats = await PrefsService.getStats();
      _totalCorrect = stats['correct']!;
      _totalWrong = stats['wrong']!;
      _totalLivesLost = stats['livesLost']!;

      // Attempt Cloud Sync
      await GameServicesHelper.signIn();
      await _syncFromCloud();
      
      if (_totalCorrect > 0) {
        await GameServicesHelper.submitScore(score: _totalCorrect);
      }


    } catch (e) {
      debugPrint('Critical error in initGame: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<int> _loadArenaIndex() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('selected_arena') ?? 0;
  }

  Future<Map<int, int>> _loadArenaProgress() async {
    final prefs = await SharedPreferences.getInstance();
    Map<int, int> progress = {};
    for (int i = 0; i < _arenas.length; i++) {
       progress[i] = prefs.getInt('arena_progress_$i') ?? (i == 0 ? 1 : 0);
    }
    return progress;
  }

  Future<void> selectArena(int index) async {
    if (isArenaUnlocked(index)) {
      _selectedArenaIndex = index;
      _currentLevel = _arenaProgress[index] == 0 ? 1 : _arenaProgress[index]!;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('selected_arena', index);
      notifyListeners();
    }
  }

  bool isArenaUnlocked(int index) {
    return (_arenaProgress[index] ?? 0) > 0;
  }

  List<String> getLevelChoices() {
    if (currentAlien == null) return [];

    String correctAnswer = currentAlien!.answer;
    List<String> distractors = [];
    Random random = Random();

    // Pool distractors from ALL aliens for better difficulty
    List<Alien> allAliensPool = _arenas.expand((a) => a.aliens).toList();

    while (distractors.length < 3) {
      int index = random.nextInt(allAliensPool.length);
      String randomName = allAliensPool[index].answer;
      if (randomName != correctAnswer && !distractors.contains(randomName)) {
        distractors.add(randomName);
      }
    }

    List<String> choices = [correctAnswer, ...distractors];
    choices.shuffle();
    return choices;
  }

  Future<void> incrementLevel() async {
    final arena = _arenas[_selectedArenaIndex];
    if (_currentLevel <= arena.aliens.length) {
      _currentLevel++;
      
      // Update progress for current arena
      if (_currentLevel > (_arenaProgress[_selectedArenaIndex] ?? 0)) {
        _arenaProgress[_selectedArenaIndex] = _currentLevel;
        await _saveArenaProgress(_selectedArenaIndex, _currentLevel);
      }

      bool shouldSyncCloud = false;

      // Check if arena is completed
      if (_currentLevel > arena.aliens.length) {
        // Unlock next arena if available
        if (_selectedArenaIndex < _arenas.length - 1) {
          if ((_arenaProgress[_selectedArenaIndex + 1] ?? 0) == 0) {
            _arenaProgress[_selectedArenaIndex + 1] = 1;
            await _saveArenaProgress(_selectedArenaIndex + 1, 1);
          }
        }
        // Sync to cloud on arena completion
        shouldSyncCloud = true;
      } else if (_currentLevel % 4 == 0) {
        // Sync to cloud every 4 levels
        shouldSyncCloud = true;
      }

      if (shouldSyncCloud) {
        await _saveToCloud();
      }

      notifyListeners();
    }
  }

  Future<void> _saveArenaProgress(int index, int level) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('arena_progress_$index', level);
  }

  Future<void> setCurrentLevel(int level) async {
    final arena = _arenas[_selectedArenaIndex];
    if (level >= 1 && level <= (arena.aliens.length)) {
      _currentLevel = level;
      // We don't necessarily update highest level here unless they play it
      notifyListeners();
    }
  }

  Future<void> decrementLives() async {
    if (_lives > 0) {
      _lives--;
      _totalLivesLost++;
      await PrefsService.saveLives(_lives);
      await _saveCurrentStats();
      notifyListeners();
    }
  }

  Future<List<Achievement>> logCorrect() async {
    _totalCorrect++;
    await _saveCurrentStats();
    notifyListeners();
    
    // Check for newly unlocked achievements
    return checkNewAchievements();
  }

  Future<List<Achievement>> logWrong() async {
    _totalWrong++;
    await _saveCurrentStats();
    notifyListeners();
    // Check for newly unlocked achievements
    return checkNewAchievements();
  }

  Future<void> _saveCurrentStats() async {
    await PrefsService.saveStats(
      correct: _totalCorrect,
      wrong: _totalWrong,
      livesLost: _totalLivesLost,
    );
    // Cloud sync removed - now only happens every 4 levels or arena completion
  }

  Future<void> restoreLives(int amount) async {
    _lives = min(5, _lives + amount);
    await PrefsService.saveLives(_lives);
    notifyListeners();
  }

  Future<void> toggleSound() async {
    _soundEnabled = !_soundEnabled;
    await PrefsService.saveSoundEnabled(_soundEnabled);
    notifyListeners();
  }

  Future<void> resetProgress() async {
    _selectedArenaIndex = 0;
    _currentLevel = 1;
    _lives = 5;
    _totalCorrect = 0;
    _totalWrong = 0;
    _totalLivesLost = 0;
    _shareCount = 0;
    _arenaProgress = {0: 1, 1: 0, 2: 0, 3: 0};

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('selected_arena', 0);
    for (int i = 0; i < _arenas.length; i++) {
      await prefs.setInt('arena_progress_$i', i == 0 ? 1 : 0);
    }
    await PrefsService.saveLives(_lives);
    await _saveCurrentStats();
      notifyListeners();
  }

  Future<void> _syncFromCloud() async {
    final data = await GameServicesHelper.loadFromCloud();
    if (data != null) {
      _lives = data['lives'] ?? _lives;
      _coins = data['coins'] ?? _coins;
      _selectedArenaIndex = data['selectedArena'] ?? _selectedArenaIndex;
      
      if (data['arenaProgress'] != null) {
        Map<String, dynamic> progressMap = data['arenaProgress'];
        _arenaProgress = progressMap.map((k, v) => MapEntry(int.parse(k), v as int));
      }

      if (data['stats'] != null) {
        _totalCorrect = data['stats']['correct'] ?? _totalCorrect;
        _totalWrong = data['stats']['wrong'] ?? _totalWrong;
        _totalLivesLost = data['stats']['livesLost'] ?? _totalLivesLost;
      }
      
      notifyListeners();
    }
  }

  Future<void> _saveToCloud() async {
    await GameServicesHelper.saveToCloud(
      _lives,
      _selectedArenaIndex,
      _coins,
      _arenaProgress,
      {
        'correct': _totalCorrect,
        'wrong': _totalWrong,
        'livesLost': _totalLivesLost,
      }
    );
    
    // Also submit high score
    await GameServicesHelper.submitScore(score: _totalCorrect);

  }

  Future<void> addCoins(int amount) async {
    _coins += amount;
    await PrefsService.saveCoins(_coins); // Need to implement this in PrefsService
    notifyListeners();
    _saveToCloud();
  }

  // --- Daily Rewards & Ads Logic ---

  bool _claimedDaily = false;
  int _adsWatchedToday = 0;
  // DateTime? _lastAdWatchTime;

  bool get canClaimDailyReward => !_claimedDaily;
  int get adsWatchedToday => _adsWatchedToday;
  
  // Simple ladder: 100, 200, 300...
  int get nextAdReward => (_adsWatchedToday + 1) * 100;

  bool get isPGSSignedIn => true; 

  Future<void> signInPGS() async {
    await GameServicesHelper.signIn();
  }
  
  Future<void> _checkDailyRewardStatus() async {
    final lastDateMillis = await PrefsService.getLastRewardDate();
    if (lastDateMillis == 0) {
      _claimedDaily = false;
    } else {
      final lastDate = DateTime.fromMillisecondsSinceEpoch(lastDateMillis).toLocal();
      final now = DateTime.now();
      
      // Check if it's the same day
      if (lastDate.year == now.year && lastDate.month == now.month && lastDate.day == now.day) {
        _claimedDaily = true;
      } else {
        _claimedDaily = false;
      }
    }
    notifyListeners();
  }

  Future<void> claimDailyReward() async {
    if (_claimedDaily) return;
    
    _claimedDaily = true;
    _coins += 50;
    await PrefsService.saveCoins(_coins);
    await PrefsService.saveLastRewardDate(DateTime.now().millisecondsSinceEpoch);
    notifyListeners();
    _saveToCloud();
  }

  Future<int> watchAdForCoins() async {
    int reward = nextAdReward;
    _coins += reward;
    _adsWatchedToday++;
    await PrefsService.saveCoins(_coins);
    notifyListeners();
    _saveToCloud();
    return reward;
  }

  // --- Hint System ---
  Future<List<String>?> buyHint5050(List<String> currentChoices) async {
    if (_coins >= 100 && currentAlien != null) {
      _coins -= 100;
      await PrefsService.saveCoins(_coins);
      notifyListeners();
      _saveToCloud();

      // Filter out wrong answers to leave Correct + 1 Wrong
      String correctAnswer = currentAlien!.answer;
      List<String> wrongChoices = currentChoices.where((c) => c != correctAnswer).toList();
      wrongChoices.shuffle();
      
      // Keep correct ans + 1 random wrong
      List<String> hintChoices = [correctAnswer];
      if (wrongChoices.isNotEmpty) {
        hintChoices.add(wrongChoices.first);
      }
      // Re-shuffle to hide position
      hintChoices.shuffle();
      
      return hintChoices;
    }
    return null;
  }

  Future<bool> buyFullLives() async {
    if (_lives >= 5) return false;
    if (_coins >= 2000) {
      _coins -= 2000;
      _lives = 5;
      await PrefsService.saveCoins(_coins);
      await PrefsService.saveLives(_lives);
      notifyListeners();
      _saveToCloud();
      return true;
    }
    return false;
  }

  // --- Social & Sharing ---
  int _shareCount = 0;
  int get shareCount => _shareCount;

  Future<void> launchWebsite() async {
    final Uri url = Uri.parse('https://ben10game.vercel.app'); 
    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        debugPrint("Could not launch $url");
      }
    } catch (e) {
      debugPrint("Error launching URL: $e");
    }
  }

  Future<void> shareApp() async {
    try {
      await Share.share('Check out Ben 10 Trivia! Prove your alien knowledge! ⌚👽\nDownload now: https://ben10game.vercel.app');
      
      // Reward logic
      if (_shareCount < 5) {
        _shareCount++;
        _coins += 100;
        await PrefsService.saveShareCount(_shareCount);
        await PrefsService.saveCoins(_coins);
        notifyListeners();
        _saveToCloud();
      }
    } catch (e) {
      debugPrint("Error sharing: $e");
    }
  }

  // Achievement System
  GameStats _getCurrentStats() {
    return GameStats(
      totalCorrect: _totalCorrect,
      totalWrong: _totalWrong,
      totalLivesLost: _totalLivesLost,
      selectedArenaIndex: _selectedArenaIndex,
      arenaProgress: _arenaProgress,
      coins: _coins,
    );
  }

  List<Achievement> checkNewAchievements() {
    final stats = _getCurrentStats();
    final newlyUnlocked = <Achievement>[];

    for (final achievement in Achievements.all) {
      // Check if achievement is unlocked but not yet claimed
      if (achievement.unlockCondition(stats) && 
          !_unlockedAchievements.contains(achievement.id)) {
        newlyUnlocked.add(achievement);
      }
    }

    return newlyUnlocked;
  }

  Future<void> unlockAchievement(String achievementId) async {
    _unlockedAchievements.add(achievementId);
    
    // Award coins
    final achievement = Achievements.all.firstWhere((a) => a.id == achievementId);
    _coins += achievement.coinsReward;
    
    // Save to preferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('unlocked_achievements', _unlockedAchievements.toList());
    await PrefsService.saveCoins(_coins);
    
    await _saveToCloud();
    notifyListeners();
  }

  bool isAchievementUnlocked(String achievementId) {
    return _unlockedAchievements.contains(achievementId);
  }

  Future<void> _loadAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? saved = prefs.getStringList('unlocked_achievements');
    if (saved != null) {
      _unlockedAchievements = saved.toSet();
    }
  }

  // Favorite Aliens Management
  Future<void> toggleFavoriteAlien(String alienName) async {
    if (_favoriteAliens.contains(alienName)) {
      _favoriteAliens.remove(alienName);
    } else {
      if (_favoriteAliens.length < 5) {
        _favoriteAliens.add(alienName);
      } else {
        // Replace the oldest favorite
        _favoriteAliens.removeAt(0);
        _favoriteAliens.add(alienName);
      }
    }
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorite_aliens', _favoriteAliens);
    notifyListeners();
  }

  bool isFavoriteAlien(String alienName) {
    return _favoriteAliens.contains(alienName);
  }

  Alien? getAlienByName(String name) {
    for (final arena in _arenas) {
      for (final alien in arena.aliens) {
        if (alien.answer.toLowerCase() == name.toLowerCase()) {
          return alien;
        }
      }
    }
    return null;
  }

  Future<void> _loadFavoriteAliens() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? saved = prefs.getStringList('favorite_aliens');
    if (saved != null) {
      _favoriteAliens = saved;
    }
  }

  // Profile Alien Management
  Future<void> setProfileAlien(String alienName) async {
    _profileAlien = alienName;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_alien', alienName);
    notifyListeners();
  }

  Future<void> clearProfileAlien() async {
    _profileAlien = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('profile_alien');
    notifyListeners();
  }

  Future<void> _loadProfileAlien() async {
    final prefs = await SharedPreferences.getInstance();
    _profileAlien = prefs.getString('profile_alien');
  }
}




