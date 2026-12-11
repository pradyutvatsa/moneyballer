import 'package:material_ui/material_ui.dart';
import 'package:moneyballer/features/teams/about_squad_screen.dart';

class CreateSquadScreen extends StatelessWidget {
  const CreateSquadScreen({super.key});

  // Premium Color Palette
  static const Color _crispWhite = Color(0xFFFAF7F2);
  static const Color _deepBlack = Color(0xFF0F0F0F);
  static const Color _champagneGold = Color(0xFFC2A878);

  @override
  Widget build(BuildContext context) {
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
        title: const Text(
          'NEW SQUAD',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w300,
            letterSpacing: 2.0,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Choose Squad Type',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w400,
                color: _deepBlack,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 32),

            // Card 1: Club or Community
            _buildSquadTypeCard(
              title: 'Club or Community',
              subtitle: 'For socials, sport clubs, associations and larger communities.',
              onTap: () {
                // TODO: Route to Club or Community creation form (squadType: 'SOCIAL')
              },
            ),
            const SizedBox(height: 20),

            // Card 2: Private Squads
            // Card 2: Private Squads
            _buildSquadTypeCard(
              title: 'Private Squads',
              subtitle: "for mates' games",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const AboutSquadScreen(squadType: 'INVITE_ONLY'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSquadTypeCard({
    required String title,
    required String subtitle,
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
        padding: const EdgeInsets.all(24.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: _deepBlack,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w300,
                      color: Colors.grey.shade700,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            const Icon(
              Icons.arrow_forward_ios,
              size: 18,
              color: _champagneGold,
            ),
          ],
        ),
      ),
    );
  }
}
