import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/form_validators.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/onboarding_controller.dart';

/// Registration screen with complete client-side validation and responsive layout.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _acceptedTerms = false;
  bool _showTermsError = false;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final isFormValid = _formKey.currentState?.validate() ?? false;
    final hasTerms = _acceptedTerms;

    if (!isFormValid || !hasTerms) {
      setState(() {
        _autovalidateMode = AutovalidateMode.onUserInteraction;
        _showTermsError = !hasTerms;
      });
      return;
    }

    await ref.read(onboardingControllerProvider.notifier).register(
          name: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          password: _passwordController.text,
        );
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final onboardingState = ref.watch(onboardingControllerProvider);
    final colors = context.groomColors;

    return ResponsiveFrame(
      child: Scaffold(
        appBar: AppTopBar(
          title: 'Create Account',
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/welcome');
              }
            },
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Form(
              key: _formKey,
              autovalidateMode: _autovalidateMode,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Join GroomGo',
                    style: context.textTheme.headlineLarge,
                  ),
                  const SizedBox(height: AppSpacing.xs + 2),
                  Text(
                    'Create your local profile to save salons and book faster.',
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  AppTextField(
                    label: 'Full Name',
                    hint: 'Arjun Kumar',
                    controller: _nameController,
                    prefixIcon: Icons.person_outline_rounded,
                    textInputAction: TextInputAction.next,
                    validator: FormValidators.fullName,
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  AppTextField(
                    label: 'Email address',
                    hint: 'you@example.com',
                    controller: _emailController,
                    prefixIcon: Icons.mail_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: FormValidators.email,
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  AppTextField(
                    label: 'Mobile number',
                    hint: '9876543210',
                    controller: _phoneController,
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    validator: FormValidators.phone,
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  AppTextField(
                    label: 'Password',
                    hint: 'Min 8 chars, letter & number',
                    controller: _passwordController,
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: true,
                    textInputAction: TextInputAction.next,
                    validator: FormValidators.registerPassword,
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  AppTextField(
                    label: 'Confirm password',
                    hint: 'Re-enter your password',
                    controller: _confirmController,
                    prefixIcon: Icons.verified_user_outlined,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    validator: (value) => FormValidators.confirmPassword(
                      value,
                      _passwordController.text,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Terms checkbox
                  InkWell(
                    borderRadius: AppRadii.button,
                    onTap: () => setState(() {
                      _acceptedTerms = !_acceptedTerms;
                      if (_acceptedTerms) _showTermsError = false;
                    }),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xs,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Checkbox(
                            value: _acceptedTerms,
                            onChanged: (value) => setState(() {
                              _acceptedTerms = value ?? false;
                              if (_acceptedTerms) _showTermsError = false;
                            }),
                          ),
                          Expanded(
                            child: Text(
                              'I agree to GroomGo Terms of Service and Privacy Policy.',
                              style: context.textTheme.bodySmall?.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_showTermsError)
                    Padding(
                      padding: const EdgeInsets.only(
                        left: AppSpacing.md,
                        bottom: AppSpacing.xs,
                      ),
                      child: Text(
                        'Please accept the terms to continue',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colors.error,
                        ),
                      ),
                    ),

                  const SizedBox(height: AppSpacing.lg),

                  AppButton(
                    label: onboardingState.isSubmitting
                        ? 'Creating account...'
                        : 'Create Account',
                    isFullWidth: true,
                    size: AppButtonSize.large,
                    isLoading: onboardingState.isSubmitting,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Already have an account?',
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.pushReplacement('/login'),
                        child: const Text('Sign in'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
