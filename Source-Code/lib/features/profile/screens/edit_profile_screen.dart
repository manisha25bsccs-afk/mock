import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/form_validators.dart';
import '../../../core/widgets/widgets.dart';
import '../../onboarding/controllers/onboarding_controller.dart';

/// Validated Edit Profile form updating the local GroomGo user profile.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _areaCtrl;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void initState() {
    super.initState();
    final user = ref.read(onboardingControllerProvider).user;
    _nameCtrl = TextEditingController(text: user?.name ?? 'Guest');
    _emailCtrl = TextEditingController(
      text: user?.email ?? 'guest@groomgo.app',
    );
    _phoneCtrl = TextEditingController(
      text: (user?.phone.isNotEmpty ?? false) ? user!.phone : '9876543210',
    );
    _areaCtrl = TextEditingController(
      text: user?.preferredArea ?? 'Indiranagar',
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _areaCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      return;
    }

    await ref.read(onboardingControllerProvider.notifier).updateProfile(
          name: _nameCtrl.text,
          email: _emailCtrl.text,
          phone: _phoneCtrl.text,
          preferredArea: _areaCtrl.text,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully.')),
    );
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/profile');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return ResponsiveFrame(
      child: Scaffold(
        appBar: AppTopBar(
          title: 'Edit Profile',
          showDivider: true,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/profile'),
          ),
        ),
        body: Form(
          key: _formKey,
          autovalidateMode: _autovalidateMode,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: [
              Center(
                child: Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                    color: colors.accentTint,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.accent.withValues(alpha: 0.4),
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      _nameCtrl.text.trim().isEmpty
                          ? 'G'
                          : _nameCtrl.text.trim()[0].toUpperCase(),
                      style: context.textTheme.headlineLarge?.copyWith(
                        color: colors.accent,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              AppTextField(
                label: 'Full Name',
                hint: 'Your name',
                controller: _nameCtrl,
                prefixIcon: Icons.person_outline_rounded,
                onChanged: (_) => setState(() {}),
                validator: FormValidators.fullName,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: 'Email Address',
                hint: 'you@example.com',
                controller: _emailCtrl,
                prefixIcon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                validator: FormValidators.email,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: 'Mobile Number',
                hint: '9876543210',
                controller: _phoneCtrl,
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: FormValidators.phone,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: 'Preferred Area',
                hint: 'e.g., Indiranagar',
                controller: _areaCtrl,
                prefixIcon: Icons.location_on_outlined,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter area' : null,
              ),
              const SizedBox(height: AppSpacing.xxl),
              AppButton(
                label: 'Save Changes',
                isFullWidth: true,
                size: AppButtonSize.large,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
