import 'dart:convert';

import 'package:amplify_api/amplify_api.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneyballer/features/teams/add_custom_field_screen.dart';
import 'package:moneyballer/features/teams/edit_member_field_screen.dart';
import 'package:moneyballer/models/ModelProvider.dart';

class MemberFieldConfig {
  final String id;
  final String label;
  final bool enabled;
  final bool isCustom;
  final String fieldType;
  final bool isRequired;
  final String? visibility;
  final String? editPermission;

  const MemberFieldConfig({
    required this.id,
    required this.label,
    this.enabled = false,
    this.isCustom = false,
    this.fieldType = 'Text',
    this.isRequired = false,
    this.visibility,
    this.editPermission,
  });

  String get statusSummary {
    final parts = <String>[if (isCustom) fieldType, if (isRequired) 'Required'];
    return parts.join(' • ');
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'enabled': enabled,
    'isCustom': isCustom,
    'fieldType': fieldType,
    'isRequired': isRequired,
    'visibility': visibility,
    'editPermission': editPermission,
  };

  factory MemberFieldConfig.fromJson(Map<String, dynamic> json) {
    return MemberFieldConfig(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      enabled: json['enabled'] as bool? ?? false,
      isCustom: json['isCustom'] as bool? ?? false,
      fieldType: json['fieldType'] as String? ?? 'Text',
      isRequired: json['isRequired'] as bool? ?? false,
      visibility: json['visibility'] as String?,
      editPermission: json['editPermission'] as String?,
    );
  }

  MemberFieldConfig copyWith({
    String? id,
    String? label,
    bool? enabled,
    bool? isCustom,
    String? fieldType,
    bool? isRequired,
    String? visibility,
    String? editPermission,
  }) {
    return MemberFieldConfig(
      id: id ?? this.id,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
      isCustom: isCustom ?? this.isCustom,
      fieldType: fieldType ?? this.fieldType,
      isRequired: isRequired ?? this.isRequired,
      visibility: visibility ?? this.visibility,
      editPermission: editPermission ?? this.editPermission,
    );
  }
}

/// Persists member field configurations per squad in memory and DynamoDB
class SquadMemberFieldsStore {
  static final Map<String, List<MemberFieldConfig>> _byTeamId = {};

  static const List<MemberFieldConfig> defaultFields = [
    MemberFieldConfig(id: 'birth_date', label: 'Birth date'),
    MemberFieldConfig(id: 'address', label: 'Address'),
    MemberFieldConfig(id: 'email_address', label: 'Email address'),
  ];

  static List<MemberFieldConfig> parseConfigJson(String? rawJson) {
    if (rawJson == null || rawJson.trim().isEmpty) {
      return defaultFields.toList();
    }
    try {
      final dynamic decoded = jsonDecode(rawJson);
      if (decoded is List) {
        final List<MemberFieldConfig> parsed = [];
        for (final dynamic item in decoded) {
          if (item is Map<String, dynamic>) {
            parsed.add(MemberFieldConfig.fromJson(item));
          } else if (item is Map) {
            parsed.add(
              MemberFieldConfig.fromJson(Map<String, dynamic>.from(item)),
            );
          }
        }
        if (parsed.isNotEmpty) return parsed;
      }
    } catch (e) {
      safePrint('Failed to parse memberFieldsConfig: $e');
    }
    return defaultFields.toList();
  }

  static List<MemberFieldConfig> getForTeam(Team team) {
    if (_byTeamId.containsKey(team.id)) {
      return _byTeamId[team.id]!;
    }
    final List<MemberFieldConfig> parsed = parseConfigJson(
      team.memberFieldsConfig,
    );
    _byTeamId[team.id] = List<MemberFieldConfig>.unmodifiable(parsed);
    return _byTeamId[team.id]!;
  }

  static Future<Team?> saveForTeam(
    Team team,
    List<MemberFieldConfig> fields,
  ) async {
    _byTeamId[team.id] = List<MemberFieldConfig>.unmodifiable(fields);

    final serializedList = fields.map((field) => field.toJson()).toList();

    final String serialized = jsonEncode(serializedList);
    final Team updatedTeam = team.copyWith(memberFieldsConfig: serialized);

    try {
      final request = ModelMutations.update(updatedTeam);
      final response = await Amplify.API.mutate(request: request).response;

      if (response.hasErrors) {
        safePrint('Save memberFieldsConfig errors: ${response.errors}');
        return null;
      }
      safePrint('Saved memberFieldsConfig to DynamoDB for squad ${team.id}');
      return response.data ?? updatedTeam;
    } on ApiException catch (e) {
      safePrint('Failed to save memberFieldsConfig: $e');
      return null;
    }
  }
}

class MemberFieldsScreen extends StatefulWidget {
  final Team team;

  const MemberFieldsScreen({super.key, required this.team});

  @override
  State<MemberFieldsScreen> createState() => _MemberFieldsScreenState();
}

class _MemberFieldsScreenState extends State<MemberFieldsScreen> {
  late Team _currentTeam;
  late List<MemberFieldConfig> _fields;
  bool _isSyncing = false;

