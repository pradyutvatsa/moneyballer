import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:moneyballer/models/ModelProvider.dart';
import 'package:moneyballer/features/scheduling/create_game_screen.dart';
import 'package:moneyballer/features/teams/member_fields_screen.dart';

class SquadOnboardingProgress {
  final bool step1MemberFields;
  final bool step2InviteMembers;
  final bool step3FirstEvent;
  final bool showCompactCard;

  const SquadOnboardingProgress({
    this.step1MemberFields = false,
    this.step2InviteMembers = false,
    this.step3FirstEvent = false,
    this.showCompactCard = true,
  });

  int get completedCount =>
      (step1MemberFields ? 1 : 0) +
      (step2InviteMembers ? 1 : 0) +
      (step3FirstEvent ? 1 : 0);

  double get progress => completedCount / 3.0;

  SquadOnboardingProgress copyWith({
    bool? step1MemberFields,
    bool? step2InviteMembers,
    bool? step3FirstEvent,
    bool? showCompactCard,
  }) {
    return SquadOnboardingProgress(
      step1MemberFields: step1MemberFields ?? this.step1MemberFields,
      step2InviteMembers: step2InviteMembers ?? this.step2InviteMembers,
      step3FirstEvent: step3FirstEvent ?? this.step3FirstEvent,
      showCompactCard: showCompactCard ?? this.showCompactCard,
    );
  }
}

class SquadOnboardingStore {
  static final Map<String, ValueNotifier<SquadOnboardingProgress>> _notifiers =
      {};

  static ValueNotifier<SquadOnboardingProgress> notifierForTeam(
    String teamId, {
    bool isPrivateSquad = true,
  }) {
    return _notifiers.putIfAbsent(
      teamId,
      () => ValueNotifier<SquadOnboardingProgress>(
        SquadOnboardingProgress(showCompactCard: isPrivateSquad),
      ),
    );
  }

  static SquadOnboardingProgress getForTeam(
    String teamId, {
    bool isPrivateSquad = true,
  }) {
    return notifierForTeam(teamId, isPrivateSquad: isPrivateSquad).value;
  }

  static void saveForTeam(String teamId, SquadOnboardingProgress progress) {
    notifierForTeam(teamId).value = progress;
  }
}

class SquadOnboardingModal extends StatefulWidget {
  final Team team;

  const SquadOnboardingModal({super.key, required this.team});

  /// Launches the 90% modal and immediately reveals the banner card upon any dismissal
  static Future<void> show(BuildContext context, Team team) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SquadOnboardingModal(team: team),
    );

    // Guarantees the banner appears immediately even if the user swipes down to dismiss
    final latest = SquadOnboardingStore.getForTeam(team.id)
        .copyWith(showCompactCard: true);
    SquadOnboardingStore.saveForTeam(team.id, latest);
  }

  @override
  State<SquadOnboardingModal> createState() => _SquadOnboardingModalState();
}

class _SquadOnboardingModalState extends State<SquadOnboardingModal> {
  late SquadOnboardingProgress _progress;

  static const Color _crispWhite = Color(0xFFFAF7F2);
  static const Color _deepBlack = Color(0xFF0F0F0F);
  static const Color _champagneGold = Color(0xFFC2A878);

  @override
  void initState() {
    super.initState();
    _progress = SquadOnboardingStore.getForTeam(widget.team.id);
  }

  void _updateProgress(SquadOnboardingProgress updated) {
    setState(() {
      _progress = updated;
    });
    SquadOnboardingStore.saveForTeam(widget.team.id, updated);
  }

  void _closeToSquadScreen() {
    // 1. Immediately flip showCompactCard to true so TeamDetailsScreen renders it right now
    final updated = _progress.copyWith(showCompactCard: true);
    SquadOnboardingStore.saveForTeam(widget.team.id, updated);

    // 2. Pop only the modal bottom sheet
    Navigator.of(context).pop();
  }

