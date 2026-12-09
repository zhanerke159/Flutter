import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import 'user.dart';
import 'users_model.dart';
import 'widgets/labeled_field.dart';
import 'widgets/save_button.dart';

class NewUserScreen extends StatefulWidget {
  const NewUserScreen({super.key});

  @override
  State<NewUserScreen> createState() => _NewUserScreenState();
}

class _NewUserScreenState extends State<NewUserScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final model = context.read<UsersModel>();

    if (model.saving) return;

    if (_formKey.currentState?.validate() != true) return;
    final draft = User(
      id: 0,
      name: _nameController.text.trim(),
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      phone: '',
      website: null,
      address: const Address(
        street: '',
        suite: '',
        city: '',
        zipcode: '',
        geo: Geo(lat: 0, lng: 0),
      ),
      company: (name: '', catchPhrase: ''),
    );

    try {
      await model.createUser(draft);

      if (!mounted) return;

      Navigator.pop(context);
    } on ApiException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_getErrorMessage(e))));
    }
  }

  String _getErrorMessage(ApiException error) {
    return switch (error) {
      NoConnectionException() => 'No internet connection.',
      ServerException(:final status) => 'Server error: $status.',
      NotFoundException() => 'User not found.',
      UnauthorizedException() => 'You are not authorized.',
      BadResponseException() => 'Invalid server response.',
    };
  }

  String? _required(String? value, String message) =>
      (value == null || value.trim().isEmpty) ? message : null;

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Enter your email';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<UsersModel>().saving;

    return Scaffold(
      appBar: AppBar(title: const Text('New User'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              LabeledField(
                controller: _nameController,
                label: 'Name',
                validator: (v) => _required(v, 'Enter your name'),
              ),
              const SizedBox(height: 16),
              LabeledField(
                controller: _usernameController,
                label: 'Username',
                validator: (v) => _required(v, 'Enter your username'),
              ),
              const SizedBox(height: 16),
              LabeledField(
                controller: _emailController,
                label: 'Email',
                keyboardType: TextInputType.emailAddress,
                validator: _validateEmail,
              ),
              const SizedBox(height: 24),
              SaveButton(saving: saving, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
