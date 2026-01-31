import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:memomap/src/shared/services/google_auth_service.dart';
import 'package:memomap/src/presentation/pages/support/support_screen.dart';
import 'package:memomap/src/presentation/pages/authentication/google_sign_in_view.dart';
import 'package:provider/provider.dart';

import '../../../providers/user_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../settings/settings_screen.dart';

class NavDrawer extends StatefulWidget {
  const NavDrawer({super.key});

  @override
  State<NavDrawer> createState() => _NavDrawerState();
}

class _NavDrawerState extends State<NavDrawer> {
  bool _isSigningIn = false;

  Future<void> _handleSignIn(
      BuildContext context, UserProvider userProvider) async {
    if (_isSigningIn) return;

    setState(() => _isSigningIn = true);

    try {
      final success = await SignInService.signInWithGoogle(context);

      if (success) {
        final User? user = await SignInService.getCurrentUser();
        if (user != null && mounted) {
          userProvider.setUserDetails(
            user.displayName ?? '',
            user.email ?? '',
            user.photoURL ?? '',
            0,
          );
          print('✅ UserProvider updated: ${user.email}');
          Navigator.pop(context); // Close the drawer
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isSigningIn = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;
    final theme = Theme.of(context);

    // Professional color palette
    final backgroundColor = isDark ? const Color(0xFF1A1A2E) : Colors.white;
    final headerColor =
        isDark ? const Color(0xFF16213E) : const Color(0xFFF8FAFC);
    final cardColor = isDark ? const Color(0xFF0F3460) : Colors.white;
    final textPrimary =
        isDark ? const Color(0xFFE8E8E8) : const Color(0xFF1A1A2E);
    final textSecondary =
        isDark ? const Color(0xFFB0B0B0) : const Color(0xFF64748B);
    final accentColor = const Color(0xFF156FEE);
    final dividerColor =
        isDark ? const Color(0xFF2D3748) : const Color(0xFFE2E8F0);

    return Drawer(
      backgroundColor: backgroundColor,
      child: Column(
        children: [
          // Header Section
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 24,
              left: 20,
              right: 20,
              bottom: 24,
            ),
            decoration: BoxDecoration(
              color: headerColor,
              border: Border(
                bottom: BorderSide(
                  color: dividerColor,
                  width: 1,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Profile',
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 16),
                // Profile Card
                InkWell(
                  onTap:
                      userProvider.email == null || userProvider.email!.isEmpty
                          ? () => _handleSignIn(context, userProvider)
                          : null, // Don't allow tap if already signed in
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF2D3748)
                            : const Color(0xFFE2E8F0),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Avatar
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [accentColor, const Color(0xFF4A90E2)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: accentColor.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: _isSigningIn
                              ? const Center(
                                  child: SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  ),
                                )
                              : userProvider.photoURL != null &&
                                      userProvider.photoURL!.isNotEmpty
                                  ? ClipOval(
                                      child: Image.network(
                                        userProvider.photoURL!,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                Center(
                                          child: Text(
                                            (userProvider.name ?? 'U')[0]
                                                .toUpperCase(),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 22,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    )
                                  : Center(
                                      child: Text(
                                        (userProvider.name ?? 'U')[0]
                                            .toUpperCase(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                        ),
                        const SizedBox(width: 14),
                        // User Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isSigningIn
                                    ? 'Signing in...'
                                    : (userProvider.name ?? 'Sign In'),
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _isSigningIn
                                    ? 'Please wait...'
                                    : (userProvider.email ??
                                        'Tap to sign in with Google'),
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Menu Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                // Dark Mode Toggle
                Consumer<ThemeProvider>(
                  builder: (context, themeProvider, child) {
                    return _buildMenuTile(
                      icon: themeProvider.isDarkMode
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                      iconColor: themeProvider.isDarkMode
                          ? const Color(0xFFFFD93D)
                          : const Color(0xFFFF9500),
                      title: 'Dark Mode',
                      subtitle: themeProvider.isDarkMode
                          ? 'Dark theme enabled'
                          : 'Light theme enabled',
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      trailing: Switch(
                        value: themeProvider.isDarkMode,
                        onChanged: (value) => themeProvider.toggleTheme(),
                        activeColor: accentColor,
                        activeTrackColor: accentColor.withOpacity(0.3),
                        inactiveThumbColor: const Color(0xFF94A3B8),
                        inactiveTrackColor: const Color(0xFFE2E8F0),
                      ),
                    );
                  },
                ),

                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Divider(color: dividerColor, height: 1),
                ),

                // Settings
                _buildMenuTile(
                  icon: Icons.settings_rounded,
                  iconColor: accentColor,
                  title: 'Settings',
                  subtitle: 'Preferences & configuration',
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => SettingsScreen()));
                  },
                ),

                // Support
                _buildMenuTile(
                  icon: Icons.help_outline_rounded,
                  iconColor: const Color(0xFF10B981),
                  title: 'Support',
                  subtitle: 'Help & feedback',
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => SupportScreen()));
                  },
                ),

                // Logout (only show if user is signed in)
                if (userProvider.email != null &&
                    userProvider.email!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: _buildMenuTile(
                      icon: Icons.logout_rounded,
                      iconColor: const Color(0xFFEF4444),
                      title: 'Logout',
                      subtitle: 'Sign out of your account',
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      onTap: () async {
                        final shouldLogout = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            backgroundColor:
                                isDark ? const Color(0xFF1A1A2E) : Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            title: Text(
                              'Logout',
                              style: TextStyle(color: textPrimary),
                            ),
                            content: Text(
                              'Are you sure you want to logout?',
                              style: TextStyle(color: textSecondary),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: Text(
                                  'Cancel',
                                  style: TextStyle(color: textSecondary),
                                ),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text(
                                  'Logout',
                                  style: TextStyle(color: Color(0xFFEF4444)),
                                ),
                              ),
                            ],
                          ),
                        );

                        if (shouldLogout == true) {
                          await SignInService.signOut();
                          userProvider.clearUser();
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                                builder: (context) => const LoginScreen()),
                            (route) => false,
                          );
                        }
                      },
                    ),
                  ),
              ],
            ),
          ),

          // Footer
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: dividerColor, width: 1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.location_on_rounded,
                  size: 16,
                  color: accentColor,
                ),
                const SizedBox(width: 6),
                Text(
                  'MemoMap',
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  ' • v1.0.0',
                  style: TextStyle(
                    color: textSecondary.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    required Color textPrimary,
    required Color textSecondary,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(
                color: textSecondary,
                fontSize: 12,
              ),
            )
          : null,
      trailing:
          trailing ?? Icon(Icons.chevron_right_rounded, color: textSecondary),
      onTap: onTap,
    );
  }
}
