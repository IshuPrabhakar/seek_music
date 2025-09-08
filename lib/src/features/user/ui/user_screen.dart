import 'package:flutter/material.dart';

class UserScreen extends StatelessWidget {
  const UserScreen({
    super.key,
    required this.userId,
    required this.userName,
  });

  final String userId;
  final String userName;

  static const routeName = '/user';

  /// Returns a route path for the user screen.
  /// Useful when navigating from one screen to another.
  static String routePath({
    required String userId,
    required String userName,
  }) =>
      '$routeName/$userId/$userName';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Profile'),
      ),
      body: Center(
        child: Text('Hello $userName!, your user id is $userId'),
      ),
    );
  }
}
