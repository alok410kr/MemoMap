import 'package:flutter/material.dart';

import 'custom_widgets/default_priority_dialog.dart';
import 'custom_widgets/priority_distance_dialog.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: true,
      bottom: true,
      child: Scaffold(
        backgroundColor:
            isDarkMode ? const Color(0xFF0D1B2A) : const Color(0xFFF5F7FA),
        appBar: AppBar(
          backgroundColor: isDarkMode ? const Color(0xFF0D1B2A) : Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Settings',
            style: TextStyle(
              color: isDarkMode ? Colors.white : Colors.grey[800],
              fontWeight: FontWeight.w600,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(
              color: isDarkMode
                  ? const Color(0xFF1B2838)
                  : const Color(0xFFE4E7EC),
              height: 1,
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Section Header
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Text(
                'PREFERENCES',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDarkMode ? Colors.grey[500] : Colors.grey[600],
                  letterSpacing: 1.2,
                ),
              ),
            ),
            // Settings Card
            Container(
              decoration: BoxDecoration(
                color: isDarkMode ? const Color(0xFF1B2838) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDarkMode
                      ? const Color(0xFF2D3F50)
                      : const Color(0xFFE4E7EC),
                ),
                boxShadow: [
                  BoxShadow(
                    color: isDarkMode
                        ? Colors.black.withOpacity(0.2)
                        : Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildSettingsTile(
                    context: context,
                    icon: Icons.flag_outlined,
                    iconColor: const Color(0xFF4CAF50),
                    title: 'Default Priority',
                    subtitle: 'Set the default priority for new notes',
                    isDarkMode: isDarkMode,
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) =>
                            DefaultPriorityDialog(),
                      );
                    },
                    showDivider: true,
                  ),
                  _buildSettingsTile(
                    context: context,
                    icon: Icons.social_distance_outlined,
                    iconColor: const Color(0xFF2196F3),
                    title: 'Priority Distances',
                    subtitle: 'Configure reminder distances for each priority',
                    isDarkMode: isDarkMode,
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) =>
                            PriorityDistanceDialog(),
                      );
                    },
                    showDivider: false,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // About Section
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Text(
                'ABOUT',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDarkMode ? Colors.grey[500] : Colors.grey[600],
                  letterSpacing: 1.2,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: isDarkMode ? const Color(0xFF1B2838) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDarkMode
                      ? const Color(0xFF2D3F50)
                      : const Color(0xFFE4E7EC),
                ),
                boxShadow: [
                  BoxShadow(
                    color: isDarkMode
                        ? Colors.black.withOpacity(0.2)
                        : Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: _buildSettingsTile(
                context: context,
                icon: Icons.info_outline,
                iconColor: const Color(0xFF9C27B0),
                title: 'Version',
                subtitle: 'v1.0.0',
                isDarkMode: isDarkMode,
                onTap: null,
                showDivider: false,
                showArrow: false,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool isDarkMode,
    required VoidCallback? onTap,
    required bool showDivider,
    bool showArrow = true,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: showDivider
              ? const BorderRadius.vertical(top: Radius.circular(16))
              : BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode ? Colors.white : Colors.grey[800],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color:
                              isDarkMode ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                if (showArrow)
                  Icon(
                    Icons.chevron_right,
                    color: isDarkMode ? Colors.grey[600] : Colors.grey[400],
                  ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            indent: 64,
            color:
                isDarkMode ? const Color(0xFF2D3F50) : const Color(0xFFE4E7EC),
          ),
      ],
    );
  }
}
