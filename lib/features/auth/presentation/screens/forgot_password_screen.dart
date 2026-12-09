import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:codebase_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:codebase_app/features/auth/presentation/cubit/auth_state.dart';
import 'package:codebase_app/domain/repositories/repositories.dart';
import 'package:codebase_app/injection_container.dart';
import 'package:codebase_app/core/theme/resources.dart';
import 'package:codebase_app/core/widgets/widget.dart';
import 'package:codebase_app/gen/i18n/generated_locales/l10n.dart';
import 'package:codebase_app/ui/screen/auth/confirm_pin_screen.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthCubit>(
      create: (_) => AuthCubit(repository: getIt.get<AuthRepository>()),
      child: const _ForgotPasswordBody(),
    );
  }
}

class _ForgotPasswordBody extends StatefulWidget {
  const _ForgotPasswordBody();

  @override
  State<_ForgotPasswordBody> createState() => _ForgotPasswordBodyState();
}

class _ForgotPasswordBodyState extends State<_ForgotPasswordBody> {
  final TextEditingController _emailController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _sendCode() {
    if (!_formKey.currentState!.validate()) return;
    final email = _emailController.text.trim();
    BlocProvider.of<AuthCubit>(context).resendPin(email: email);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthPinResent || state is AuthInitial) {
          final email = _emailController.text.trim();
          if (state is AuthPinResent) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ConfirmPinScreen(email: email, phone: ''),
              ),
            );
          }
        } else if (state is AuthFailure) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: BaseScreen(
        stateWidget: CustomBlocResult<AuthCubit, AuthState>(
          loadingState: (state) => state is AuthLoading,
          size: AppDimens.size_32,
          loadingType: LoadingType.threeArchedCircle,
          message: AppLocalizations.current.loading,
          backgroundColor: Colors.black.withValues(alpha: 0.4),
          indicatorColor: AppColors.baseColor,
        ),
        messageNotify: const SizedBox.shrink(),
        hideAppBar: true,
        body: Container(
          decoration: BoxDecoration(color: AppColors.white),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: AppDimens.size_24),
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _buildHeader(),
                    SizedBox(height: AppDimens.size_32),
                    _buildForm(),
                    SizedBox(height: AppDimens.size_24),
                    _buildSendButton(),
                    SizedBox(height: AppDimens.size_24),
                    _buildBackToLogin(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: AppDimens.size_80,
          height: AppDimens.size_80,
          decoration: BoxDecoration(
            color: AppColors.baseColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.lock_reset,
            size: AppDimens.size_40,
            color: AppColors.baseColor,
          ),
        ),
        SizedBox(height: AppDimens.size_24),
        BaseTextLabel(
          AppLocalizations.current.forgotPassword,
          fontSize: AppDimens.size_24,
          fontWeight: FontWeight.w700,
          color: AppColors.textDark,
        ),
        SizedBox(height: AppDimens.size_12),
        // Optional helper text
      ],
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseTextInput(
            textController: _emailController,
            hintText: 'email@example.com',
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icon(
              Icons.email_outlined,
              color: AppColors.textMediumGrey,
            ),
            validator: (value) {
              final v = (value).trim();
              if (v.isEmpty) return AppLocalizations.current.plsInputEmail;
              final emailRegex = RegExp(r'^\S+@\S+\.\S+$');
              if (!emailRegex.hasMatch(v)) {
                return AppLocalizations.current.emailInvalid;
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSendButton() {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.baseColor,
        foregroundColor: AppColors.white,
        padding: EdgeInsets.symmetric(vertical: AppDimens.size_16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.size_16),
        ),
      ),
      onPressed: _sendCode,
      child: BaseTextLabel(
        AppLocalizations.current.resend,
        fontSize: AppDimens.size_16,
        fontWeight: FontWeight.w600,
        color: AppColors.white,
      ),
    );
  }

  Widget _buildBackToLogin() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        BaseTextLabel(
          AppLocalizations.current.back,
          fontSize: AppDimens.size_14,
          fontWeight: FontWeight.w500,
          color: AppColors.textMediumGrey,
        ),
        SizedBox(width: AppDimens.size_4),
        InkWell(
          onTap: () {
            Navigator.popUntil(context, (route) => route.isFirst);
          },
          child: BaseTextLabel(
            AppLocalizations.current.login,
            fontSize: AppDimens.size_14,
            fontWeight: FontWeight.w600,
            color: AppColors.baseColor,
          ),
        ),
      ],
    );
  }
}
