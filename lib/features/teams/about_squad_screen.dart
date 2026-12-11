import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:amplify_api/amplify_api.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:moneyballer/models/ModelProvider.dart';
import 'package:moneyballer/features/teams/choose_age_group_screen.dart';
import 'package:moneyballer/features/teams/team_details_screen.dart';

class AboutSquadScreen extends StatefulWidget {
  final String squadType;

  const AboutSquadScreen({super.key, this.squadType = 'INVITE_ONLY'});

  @override
  State<AboutSquadScreen> createState() => _AboutSquadScreenState();
}

class _AboutSquadScreenState extends State<AboutSquadScreen> {
  final TextEditingController _groupNameController = TextEditingController();
  String? _selectedActivityType;
  AgeGroupOption? _selectedAgeGroup;
  bool _isSubmitting = false;

  static const Color _crispWhite = Color(0xFFFAF7F2);
  static const Color _deepBlack = Color(0xFF0F0F0F);
  static const Color _champagneGold = Color(0xFFC2A878);

  static const List<String> _comprehensiveSportsList = [
    'AFL / Australian Rules Football',
    'American Football',
    'Archery',
    'Athletics / Track & Field',
    'Badminton',
    'Baseball',
    'Basketball',
    'Beach Soccer',
    'Beach Volleyball',
    'Biathlon',
    'Billiards / Pool',
    'BMX',
    'Bocce',
    'Bowling',
    'Boxing',
    'Canoeing / Kayaking',
    'Cheerleading',
    'Climbing / Bouldering',
    'Cricket',
    'Croquet',
    'CrossFit / Functional Fitness',
    'Curling',
    'Cycling (Road / Mountain)',
    'Dance / DanceSport',
    'Darts',
    'Disc Golf',
    'Diving',
    'Dodgeball',
    'Dragon Boat Racing',
    'Equestrian',
    'Esports / Gaming',
    'Fencing',
    'Field Hockey',
    'Figure Skating',
    'Flag Football',
    'Floorball',
    'Football (Soccer)',
    'Futsal',
    'Gaelic Football',
    'Golf',
    'Gymnastics',
    'Handball',
    'Hiking / Trail Running',
    'Hurling',
    'Ice Hockey',
    'Indoor Cricket',
    'Indoor Netball',
    'Indoor Soccer',
    'Judo',
    'Jiu-Jitsu (BJJ)',
    'Karate',
    'Kickboxing',
    'Korfball',
    'Lacrosse',
    'Lawn Bowls',
    'Martial Arts',
    'Mixed Martial Arts (MMA)',
    'Motorsport / Karting',
    'Muay Thai',
    'Netball',
    'Obstacle Course Racing',
    'Oztag',
    'Padel',
    'Pickleball',
    'Polo',
    'Powerlifting',
    'Racquetball',
    'Rowing',
    'Rugby League',
    'Rugby Sevens',
    'Rugby Union',
    'Running / Jogging',
    'Sailing',
    'Sepak Takraw',
    'Shooting',
    'Skateboarding',
    'Skiing',
    'Snooker',
    'Snowboarding',
    'Softball',
    'Squash',
    'Surfing',
    'Swimming',
    'Table Tennis',
    'Taekwondo',
    'Tennis',
    'Touch Football',
    'Triathlon',
    'Ultimate Frisbee',
    'Volleyball',
    'Water Polo',
    'Weightlifting',
    'Wrestling',
    'Yoga / Pilates',
  ];

  bool get _isFormComplete =>
      _groupNameController.text.trim().isNotEmpty &&
      _selectedActivityType != null &&
      _selectedAgeGroup != null;

  @override
  void dispose() {
    _groupNameController.dispose();
    super.dispose();
  }

