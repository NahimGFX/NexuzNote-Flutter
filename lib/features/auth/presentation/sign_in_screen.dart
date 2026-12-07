import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'session_view_model.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, required this.createAccount});

  final bool createAccount;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SessionViewModel>();

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: ListView(
            padding: const EdgeInsets.all(28),
            shrinkWrap: true,
            children: [
              const Icon(
                Icons.shopping_basket_outlined,
                size: 58,
                color: Color(0xff39745a),
              ),
              const SizedBox(height: 20),
              Text(
                'NexusNote',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                widget.createAccount
                    ? 'Crea tu cuenta para organizar compras'
                    : 'Tus compras, organizadas en un solo lugar',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Form(
                key: form,
                child: Column(
                  children: [
                    TextFormField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (value) => value != null && value.contains('@')
                          ? null
                          : 'Ingresa un correo válido',
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: password,
                      obscureText: true,
                      autofillHints: const [AutofillHints.password],
                      decoration: const InputDecoration(
                        labelText: 'Contraseña',
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                      validator: (value) => value != null && value.length >= 6
                          ? null
                          : 'Usa al menos 6 caracteres',
                    ),
                    if (vm.error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          vm.error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: vm.busy
                            ? null
                            : () async {
                                if (form.currentState!.validate()) {
                                  final ok = await context
                                      .read<SessionViewModel>()
                                      .authenticate(
                                        email.text.trim(),
                                        password.text,
                                        create: widget.createAccount,
                                      );

                                  if (ok && context.mounted) {
                                    context.go('/');
                                  }
                                }
                              },
                        child: vm.busy
                            ? const CircularProgressIndicator()
                            : Text(
                                widget.createAccount
                                    ? 'Crear cuenta'
                                    : 'Iniciar sesión',
                              ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go(
                        widget.createAccount ? '/login' : '/signup',
                      ),
                      child: Text(
                        widget.createAccount
                            ? 'Ya tengo una cuenta'
                            : 'Crear cuenta',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
