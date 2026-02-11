import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:async';

class OrderNotificationProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  final AudioPlayer _player = AudioPlayer();

  // Track the current ready orders to detect NEW transitions
  final Set<String> _currentReadyIds = {};
  bool _isFirstLoad = true;
  bool _isInteractionAllowed = false;
  StreamSubscription? _sub;

  bool get isInteractionAllowed => _isInteractionAllowed;

  OrderNotificationProvider() {
    _init();
  }

  Future<void> _init() async {
    try {
      // Basic setup
      await _player.setReleaseMode(ReleaseMode.stop);

      // Optional: Set audio context for mobile/desktop background play
      // For now, simple playback

      _startListening();
      debugPrint('📢 ORDER NOTIFIER: System Started and Listening...');
    } catch (e) {
      debugPrint('❌ ORDER NOTIFIER: Init Error: $e');
    }
  }

  void _startListening() {
    // Listen to real-time changes in the 'orders' table
    _sub = _supabase
        .from('orders')
        .stream(primaryKey: ['id'])
        .listen(
          (List<Map<String, dynamic>> orders) {
            _processOrders(orders);
          },
          onError: (error) {
            debugPrint('❌ ORDER NOTIFIER: Stream Error: $error');
          },
        );
  }

  void _processOrders(List<Map<String, dynamic>> orders) {
    bool foundNewReadyTransition = false;

    // Create a temporary set of IDs currently 'ready' in this update
    final Set<String> incomingReadyIds = {};

    for (var order in orders) {
      final String id = order['id'];
      final String status = (order['status'] ?? '').toString().toLowerCase();

      if (status == 'ready') {
        incomingReadyIds.add(id);

        // If this ID was NOT 'ready' before, and it's NOT the first app load
        if (!_currentReadyIds.contains(id) && !_isFirstLoad) {
          foundNewReadyTransition = true;
          debugPrint('🔔 ORDER NOTIFIER: Order $id just became READY!');
        }
      }
    }

    // Update our master set for next time
    _currentReadyIds.clear();
    _currentReadyIds.addAll(incomingReadyIds);

    // If it was the first time loading, we just populate the list and silence the first batch
    if (_isFirstLoad) {
      _isFirstLoad = false;
      debugPrint(
        '📢 ORDER NOTIFIER: Initial state loaded. Monitoring transitions now...',
      );
    }

    // Trigger sound if a new transition occurred
    if (foundNewReadyTransition) {
      _playSound();
    }
  }

  Future<void> _playSound() async {
    if (!_isInteractionAllowed) {
      debugPrint(
        '⚠️ ORDER NOTIFIER: Sound blocked by browser policy. User must click to enable.',
      );
      return;
    }
    try {
      debugPrint('🎵 ORDER NOTIFIER: Playing sound...');
      await _player.stop();
      await _player.play(
        AssetSource('Public-announcement-bell-sound-effect.mp3'),
        volume: 1.0,
      );
      debugPrint('✅ ORDER NOTIFIER: Played.');
    } catch (e) {
      debugPrint('❌ ORDER NOTIFIER: Playback failed: $e');
    }
  }

  Future<void> allowAudio() async {
    try {
      _isInteractionAllowed = true;
      // Play a quick sound at low volume to unlock the AudioContext
      await _player.play(
        AssetSource('Public-announcement-bell-sound-effect.mp3'),
        volume: 0.1,
      );
      notifyListeners();
      debugPrint('✅ ORDER NOTIFIER: Audio Unlocked!');
    } catch (e) {
      debugPrint('❌ ORDER NOTIFIER: Error unlocking audio: $e');
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _player.dispose();
    super.dispose();
  }
}
