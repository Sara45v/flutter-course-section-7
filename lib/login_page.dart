import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';

import 'auth_service.dart';

class LoginPage extends StatefulWidget {

  const LoginPage({super.key});

  @override

  State<LoginPage> createState() => _LoginPageState();

}

class _LoginPageState extends State<LoginPage> {

  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();

  final _passwordController = TextEditingController();

  bool isLoading = false;

  Future<void> _login() async {

    if (!_formKey.currentState!.validate()) return;

    setState(() {

      isLoading = true;

    });

    final error = await AuthService.login(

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

    _emailController.dispose();

    _passwordController.dispose();

    super.dispose();

  }

  @override

  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: const Text('Login'),

      ),

      body: Center(

        child: SingleChildScrollView(

          padding: const EdgeInsets.all(24),

          child: Form(

            key: _formKey,

            child: Column(

              children: [

                const Icon(

                  Icons.person,

                  size: 80,

                ),

                const SizedBox(height: 24),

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

                    if (value == null || value.isEmpty) {

                      return 'Enter your password';

                    }

                    return null;

                  },

                ),

                const SizedBox(height: 24),

                SizedBox(

                  width: double.infinity,

                  child: ElevatedButton(

                    onPressed: isLoading ? null : _login,

                    child: isLoading

                        ? const CircularProgressIndicator()

                        : const Text('Login'),

                  ),

                ),

                TextButton(

                  onPressed: () => context.go('/signup'),

                  child: const Text(

                    "Don't have an account? Sign Up",

                  ),

                ),

              ],

            ),

          ),

        ),

      ),

    );

  }

}