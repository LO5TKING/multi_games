import 'dart:async';

import 'package:flutter/material.dart';

/// Displays a simulated rewarded-ad modal before granting an in-game reward.
///
/// Replace the body of [showRewardedAd] with `google_mobile_ads` `RewardedAd`
/// when ready to connect live AdMob ad units.
class RewardedAdService {
  const RewardedAdService._();

  static const Duration defaultAdDuration = Duration(seconds: 3);

  /// Shows a rewarded-ad dialog and returns `true` when the user finishes it.
  static Future<bool> showRewardedAd(
    BuildContext context, {
    required String rewardLabel,
    Duration duration = defaultAdDuration,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _RewardedAdDialog(
        rewardLabel: rewardLabel,
        duration: duration,
      ),
    );
    return result ?? false;
  }
}

class _RewardedAdDialog extends StatefulWidget {
  const _RewardedAdDialog({
    required this.rewardLabel,
    required this.duration,
  });

  final String rewardLabel;
  final Duration duration;

  @override
  State<_RewardedAdDialog> createState() => _RewardedAdDialogState();
}

class _RewardedAdDialogState extends State<_RewardedAdDialog> {
  Timer? _timer;
  late int _secondsLeft;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _secondsLeft = widget.duration.inSeconds.clamp(1, 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() {
          _secondsLeft = 0;
          _completed = true;
        });
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF151336),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFF00D2FF), width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (_completed
                        ? const Color(0xFF39FF14)
                        : const Color(0xFFFFB800))
                    .withValues(alpha: 0.16),
              ),
              child: Icon(
                _completed
                    ? Icons.check_circle_rounded
                    : Icons.play_circle_fill_rounded,
                color: _completed
                    ? const Color(0xFF39FF14)
                    : const Color(0xFFFFB800),
                size: 44,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _completed ? 'Reward Unlocked!' : 'Rewarded Ad Playing',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _completed
                  ? widget.rewardLabel
                  : 'Reward in ${_secondsLeft}s • ${widget.rewardLabel}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFA8A5D1),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),
            if (!_completed)
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: const LinearProgressIndicator(
                  minHeight: 6,
                  backgroundColor: Color(0xFF282461),
                  color: Color(0xFFFFB800),
                ),
              ),
            if (_completed)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00D2FF),
                    foregroundColor: const Color(0xFF070614),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Claim Reward',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              )
            else ...[
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Color(0xFFA8A5D1)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
