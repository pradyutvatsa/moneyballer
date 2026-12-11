import 'package:material_ui/material_ui.dart';

class EditMemberFieldScreen extends StatefulWidget {
  final String fieldLabel;
  final String? initialEditPermission;

  const EditMemberFieldScreen({
    super.key,
    required this.fieldLabel,
    this.initialEditPermission,
  });

  @override
  State<EditMemberFieldScreen> createState() => _EditMemberFieldScreenState();
}

class _EditMemberFieldScreenState extends State<EditMemberFieldScreen> {
  static const String defaultPermission =
      'Editable by administrators and members';

  static const List<String> _editPermissionOptions = [
    'Editable only by admins',
    'Editable by administrators and members',
  ];

  late String _selectedEditPermission;

  // App Palette
  static const Color _crispWhite = Color(0xFFFAF7F2);
  static const Color _deepBlack = Color(0xFF0F0F0F);
  static const Color _actionRed = Color(0xFFD32F2F);

  @override
  void initState() {
    super.initState();
    _selectedEditPermission =
        widget.initialEditPermission != null &&
            _editPermissionOptions.contains(widget.initialEditPermission)
        ? widget.initialEditPermission!
        : defaultPermission;
  }

  void _onSave() {
    Navigator.of(context).pop(_selectedEditPermission);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _crispWhite,
      body: SafeArea(
        child: Column(
          children: [
            // Top Navigation Header: Cancel pill | Edit Member Field | Save pill
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // 1. Top Left: Cancel inside a round pill
                  _buildPillButton(
                    label: 'Cancel',
                    onTap: () => Navigator.of(context).pop(),
                  ),

                  // 3. Center Heading: Edit Member Field
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Edit Member Field',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: _deepBlack,
                        ),
                      ),
                    ),
                  ),

                  // 2. Top Right: Save inside a round pill
                  _buildPillButton(label: 'Save', onTap: _onSave),
                ],
              ),
            ),

            // Screen Body
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 20.0,
                ),
                children: [
                  // 4. Field Name Card ("Birth Date")
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 16.0,
                    ),
                    child: Text(
                      widget.fieldLabel,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: _deepBlack,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // 5. Edit permissions Card Cluster
                  Text(
                    'Edit permissions',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      children: [
                        for (
                          int i = 0;
                          i < _editPermissionOptions.length;
                          i++
                        ) ...[
                          InkWell(
                            onTap: () {
                              setState(() {
                                _selectedEditPermission =
                                    _editPermissionOptions[i];
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20.0,
                                vertical: 16.0,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      _editPermissionOptions[i],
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
                                    child:
                                        _selectedEditPermission ==
                                            _editPermissionOptions[i]
                                        ? const Icon(
                                            Icons.check,
                                            size: 20,
                                            color: _actionRed,
                                          )
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (i < _editPermissionOptions.length - 1)
                            Divider(
                              height: 1,
                              thickness: 1,
                              color: Colors.grey.shade200,
                            ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPillButton({
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: _deepBlack,
          ),
        ),
      ),
    );
  }
}