  // Premium Color Palette
  static const Color _crispWhite = Color(0xFFFAF7F2);
  static const Color _deepBlack = Color(0xFF0F0F0F);
  static const Color _champagneGold = Color(0xFFC2A878);
  static const Color _actionRed = Color(0xFFD32F2F);

  @override
  void initState() {
    super.initState();
    _currentTeam = widget.team;
    _fields = List<MemberFieldConfig>.from(
      SquadMemberFieldsStore.getForTeam(_currentTeam),
    );
    _refreshTeamFromBackend();
  }

  Future<void> _refreshTeamFromBackend() async {
    try {
      final request = ModelQueries.get(
        Team.classType,
        TeamModelIdentifier(id: _currentTeam.id),
      );
      final response = await Amplify.API.query(request: request).response;
      final latestTeam = response.data;

      if (latestTeam != null && mounted) {
        final latestFields = SquadMemberFieldsStore.parseConfigJson(
          latestTeam.memberFieldsConfig,
        );
        setState(() {
          _currentTeam = latestTeam;
          _fields = latestFields;
        });
        SquadMemberFieldsStore._byTeamId[latestTeam.id] =
            List<MemberFieldConfig>.unmodifiable(latestFields);
      }
    } on ApiException catch (e) {
      safePrint('Error refreshing Team memberFieldsConfig: $e');
    }
  }

  Future<void> _persistFields() async {
    setState(() => _isSyncing = true);
    final savedTeam = await SquadMemberFieldsStore.saveForTeam(
      _currentTeam,
      _fields,
    );
    if (mounted) {
      setState(() {
        if (savedTeam != null) _currentTeam = savedTeam;
        _isSyncing = false;
      });
    }
  }

  Future<void> _onFieldTapped(MemberFieldConfig field) async {
    if (field.id == 'birth_date' ||
        field.id == 'address' ||
        field.id == 'email_address') {
      final String cardTitle = switch (field.id) {
        'birth_date' => 'Birth Date',
        'address' => 'Address',
        'email_address' => 'Email address',
        _ => field.label,
      };

      final String? updatedPermission = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (context) => EditMemberFieldScreen(
            fieldLabel: cardTitle,
            initialEditPermission: field.editPermission,
          ),
        ),
      );

      if (updatedPermission != null && mounted) {
        setState(() {
          _fields = _fields.map((item) {
            if (item.id == field.id) {
              return item.copyWith(editPermission: updatedPermission);
            }
            return item;
          }).toList();
        });
        await _persistFields();
      }
      return;
    }
  }

  Future<void> _openAddCustomFieldScreen() async {
    final CustomFieldResult? result = await Navigator.push<CustomFieldResult>(
      context,
      MaterialPageRoute(builder: (context) => const AddCustomFieldScreen()),
    );

    if (result != null && mounted) {
      setState(() {
        _fields.add(
          MemberFieldConfig(
            id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
            label: result.name,
            enabled: true,
            isCustom: true,
            fieldType: result.fieldType,
            isRequired: result.isRequired,
            visibility: result.visibility,
            editPermission: result.editPermission,
          ),
        );
      });
      await _persistFields();
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultFields = _fields.where((f) => !f.isCustom).toList();
    final customFields = _fields.where((f) => f.isCustom).toList();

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
          onPressed: () => Navigator.of(context).pop(true),
        ),
        actions: [
          if (_isSyncing)
            const Padding(
              padding: EdgeInsets.only(right: 16.0),
              child: Center(
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: _champagneGold,
                  ),
                ),
              ),
            ),
        ],
        centerTitle: true,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Member fields',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: _deepBlack,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _currentTeam.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w300,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 28.0),
        children: [
          // Cluster Heading: Default member fields
          Text(
            'Default member fields',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade800,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 12),

          // Card Cluster: Birth date, Address, Email address
          _buildCardCluster(defaultFields),

          // Custom Fields Cluster (renders once user adds custom fields)
          if (customFields.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              'Custom member fields',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 12),
            _buildCardCluster(customFields),
          ],

          const SizedBox(height: 20),

          // Action Button with Red Font Text: "Add custom field"
          InkWell(
            onTap: _openAddCustomFieldScreen,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 16.0,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: const Center(
                child: Text(
                  'Add custom field',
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
    );
  }

  Widget _buildCardCluster(List<MemberFieldConfig> items) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            _buildActionRow(
              field: items[i],
              isFirst: i == 0,
              isLast: i == items.length - 1,
            ),
            if (i < items.length - 1)
              Divider(height: 1, thickness: 1, color: Colors.grey.shade200),
          ],
        ],
      ),
    );
  }

  Widget _buildActionRow({
    required MemberFieldConfig field,
    required bool isFirst,
    required bool isLast,
  }) {
    final summary = field.statusSummary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _onFieldTapped(field),
        borderRadius: BorderRadius.vertical(
          top: isFirst ? const Radius.circular(8) : Radius.zero,
          bottom: isLast ? const Radius.circular(8) : Radius.zero,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 18.0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  field.label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: _deepBlack,
                  ),
                ),
              ),
              if (summary.isNotEmpty) ...[
                Text(
                  summary,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              const Icon(Icons.chevron_right, size: 20, color: _champagneGold),
            ],
          ),
        ),
      ),
    );
  }
}
