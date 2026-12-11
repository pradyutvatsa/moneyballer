import 'package:material_ui/material_ui.dart';

class CustomFieldResult {
  final String name;
  final String fieldType; // 'Text', 'Number', 'Date'
  final bool isRequired;
  final String visibility;
  final String editPermission;

  const CustomFieldResult({
    required this.name,
    required this.fieldType,
    required this.isRequired,
    required this.visibility,
    required this.editPermission,
  });
}

class AddCustomFieldScreen extends StatefulWidget {
  const AddCustomFieldScreen({super.key});

  @override
  State<AddCustomFieldScreen> createState() => _AddCustomFieldScreenState();
}

class _AddCustomFieldScreenState extends State<AddCustomFieldScreen> {
  final TextEditingController _fieldNameController = TextEditingController();

  String _selectedFieldType = 'Text';
  bool _isRequired = false;
  String? _selectedVisibility;
  String? _selectedEditPermission;

  // App Palette
  static const Color _crispWhite = Color(0xFFFAF7F2);
  static const Color _deepBlack = Color(0xFF0F0F0F);
  static const Color _champagneGold = Color(0xFFC2A878);
  static const Color _actionRed = Color(0xFFD32F2F);

  static const List<String> _visibilityOptions = [
    'Visibility for all members',
    'Visibility for admin and member self',
    'Only visible for administrators',
  ];

  static const List<String> _editPermissionOptions = [
    'Visible for all members',
    'Visible for admins and member self',
    'Only visible for administrators',
  ];

  bool get _isFormValid =>
      _fieldNameController.text.trim().isNotEmpty &&
      _selectedVisibility != null &&
      _selectedEditPermission != null;

  @override
  void dispose() {
    _fieldNameController.dispose();
    super.dispose();
  }

  Future<void> _showFieldTypeModal() async {
    final screenSize = MediaQuery.of(context).size;

    final String? chosenType = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: _crispWhite,
          insetPadding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: SizedBox(
            width: screenSize.width * 0.50,
            height: screenSize.height * 0.50,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildModalOption(
                  label: 'Text',
                  isSelected: _selectedFieldType == 'Text',
                  onTap: () => Navigator.pop(dialogContext, 'Text'),
                ),
                Divider(height: 1, color: Colors.grey.shade300),
                _buildModalOption(
                  label: 'Number',
                  isSelected: _selectedFieldType == 'Number',
                  onTap: () => Navigator.pop(dialogContext, 'Number'),
                ),
                Divider(height: 1, color: Colors.grey.shade300),
                _buildModalOption(
                  label: 'Date',
                  isSelected: _selectedFieldType == 'Date',
                  onTap: () => Navigator.pop(dialogContext, 'Date'),
                ),
                Divider(height: 1, color: Colors.grey.shade300),
                InkWell(
                  onTap: () => Navigator.pop(dialogContext),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.0),
                    child: Center(
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: _actionRed,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (chosenType != null && mounted) {
      setState(() {
        _selectedFieldType = chosenType;
      });
    }
  }

  Widget _buildModalOption({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: _deepBlack,
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              const Icon(Icons.check, size: 16, color: _actionRed),
            ],
          ],
        ),
      ),
    );
  }

  void _onSave() {
    if (!_isFormValid) return;

    Navigator.of(context).pop(
      CustomFieldResult(
        name: _fieldNameController.text.trim(),
        fieldType: _selectedFieldType,
        isRequired: _isRequired,
        visibility: _selectedVisibility!,
        editPermission: _selectedEditPermission!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _crispWhite,
      body: SafeArea(
        child: Column(
          children: [
            // Custom Top Navigation Header
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // 1. Top Left: Cancel inside a round pill button
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 8.0,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: _deepBlack,
                        ),
                      ),
                    ),
                  ),

                  // 2. Center Heading: Add custom field
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Add custom field',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: _deepBlack,
                        ),
                      ),
                    ),
                  ),

                  // 3. Top Right: Save (greyed out until mandatory info is provided)
                  TextButton(
                    onPressed: _isFormValid ? _onSave : null,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12.0,
                        vertical: 8.0,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Save',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: _isFormValid ? _deepBlack : Colors.grey.shade400,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Form Content
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 20.0,
                ),
                children: [
                  // 4. Field Name User Input Card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 6.0,
                    ),
                    child: TextField(
                      controller: _fieldNameController,
                      cursorColor: _champagneGold,
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: _deepBlack,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Field name',
                        hintStyle: TextStyle(
                          color: Colors.grey.shade400,
                          fontWeight: FontWeight.w300,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 5. Field Type Selector Card
                  InkWell(
                    onTap: _showFieldTypeModal,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20.0,
                        vertical: 16.0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Field Type',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              color: _deepBlack,
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _selectedFieldType,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.chevron_right,
                                size: 20,
                                color: Colors.grey.shade500,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 6. Required to fill out Toggle Card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 10.0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Required to fill out',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              color: _deepBlack,
                            ),
                          ),
                        ),
                        Switch.adaptive(
                          value: _isRequired,
                          activeTrackColor: _champagneGold,
                          onChanged: (val) {
                            setState(() {
                              _isRequired = val;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // 7. Visibility Card Cluster
                  Text(
                    'Visibility',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildCheckboxCardCluster(
                    options: _visibilityOptions,
                    selectedOption: _selectedVisibility,
                    onSelect: (option) {
                      setState(() {
                        _selectedVisibility = option;
                      });
                    },
                  ),
                  const SizedBox(height: 28),

                  // 8. Edit Permissions Card Cluster
                  Text(
                    'Edit Permissions',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildCheckboxCardCluster(
                    options: _editPermissionOptions,
                    selectedOption: _selectedEditPermission,
                    onSelect: (option) {
                      setState(() {
                        _selectedEditPermission = option;
                      });
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckboxCardCluster({
    required List<String> options,
    required String? selectedOption,
    required ValueChanged<String> onSelect,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          for (int i = 0; i < options.length; i++) ...[
            InkWell(
              onTap: () => onSelect(options[i]),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 16.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        options[i],
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          color: _deepBlack,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: selectedOption == options[i]
                          ? const Icon(Icons.check, size: 20, color: _actionRed)
                          : null,
                    ),
                  ],
                ),
              ),
            ),
            if (i < options.length - 1)
              Divider(height: 1, thickness: 1, color: Colors.grey.shade200),
          ],
        ],
      ),
    );
  }
}
