import 'package:material_ui/material_ui.dart';
//import 'package:flutter/services.dart';
//import 'package:share_plus/share_plus.dart';
//import 'package:amplify_api/amplify_api.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:moneyballer/models/ModelProvider.dart';
import 'package:moneyballer/features/scheduling/create_game_screen.dart';
import 'package:moneyballer/features/teams/squad_onboarding_modal.dart';

class TeamDetailsScreen extends StatefulWidget {
  final Team team;
  final bool showOnboardingModal;

  const TeamDetailsScreen({
    super.key,
    required this.team,
    this.showOnboardingModal = false,
  });

  @override
  State<TeamDetailsScreen> createState() => _TeamDetailsScreenState();
}

class _TeamDetailsScreenState extends State<TeamDetailsScreen> {
  String? _currentUserId;

  // Premium Color Palette
  static const Color _crispWhite = Color.fromARGB(255, 29, 26, 19);
  static const Color _deepBlack = Color(0xFF0F0F0F);
  static const Color _champagneGold = Color(0xFFC2A878);

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();

    if (widget.showOnboardingModal) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _openOnboardingModal();
        }
      });
    }
  }

  Future<void> _openOnboardingModal() async {
    await SquadOnboardingModal.show(context, widget.team);
  }

  Widget _buildOnboardingBannerCard(SquadOnboardingProgress onboarding) {
    final double cardWidth = MediaQuery.of(context).size.width * 0.90;
    final int completed = onboarding.completedCount;
    final double progress = onboarding.progress;
    final BorderRadius cardRadius = BorderRadius.circular(20);

    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 10.0, 0, 6.0),
        child: SizedBox(
          width: cardWidth,
          child: Material(
            color: Colors.white,
            borderRadius: cardRadius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _openOnboardingModal,
              borderRadius: cardRadius,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14.0,
                  vertical: 7.0,
                ),
                decoration: BoxDecoration(
                  borderRadius: cardRadius,
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 2.2,
                            backgroundColor: Colors.grey.shade300,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              _champagneGold,
                            ),
                          ),
                          if (completed == 3)
                            const Icon(
                              Icons.check,
                              size: 11,
                              color: _champagneGold,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Finish setting up your squad',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: _deepBlack,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            'Squad onboarding',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w300,
                              color: Colors.grey.shade600,
                              height: 1.15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$completed of 3',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _deepBlack,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: _champagneGold,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool get _isOrganizer =>
      _currentUserId != null && _currentUserId == widget.team.organizerId;

  Future<void> _loadCurrentUser() async {
    try {
      final authUser = await Amplify.Auth.getCurrentUser();
      if (mounted) {
        setState(() {
          _currentUserId = authUser.userId;
        });
      }
    } catch (e) {
      safePrint('Error fetching auth user: $e');
    }
  }

  // Empty dropdown modal sliding down from the top (40% of screen height)
  void _showSquadDropdownModal() {
    final double modalHeight = MediaQuery.of(context).size.height * 0.40;

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss squad dropdown',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return Align(
          alignment: Alignment.topCenter,
          child: Material(
            color: _crispWhite,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              width: double.infinity,
              height: modalHeight,
              // Intentionally left empty for now
            ),
          ),
        );
      },
      transitionBuilder: (dialogContext, animation, secondaryAnimation, child) {
        final offsetAnimation =
            Tween<Offset>(
              begin: const Offset(0.0, -1.0),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            );

        return SlideTransition(position: offsetAnimation, child: child);
      },
    );
  }

  void _onTopRightPlusTapped() {
    if (_isOrganizer) {
      Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (context) => CreateGameScreen(initialTeam: widget.team),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double bannerHeight = MediaQuery.of(context).size.height * 0.25;

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        backgroundColor: _crispWhite,
        body: Column(
          children: [
            // 1. Full-bleed Top Image Banner (25% of screen height, zero side margins)
            SizedBox(
              width: double.infinity,
              height: bannerHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Squad Banner Background (Replace with Image.network when S3 squad images are added)
                  Container(
                    decoration: const BoxDecoration(
                      color: _deepBlack,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF1C1C1C), Color(0xFF0F0F0F)],
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.shield_outlined,
                        size: 56,
                        color: _champagneGold.withValues(alpha: 0.25),
                      ),
                    ),
                  ),

                  // Top Controls Overlay (Back button, Centered Squad Name, Bold + Button)
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 4.0,
                      ),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Back navigation button
                            IconButton(
                              icon: const Icon(
                                Icons.arrow_back_ios_new,
                                size: 20,
                                color: Colors.white,
                              ),
                              onPressed: () => Navigator.of(context).pop(),
                            ),

                            // 2. Top-Center Squad Name (Tappable for empty dropdown modal)
                            Expanded(
                              child: GestureDetector(
                                onTap: _showSquadDropdownModal,
                                behavior: HitTestBehavior.opaque,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        widget.team.name.toUpperCase(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white,
                                          letterSpacing: 2.0,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.keyboard_arrow_down,
                                      size: 20,
                                      color: _champagneGold,
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // 3. Top-Right Action Button denoted by bold '+' icon
                            IconButton(
                              onPressed: _onTopRightPlusTapped,
                              tooltip: 'Add',
                              icon: const Icon(
                                Icons.add,
                                size: 28,
                                weight: 800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Live Onboarding Status Banner (placed directly above the 5-tab TabBar)
            ValueListenableBuilder<SquadOnboardingProgress>(
              valueListenable: SquadOnboardingStore.notifierForTeam(
                widget.team.id,
                isPrivateSquad: widget.team.squadType == 'INVITE_ONLY',
              ),
              builder: (context, onboarding, _) {
                if (!onboarding.showCompactCard ||
                    onboarding.completedCount >= 3) {
                  return const SizedBox.shrink();
                }
                return _buildOnboardingBannerCard(onboarding);
              },
            ),

            // 4. Navigation Bar directly underneath the squad image
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade300, width: 0.8),
                ),
              ),
              child: const TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                indicatorColor: _champagneGold,
                indicatorWeight: 2.5,
                labelColor: _deepBlack,
                unselectedLabelColor: Colors.grey,
                labelPadding: EdgeInsets.symmetric(horizontal: 18.0),
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
                unselectedLabelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 1.2,
                ),
                tabs: [
                  Tab(text: 'EVENTS'),
                  Tab(text: 'POSTS'),
                  Tab(text: 'PAYMENTS'),
                  Tab(text: 'POLLS'),
                  Tab(text: 'FILES'),
                ],
              ),
            ),

            // Tab Views Body
            Expanded(
              child: TabBarView(
                children: [
                  _buildPlaceholderTab('Events'),
                  _buildPlaceholderTab('Posts'),
                  _buildPlaceholderTab('Payments'),
                  _buildPlaceholderTab('Polls'),
                  _buildPlaceholderTab('Files'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderTab(String tabName) {
    return Center(
      child: Text(
        '$tabName coming soon',
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w300,
          color: Colors.grey,
          letterSpacing: 1.0,
        ),
      ),
    );
  }
}
