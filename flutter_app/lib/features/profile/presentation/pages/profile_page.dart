import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/profile_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late ProfileService _profileService;
  Map<String, dynamic>? _userProfile;
  Map<String, dynamic>? _userPreferences;
  Map<String, dynamic>? _userSecurity;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // TODO: Pass accessToken if needed
    _profileService = ProfileService();
    _fetchProfileData();
  }

  Future<void> _fetchProfileData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final profile = await _profileService.getUserProfile();
      final preferences = await _profileService.getUserPreferences();
      final security = await _profileService.getUserSecurity();
      setState(() {
        _userProfile = profile;
        _userPreferences = preferences;
        _userSecurity = security;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
        ),
        body: Center(child: Text('Error: $_error')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // TODO: Navigate to settings
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          children: [
            _buildProfileHeader(),
            const SizedBox(height: AppConstants.largePadding),
            _buildAccountSection(),
            const SizedBox(height: AppConstants.defaultPadding),
            _buildPreferencesSection(),
            const SizedBox(height: AppConstants.defaultPadding),
            _buildSecuritySection(),
            const SizedBox(height: AppConstants.defaultPadding),
            _buildSupportSection(),
            const SizedBox(height: AppConstants.defaultPadding),
            _buildLogoutSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    final name = _userProfile?['name']?.toString() ?? _userProfile?['full_name']?.toString() ?? 'User';
    final email = _userProfile?['email']?.toString() ?? 'user@example.com';
    final initials = name.isNotEmpty 
        ? name.split(' ').map((n) => n.isNotEmpty ? n[0] : '').take(2).join('').toUpperCase()
        : 'U';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.largePadding),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: AppTheme.primaryColor,
              child: Text(
                initials,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            Text(
              name,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.smallPadding),
            Text(
              email,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppTheme.textSecondaryColor,
              ),
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            OutlinedButton.icon(
              onPressed: () {
                // TODO: Edit profile
              },
              icon: const Icon(Icons.edit),
              label: const Text('Edit Profile'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountSection() {
    return _buildSection(
      title: 'Account',
      items: [
        _buildMenuItem(
          icon: Icons.person_outline,
          title: 'Personal Information',
          subtitle: 'Update your personal details',
          onTap: () {
            // TODO: Navigate to personal info
          },
        ),
        _buildMenuItem(
          icon: Icons.account_balance_wallet_outlined,
          title: 'Financial Profile',
          subtitle: 'Income sources and financial goals',
          onTap: () {
            // TODO: Navigate to financial profile
          },
        ),
        _buildMenuItem(
          icon: Icons.credit_card_outlined,
          title: 'Payment Methods',
          subtitle: 'Manage cards and bank accounts',
          onTap: () {
            // TODO: Navigate to payment methods
          },
        ),
      ],
    );
  }

  Widget _buildPreferencesSection() {
    return _buildSection(
      title: 'Preferences',
      items: [
        _buildMenuItem(
          icon: Icons.notifications_outlined,
          title: 'Notifications',
          subtitle: 'Manage your notifications',
          onTap: () {
            // TODO: Navigate to notifications settings
          },
        ),
        _buildMenuItem(
          icon: Icons.attach_money,
          title: 'Currency & Region',
          subtitle: _userPreferences?['currency']?.toString() ?? 'USD - United States',
          onTap: () {
            // TODO: Navigate to currency settings
          },
        ),
        _buildMenuItem(
          icon: Icons.category_outlined,
          title: 'Categories',
          subtitle: 'Customize your expense categories',
          onTap: () {
            // TODO: Navigate to categories management
          },
        ),
        _buildMenuItem(
          icon: Icons.dark_mode_outlined,
          title: 'Theme',
          subtitle: _userPreferences?['theme']?.toString() ?? 'System default',
          onTap: () {
            // TODO: Show theme picker
          },
        ),
      ],
    );
  }

  Widget _buildSecuritySection() {
    return _buildSection(
      title: 'Security',
      items: [
        _buildMenuItem(
          icon: Icons.lock_outline,
          title: 'Change Password',
          subtitle: 'Update your account password',
          onTap: () {
            // TODO: Navigate to change password
          },
        ),
        _buildMenuItem(
          icon: Icons.security,
          title: 'Two-Factor Authentication',
          subtitle: 'Add an extra layer of security',
          onTap: () {
            // TODO: Navigate to 2FA settings
          },
        ),
        _buildMenuItem(
          icon: Icons.fingerprint,
          title: 'Biometric Lock',
          subtitle: 'Use fingerprint or face unlock',
          trailing: Switch(
            value: _userSecurity?['biometric_enabled'] == true,
            onChanged: (value) {
              // TODO: Toggle biometric lock
            },
          ),
          onTap: null,
        ),
      ],
    );
  }

  Widget _buildSupportSection() {
    return _buildSection(
      title: 'Support',
      items: [
        _buildMenuItem(
          icon: Icons.help_outline,
          title: 'Help Center',
          subtitle: 'Find answers to common questions',
          onTap: () {
            // TODO: Navigate to help center
          },
        ),
        _buildMenuItem(
          icon: Icons.contact_support_outlined,
          title: 'Contact Support',
          subtitle: 'Get in touch with our team',
          onTap: () {
            // TODO: Navigate to contact support
          },
        ),
        _buildMenuItem(
          icon: Icons.feedback_outlined,
          title: 'Send Feedback',
          subtitle: 'Help us improve PocketPilot',
          onTap: () {
            // TODO: Show feedback form
          },
        ),
        _buildMenuItem(
          icon: Icons.star_outline,
          title: 'Rate App',
          subtitle: 'Rate us on the app store',
          onTap: () {
            // TODO: Open app store rating
          },
        ),
      ],
    );
  }

  Widget _buildLogoutSection() {
    return Card(
      child: Column(
        children: [
          _buildMenuItem(
            icon: Icons.info_outline,
            title: 'About',
            subtitle: 'Version 1.0.0',
            onTap: () {
              _showAboutDialog();
            },
          ),
          const Divider(height: 1),
          _buildMenuItem(
            icon: Icons.logout,
            title: 'Sign Out',
            subtitle: 'Sign out of your account',
            titleColor: AppTheme.errorColor,
            iconColor: AppTheme.errorColor,
            onTap: () {
              _showLogoutDialog();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondaryColor,
            ),
          ),
        ),
        Card(
          child: Column(
            children: items.map((item) {
              final index = items.indexOf(item);
              return Column(
                children: [
                  item,
                  if (index < items.length - 1) const Divider(height: 1),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    Color? titleColor,
    Color? iconColor,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: iconColor ?? AppTheme.textSecondaryColor,
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w500,
          color: titleColor,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppTheme.textSecondaryColor,
        ),
      ),
      trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right) : null),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppConstants.defaultPadding,
        vertical: AppConstants.smallPadding,
      ),
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'PocketPilot',
      applicationVersion: '1.0.0',
      applicationIcon: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: AppTheme.primaryColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(
          Icons.account_balance_wallet,
          color: Colors.white,
          size: 32,
        ),
      ),
      children: [
        const Text(
          'PocketPilot helps you manage your budget and track expenses with ease. '
          'Take control of your financial future today!',
        ),
      ],
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _handleLogout();
            },
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.errorColor,
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  void _handleLogout() {
    // TODO: Implement actual logout logic
    context.go('/login');
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Signed out successfully'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}