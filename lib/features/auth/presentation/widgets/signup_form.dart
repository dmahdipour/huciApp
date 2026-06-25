import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/auth_button.dart';

class SignupForm extends StatefulWidget {
  final VoidCallback? onSignupSuccess;

  const SignupForm({super.key, this.onSignupSuccess});

  @override
  State<SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<SignupForm> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _referralController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _referralController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.green,
            ),
          );
          // Clear all fields after successful signup
          _usernameController.clear();
          _emailController.clear();
          _passwordController.clear();
          _referralController.clear();
          widget.onSignupSuccess?.call();
        } else if (state is AuthFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error), backgroundColor: Colors.red),
          );
        }
      },
      child: Column(
        children: [
          CustomTextField(
            hintText: 'Username',
            icon: Icons.person_outline,
            controller: _usernameController,
          ),
          CustomTextField(
            hintText: 'Email',
            icon: Icons.email_outlined,
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
          ),
          CustomTextField(
            hintText: 'Password',
            icon: Icons.lock_outline,
            controller: _passwordController,
            isPassword: true,
          ),
          CustomTextField(
            hintText: 'Referral Code (Optional)',
            icon: Icons.card_giftcard_outlined,
            controller: _referralController,
          ),
          const SizedBox(height: 10),
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              return AuthButton(
                text: 'Sign Up',
                isLoading: state is AuthLoading,
                onPressed: () {
                  // Validation
                  if (_usernameController.text.isEmpty ||
                      _emailController.text.isEmpty ||
                      _passwordController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Username, email, and password are required',
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  if (!_emailController.text.contains('@')) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please enter a valid email address'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  // Dispatch event to BLoC
                  context.read<AuthBloc>().add(
                    SignupRequested(
                      username: _usernameController.text,
                      email: _emailController.text,
                      password: _passwordController.text,
                      referralCode:
                          _referralController.text.isNotEmpty
                              ? _referralController.text
                              : null,
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