  String _generateInviteCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rnd = Random();
    final code = String.fromCharCodes(
      Iterable.generate(4, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))),
    );
    return 'SQUAD-$code';
  }

  Future<void> _openActivityTypePicker() async {
    String searchQuery = '';

    final chosenSport = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _crispWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredSports = _comprehensiveSportsList
                .where(
                  (sport) =>
                      sport.toLowerCase().contains(searchQuery.toLowerCase()),
                )
                .toList();

            return SafeArea(
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.80,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 16, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'SELECT ACTIVITY TYPE',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: _deepBlack,
                              letterSpacing: 1.5,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: _deepBlack),
                            onPressed: () => Navigator.pop(modalContext),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24.0,
                        vertical: 8.0,
                      ),
                      child: TextField(
                        cursorColor: _champagneGold,
                        onChanged: (value) {
                          setModalState(() => searchQuery = value);
                        },
                        decoration: InputDecoration(
                          hintText: 'Search sport...',
                          prefixIcon: const Icon(
                            Icons.search,
                            color: Colors.grey,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(4),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(4),
                            borderSide: const BorderSide(
                              color: _champagneGold,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24.0,
                          vertical: 8.0,
                        ),
                        itemCount: filteredSports.length,
                        separatorBuilder: (_, _) =>
                            Divider(color: Colors.grey.shade200, height: 1),
                        itemBuilder: (context, index) {
                          final sport = filteredSports[index];
                          final isSelected = sport == _selectedActivityType;
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              sport,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: _deepBlack,
                              ),
                            ),
                            trailing: isSelected
                                ? const Icon(Icons.check, color: _champagneGold)
                                : null,
                            onTap: () => Navigator.pop(modalContext, sport),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (chosenSport != null && mounted) {
      setState(() => _selectedActivityType = chosenSport);
    }
  }

  Future<void> _openAgeGroupScreen() async {
    final chosenAgeGroup = await Navigator.push<AgeGroupOption>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ChooseAgeGroupScreen(selectedAgeGroupId: _selectedAgeGroup?.id),
      ),
    );

    if (chosenAgeGroup != null && mounted) {
      setState(() => _selectedAgeGroup = chosenAgeGroup);
    }
  }

  Future<void> _createGroup() async {
    if (!_isFormComplete || _isSubmitting) return;

    setState(() => _isSubmitting = true);

    try {
      final authUser = await Amplify.Auth.getCurrentUser();
      final uniqueCode = _generateInviteCode();

      final newTeam = Team(
        name: _groupNameController.text.trim(),
        inviteCode: uniqueCode,
        organizerId: authUser.userId,
        squadType: widget.squadType,
        activityType: _selectedActivityType,
        ageGroup: _selectedAgeGroup!.id,
      );

      final teamRequest = ModelMutations.create(newTeam);
      final teamResponse = await Amplify.API
          .mutate(request: teamRequest)
          .response;
      final createdTeam = teamResponse.data;

      if (teamResponse.hasErrors || createdTeam == null) {
        safePrint('Create Team errors: ${teamResponse.errors}');
        if (mounted) {
          setState(() => _isSubmitting = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to create group. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Automatically link the creator as a TeamMember so the squad appears in My Squads
      final userRequest = ModelQueries.get(
        User.classType,
        UserModelIdentifier(id: authUser.userId),
      );
      final userResponse = await Amplify.API
          .query(request: userRequest)
          .response;
      final currentUser = userResponse.data;

      if (currentUser != null) {
        final newMember = TeamMember(user: currentUser, team: createdTeam);
        final joinRequest = ModelMutations.create(newMember);
        await Amplify.API.mutate(request: joinRequest).response;
      }

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => TeamDetailsScreen(
              team: createdTeam,
              showOnboardingModal: widget.squadType == 'INVITE_ONLY',
            ),
          ),
          (route) => route.isFirst,
        );
      }
    } on ApiException catch (e) {
      safePrint('Create Group failed: $e');
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error saving squad to backend.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool canCreate = _isFormComplete && !_isSubmitting;

    return Scaffold(
      backgroundColor: _crispWhite,
      appBar: AppBar(
        backgroundColor: _crispWhite,
        elevation: 0,
        foregroundColor: _deepBlack,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 20,
            color: _deepBlack,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close, size: 24, color: _deepBlack),
            tooltip: 'Close',
            onPressed: () {
              // Instantly closes and returns to the My Squads screen
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 16.0,
              ),
              children: [
                const Text(
                  'About your group',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w400,
                    color: _deepBlack,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Name your group and select the details below. You can change these later.',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w300,
                    color: Colors.grey.shade700,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 32),

                // Mandatory Group Name Input Field
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 8.0,
                  ),
                  child: TextField(
                    controller: _groupNameController,
                    cursorColor: _champagneGold,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                      color: _deepBlack,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Group name',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade400,
                        fontWeight: FontWeight.w300,
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Activity Type Card
                _buildSelectionCard(
                  title: 'Activity Type',
                  selectedValue: _selectedActivityType,
                  onTap: _openActivityTypePicker,
                ),
                const SizedBox(height: 20),

                // Age Group Card
                _buildSelectionCard(
                  title: 'Age group',
                  selectedValue: _selectedAgeGroup?.title,
                  onTap: _openAgeGroupScreen,
                ),
              ],
            ),
          ),

          // Bottom Faded / Active "Create Group" Banner Action Link
          SafeArea(
            top: false,
            child: GestureDetector(
              onTap: canCreate ? _createGroup : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20.0),
                decoration: BoxDecoration(
                  color: canCreate
                      ? _deepBlack
                      : _deepBlack.withValues(alpha: 0.25),
                ),
                child: Center(
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'Create Group',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                            color: canCreate
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.6),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionCard({
    required String title,
    required String? selectedValue,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Colors.grey.shade300),
        ),
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: _deepBlack,
                    ),
                  ),
                  if (selectedValue != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      selectedValue,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: _champagneGold,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: _champagneGold,
            ),
          ],
        ),
      ),
    );
  }
}
