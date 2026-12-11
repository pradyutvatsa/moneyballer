import 'package:material_ui/material_ui.dart';

class AgeGroupOption {
  final String id;
  final String title;
  final String subtitle;

  const AgeGroupOption({
    required this.id,
    required this.title,
    required this.subtitle,
  });
}

const List<AgeGroupOption> kAgeGroupOptions = [
  AgeGroupOption(
    id: 'CHILDREN_YOUTH',
    title: 'Children/youth',
    subtitle: 'Members aged 0-17 managed by guardians',
  ),
  AgeGroupOption(id: 'ADULTS', title: 'Adults', subtitle: 'members aged 18+'),
  AgeGroupOption(
    id: 'MIXED',
    title: 'Mixed',
    subtitle: 'members of all ages with or without guardians',
  ),
];

class ChooseAgeGroupScreen extends StatelessWidget {
  final String? selectedAgeGroupId;

  const ChooseAgeGroupScreen({super.key, this.selectedAgeGroupId});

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
          'CHOOSE AGE GROUP',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w300,
            letterSpacing: 2.0,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
        children: [
          const Text(
            'Choose age group',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w400,
              color: _deepBlack,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Age group affects settings regarding parental control and safeguarding.',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w300,
              color: Colors.grey.shade700,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 32),
          for (final option in kAgeGroupOptions) ...[
            _buildAgeGroupCard(
              context: context,
              option: option,
              isSelected: option.id == selectedAgeGroupId,
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }

  Widget _buildAgeGroupCard({
    required BuildContext context,
    required AgeGroupOption option,
    required bool isSelected,
  }) {
    return InkWell(
      onTap: () => Navigator.of(context).pop(option),
      borderRadius: BorderRadius.circular(4),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isSelected ? _champagneGold : Colors.grey.shade300,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        padding: const EdgeInsets.all(24.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _deepBlack,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    option.subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w300,
                      color: Colors.grey.shade700,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? _champagneGold : Colors.grey.shade400,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
