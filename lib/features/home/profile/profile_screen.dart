import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:food_delivery/core/theme/app_theme.dart';
import 'package:food_delivery/data/models/restaurant_models.dart';
import 'package:food_delivery/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:food_delivery/features/home/profile/viewmodel/profile_viewmodel.dart';
import 'package:food_delivery/features/home/profile/favorites_screen.dart';
import 'package:food_delivery/features/payment/view/payment_screen.dart';
import 'package:food_delivery/core/services/location_service.dart';
import 'package:food_delivery/features/home/viewmodel/home_viewmodel.dart';
import 'package:food_delivery/shared/widgets/shared_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileViewModel>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('Profile', style: AppTextStyles.h3),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              final profile = context.read<ProfileViewModel>().profile;
              if (profile != null) {
                _showEditProfileSheet(context, profile);
              }
            },
          ),
        ],
      ),
      body: Consumer<ProfileViewModel>(
        builder: (context, vm, _) {
          final auth = context.watch<AuthViewModel>();
          if (vm.isLoading) return const _ProfileShimmer();
          if (vm.hasError || vm.profile == null) {
            return _ErrorView(onRetry: vm.init);
          }

          final profile = vm.profile!;
          final userName = auth.userName ?? profile.name;
          final userEmail = auth.userEmail ?? profile.email;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
            children: [
              // ── Avatar + Name ────────────────────────────
              _ProfileHeader(
                profile: profile,
                displayName: userName,
                displayEmail: userEmail,
              ),
              const SizedBox(height: 28),

              // ── Delivery Addresses ────────────────────────
              _SectionCard(
                title: '📍 Saved Addresses',
                children: profile.addresses
                    .map((addr) => _AddressTile(address: addr))
                    .toList(),
              ),
              const SizedBox(height: 16),

              // ── Favorites ─────────────────────────────────
              _SectionCard(
                title: '❤️ Favorites',
                children: [
                  _MenuTile(
                    icon: Icons.favorite_rounded,
                    label: 'Favorite restaurants',
                    trailing:
                        '${context.watch<HomeViewModel>().favoriteRestaurants.length}',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FavoritesScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ── Payment Methods ───────────────────────────
              _SectionCard(
                title: '💳 Payment Methods',
                children: [
                  if (profile.paymentMethods.isEmpty) ...[
                    _MenuTile(
                      icon: Icons.credit_card_rounded,
                      label: 'Add Credit / Debit Card',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PaymentScreen(),
                          ),
                        );
                      },
                    ),
                    _MenuTile(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Wallet Balance',
                      trailing: '\$0.00',
                    ),
                  ] else ...[
                    for (final method in profile.paymentMethods)
                      _MenuTile(
                        icon: Icons.credit_card_rounded,
                        label:
                            '${method.icon} ${method.displayLabel}${method.id == profile.defaultPaymentMethodId ? ' (Default)' : ''}',
                        trailing: method.last4 != null
                            ? '•••• ${method.last4}'
                            : null,
                        onTap: () async {
                          await context
                              .read<ProfileViewModel>()
                              .setDefaultPaymentMethod(method.id);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Set ${method.label} as your default checkout method.'),
                            ),
                          );
                        },
                      ),
                    _MenuTile(
                      icon: Icons.add,
                      label: 'Add another card',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PaymentScreen(),
                          ),
                        );
                      },
                    ),
                    _MenuTile(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Wallet Balance',
                      trailing: '\$0.00',
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),

              // ── Settings ──────────────────────────────────
              const _SectionCard(
                title: '⚙️ Settings',
                children: [
                  _MenuTile(
                    icon: Icons.notifications_outlined,
                    label: 'Notifications',
                  ),
                  _MenuTile(
                    icon: Icons.lock_outline_rounded,
                    label: 'Privacy & Security',
                  ),
                  _MenuTile(
                    icon: Icons.language_rounded,
                    label: 'Language',
                    trailing: 'English',
                  ),
                  _MenuTile(
                    icon: Icons.help_outline_rounded,
                    label: 'Help & Support',
                  ),
                  _MenuTile(
                    icon: Icons.info_outline_rounded,
                    label: 'About',
                    trailing: 'v1.0.0',
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Logout ────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: () => context.read<AuthViewModel>().signOut(),
                  icon: const Icon(Icons.logout_rounded,
                      color: AppColors.error),
                  label: Text(
                    'Sign Out',
                    style: AppTextStyles.button
                        .copyWith(color: AppColors.error),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.error),
                    shape: const RoundedRectangleBorder(
                        borderRadius: AppRadius.full),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showEditProfileSheet(BuildContext context, UserProfile profile) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditProfileSheet(profile: profile),
    );
  }
}

// ─────────────────────────────────────────────
// Edit profile
// ─────────────────────────────────────────────
class _EditProfileSheet extends StatefulWidget {
  final UserProfile profile;
  const _EditProfileSheet({required this.profile});

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _labelController;
  late final TextEditingController _addressController;
  bool _isSaving = false;
  bool _isFetchingLocation = false;
  double? _currentLat;
  double? _currentLng;

  @override
  void initState() {
    super.initState();
    final address = widget.profile.addresses.isNotEmpty
        ? widget.profile.addresses.first
        : DeliveryAddress(
            id: 'a1',
            label: 'Home',
            address: '',
            lat: 0.0,
            lng: 0.0,
          );

    _nameController = TextEditingController(text: widget.profile.name);
    _phoneController = TextEditingController(text: widget.profile.phone);
    _labelController = TextEditingController(text: address.label);
    _addressController = TextEditingController(text: address.address);
    _currentLat = address.lat;
    _currentLng = address.lng;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _labelController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final existingAddress = widget.profile.addresses.isNotEmpty
        ? widget.profile.addresses.first
        : DeliveryAddress(
            id: 'a1',
            label: 'Home',
            address: '',
            lat: 0.0,
            lng: 0.0,
          );

    final updatedAddress = DeliveryAddress(
      id: existingAddress.id,
      label: _labelController.text.trim(),
      address: _addressController.text.trim(),
      lat: _currentLat ?? existingAddress.lat,
      lng: _currentLng ?? existingAddress.lng,
    );

    final updatedProfile = widget.profile.copyWith(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      addresses: [updatedAddress],
      defaultAddressId: updatedAddress.id,
    );

    try {
      await context.read<ProfileViewModel>().saveProfile(updatedProfile);
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update profile')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _useCurrentLocation() async {
    setState(() {
      _isFetchingLocation = true;
    });

    try {
      final locationService = LocationService();
      final position = await locationService.getCurrentPosition();

      if (position == null) {
        final serviceEnabled = await locationService.isLocationServiceEnabled();
        final deniedForever = await locationService.isPermissionPermanentlyDenied();

        if (mounted) {
          if (!serviceEnabled) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Please enable location services on your device.')),
            );
          } else if (deniedForever) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Location permission denied permanently. Please allow it from app settings.')),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Location permission denied or unavailable.')),
            );
          }
        }
        return;
      }

      final addressText = await LocationService().getAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (mounted) {
        _currentLat = position.latitude;
        _currentLng = position.longitude;
        _addressController.text = addressText;
        if (_labelController.text.trim().isEmpty) {
          _labelController.text = 'Home';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Current location added to your profile.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isFetchingLocation = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              children: [
                Container(
                  width: 72,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.textHint.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Edit Profile', style: AppTextStyles.h3),
                const SizedBox(height: 20),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildTextField(
                        controller: _nameController,
                        label: 'Name',
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Please enter your name'
                                : null,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _phoneController,
                        label: 'Phone',
                        keyboardType: TextInputType.phone,
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Please enter your phone number'
                                : null,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _labelController,
                        label: 'Address label',
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Please enter an address label'
                                : null,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _addressController,
                        label: 'Delivery address',
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Please enter your address'
                                : null,
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: _isFetchingLocation ? null : _useCurrentLocation,
                          icon: _isFetchingLocation
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.location_on_outlined),
                          label: Text(
                            'Use current location',
                            style: AppTextStyles.button.copyWith(color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: const RoundedRectangleBorder(
                              borderRadius: AppRadius.full,
                            ),
                          ),
                        ),
                      ),
                      if (_currentLat != null && _currentLng != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            'Saved coordinates: ${_currentLat!.toStringAsFixed(5)}, ${_currentLng!.toStringAsFixed(5)}',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _saveProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: const RoundedRectangleBorder(
                              borderRadius: AppRadius.full,
                            ),
                          ),
                          child: _isSaving
                              ? const CircularProgressIndicator()
                              : Text('Save changes', style: AppTextStyles.button),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// ProfileHeader
// ─────────────────────────────────────────────
class _ProfileHeader extends StatelessWidget {
  final UserProfile profile;
  final String displayName;
  final String displayEmail;

  const _ProfileHeader({
    required this.profile,
    required this.displayName,
    required this.displayEmail,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lg,
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                profile.initials,
                style: AppTextStyles.h2.copyWith(color: Colors.white),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(displayName, style: AppTextStyles.h3),
                const SizedBox(height: 4),
                Text(
                  displayEmail,
                  style: AppTextStyles.bodyMd
                      .copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 2),
                Text(
                  profile.phone,
                  style: AppTextStyles.bodyMd
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// SectionCard
// ─────────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lg,
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(title, style: AppTextStyles.h4),
          ),
          const Divider(height: 1, color: AppColors.divider),
          ...children,
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// AddressTile
// ─────────────────────────────────────────────
class _AddressTile extends StatelessWidget {
  final DeliveryAddress address;
  const _AddressTile({required this.address});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Text(address.icon, style: const TextStyle(fontSize: 22)),
      title: Text(address.label, style: AppTextStyles.label),
      subtitle: Text(
        address.address,
        style:
            AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary),
      ),
      trailing: const Icon(Icons.chevron_right_rounded,
          color: AppColors.textHint),
      onTap: () {},
    );
  }
}

// ─────────────────────────────────────────────
// MenuTile
// ─────────────────────────────────────────────
class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? trailing;
  final VoidCallback? onTap;

  const _MenuTile({
    required this.icon,
    required this.label,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Icon(icon, color: AppColors.textSecondary, size: 22),
      title: Text(label, style: AppTextStyles.label),
      trailing: trailing != null
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(trailing!,
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.textHint)),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right_rounded,
                    color: AppColors.textHint, size: 18),
              ],
            )
          : const Icon(Icons.chevron_right_rounded,
              color: AppColors.textHint),
      onTap: onTap ?? () {},
    );
  }
}

// ─────────────────────────────────────────────
// Supporting widgets
// ─────────────────────────────────────────────
class _ProfileShimmer extends StatelessWidget {
  const _ProfileShimmer();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppShimmer(
              width: double.infinity, height: 100, borderRadius: AppRadius.lg),
          SizedBox(height: 20),
          AppShimmer(
              width: double.infinity, height: 160, borderRadius: AppRadius.lg),
          SizedBox(height: 16),
          AppShimmer(
              width: double.infinity, height: 200, borderRadius: AppRadius.lg),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('😕', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text('Could not load profile', style: AppTextStyles.h3),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding:
                  const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.full),
            ),
            child: Text('Retry', style: AppTextStyles.button),
          ),
        ],
      ),
    );
  }
}