  Future<void> _onReviewMemberFieldsTapped() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => MemberFieldsScreen(team: widget.team),
      ),
    );

    if (mounted) {
      _updateProgress(_progress.copyWith(step1MemberFields: true));
    }
  }

  Future<void> _onInviteMembersTapped() async {
    final code = widget.team.inviteCode ?? 'PENDING';
    final shareText =
        'Join my squad "${widget.team.name}" on MoneyBaller! Use invite code: $code\n\nDownload the app to get started.';

    await SharePlus.instance.share(
      ShareParams(
        text: shareText,
        subject: 'You are invited to join ${widget.team.name}!',
      ),
    );

    if (mounted) {
      _updateProgress(_progress.copyWith(step2InviteMembers: true));
    }
  }

  Future<void> _onCreateFirstEventTapped() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => CreateGameScreen(initialTeam: widget.team),
      ),
    );

    if (created == true && mounted) {
      _updateProgress(_progress.copyWith(step3FirstEvent: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final double modalHeight = MediaQuery.of(context).size.height * 0.90;
    final int completedCount = _progress.completedCount;
    final double progressRatio = _progress.progress;

    return Container(
      height: modalHeight,
      decoration: const BoxDecoration(
        color: _crispWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Bar: Left 'X' & Right 'Do Later'
            Padding(
              padding: const EdgeInsets.fromLTRB(12.0, 12.0, 16.0, 4.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, size: 24, color: _deepBlack),
                    tooltip: 'Close',
                    onPressed: _closeToSquadScreen,
                  ),
                  TextButton(
                    onPressed: _closeToSquadScreen,
                    child: const Text(
                      'Do Later',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: _deepBlack,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 12.0,
                ),
                children: [
                  const Text(
                    'Make the most of your group by completing these steps',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: _deepBlack,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    '$completedCount of 3 steps completed',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 10),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      height: 8,
                      width: double.infinity,
                      color: Colors.grey.shade300,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return Align(
                            alignment: Alignment.centerLeft,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOutCubic,
                              width: constraints.maxWidth * progressRatio,
                              height: 8,
                              decoration: BoxDecoration(
                                color: _champagneGold,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  _buildStepActionCard(
                    icon: Icons.assignment_outlined,
                    heading: 'Review your member fields',
                    subtitle:
                        'Select the information to collect from new members',
                    isCompleted: _progress.step1MemberFields,
                    onTap: _onReviewMemberFieldsTapped,
                  ),
                  const SizedBox(height: 16),

                  _buildStepActionCard(
                    icon: Icons.ios_share,
                    heading: 'Invite your members',
                    subtitle: 'Bring in your mates',
                    isCompleted: _progress.step2InviteMembers,
                    onTap: _onInviteMembersTapped,
                  ),
                  const SizedBox(height: 16),

                  _buildStepActionCard(
                    icon: Icons.calendar_today_outlined,
                    heading: 'Create your first event',
                    subtitle: 'Get the activities started',
                    isCompleted: _progress.step3FirstEvent,
                    onTap: _onCreateFirstEventTapped,
                  ),
                ],
              ),
            ),

            // Bottom Action Card: Continue Later
            Padding(
              padding: const EdgeInsets.fromLTRB(24.0, 12.0, 24.0, 20.0),
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
                child: InkWell(
                  onTap: _closeToSquadScreen,
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 18.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: const Center(
                      child: Text(
                        'Continue Later',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _deepBlack,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepActionCard({
    required IconData icon,
    required String heading,
    required String subtitle,
    required bool isCompleted,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isCompleted ? _champagneGold : Colors.grey.shade300,
            width: isCompleted ? 1.5 : 1.0,
          ),
        ),
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isCompleted ? _champagneGold : _crispWhite,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isCompleted ? Icons.check : icon,
                size: 22,
                color: isCompleted ? Colors.white : _deepBlack,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    heading,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: _deepBlack,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w300,
                      color: Colors.grey.shade600,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const Icon(Icons.chevron_right, size: 22, color: _champagneGold),
          ],
        ),
      ),
    );
  }
}
