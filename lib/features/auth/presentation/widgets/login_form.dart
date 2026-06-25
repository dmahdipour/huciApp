import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/auth_button.dart';
import '../../../home/presentation/pages/home_screen.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _usernameEmailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameEmailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // BlocListener handles the UI side-effects (Snackbars, Navigation)
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          );
        } else if (state is AuthFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error), backgroundColor: Colors.red),
          );
        }
      },
      child: Column(
        children: [
          CustomTextField(
            hintText: 'Username or Email',
            icon: Icons.person_outline,
            controller: _usernameEmailController,
          ),
          CustomTextField(
            hintText: 'Password',
            icon: Icons.lock_outline,
            controller: _passwordController,
            isPassword: true,
          ),
          const SizedBox(height: 10),

          // BlocBuilder rebuilds the button when loading state changes
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              return AuthButton(
                text: 'Login',
                isLoading: state is AuthLoading,
                onPressed: () {
                  // Dispatch the event to the BLoC
                  context.read<AuthBloc>().add(
                    LoginRequested(
                      usernameOrEmail: _usernameEmailController.text,
                      password: _passwordController.text,
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
