import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';

import 'auth_service.dart';

class SignupPage extends StatefulWidget {

  const SignupPage({super.key});

  @override

  State<SignupPage> createState() => _SignupPageState();

}

class _SignupPageState extends State<SignupPage> {

  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();

  final _emailController = TextEditingController();

  final _passwordController = TextEditingController();

  bool isLoading = false;

  Future<void> _signup() async {

    if (!_formKey.currentState!.validate()) return;

    setState(() {

      isLoading = true;

    });

    final error = await AuthService.signup(

      _usernameController.text.trim(),

      _emailController.text.trim(),

      _passwordController.text,

    );

    if (!mounted) return;

    setState(() {

      isLoading = false;

    });

    if (error != null) {

      ScaffoldMessenger.of(context).showSnackBar(

        SnackBar(content: Text(error)),

      );

      return;

    }

    context.go('/home');

  }

  @override

  void dispose() {

    _usernameController.dispose();

    _emailController.dispose();

    _passwordController.dispose();

    super.dispose();

  }

  @override

  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: const Text('Create Account'),

      ),

      body: Center(

        child: SingleChildScrollView(

          padding: const EdgeInsets.all(24),

          child: Form(

            key: _formKey,

            child: Column(

              children: [

                TextFormField(

                  controller: _usernameController,

                  decoration: const InputDecoration(

                    labelText: 'Username',

                    border: OutlineInputBorder(),

                  ),

                  validator: (value) {

                    if (value == null || value.trim().isEmpty) {

                      return 'Enter your username';

                    }

                    return null;

                  },

                ),

                const SizedBox(height: 16),

                TextFormField(

                  controller: _emailController,

                  keyboardType: TextInputType.emailAddress,

                  decoration: const InputDecoration(

                    labelText: 'Email',

                    border: OutlineInputBorder(),

                  ),

                  validator: (value) {

                    if (value == null || !value.contains('@')) {

                      return 'Enter a valid email';

                    }

                    return null;

                  },

                ),

                const SizedBox(height: 16),

                TextFormField(

                  controller: _passwordController,

                  obscureText: true,

                  decoration: const InputDecoration(

                    labelText: 'Password',

                    border: OutlineInputBorder(),

                  ),

                  validator: (value) {

                    if (value == null || value.length < 6) {

                      return 'Password must be at least 6 characters';

                    }

                    return null;

                  },

                ),

                const SizedBox(height: 24),

                SizedBox(

                  width: double.infinity,

                  child: ElevatedButton(

                    onPressed: isLoading ? null : _signup,

                    child: isLoading

                        ? const CircularProgressIndicator()

                        : const Text('Sign Up'),

                  ),

                ),

                TextButton(

                  onPressed: () => context.go('/login'),

                  child: const Text('Already have an account? Login'),

                ),

              ],

            ),

          ),

        ),

      ),

    );

  }

}