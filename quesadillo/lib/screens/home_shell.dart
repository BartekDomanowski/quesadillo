import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quesadillo/features/auth/auth_cubit.dart';
import 'package:quesadillo/features/progress/domain/progress_cubit.dart';
import 'package:quesadillo/screens/home_screen.dart';
import 'package:quesadillo/screens/path_screen.dart';
import 'package:quesadillo/screens/profile_screen.dart';
import 'package:quesadillo/screens/review_screen.dart';

class const HomeShell({super.key, final int initialIndex = 0})
    extends StatefulWidget {
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState() extends State<HomeShell> {
  late int _index = widget.initialIndex;

  static const _tabRoutes = ['/home', '/path', '/review', '/profile'];

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthCubit>().state;
    if (auth is AuthStateSignedIn) {
      context.read<ProgressCubit>().load(auth.userId);
    }
  }

  @override
  void didUpdateWidget(HomeShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIndex != widget.initialIndex) {
      _index = widget.initialIndex;
    }
  }

  void _onDestinationSelected(int index) {
    if (index != _index) {
      context.go(_tabRoutes[index]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          HomeScreen(),
          PathScreen(),
          ReviewScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _onDestinationSelected,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: 'Start',
            ),
            NavigationDestination(icon: Icon(Icons.route), label: 'Ścieżka'),
            NavigationDestination(icon: Icon(Icons.replay), label: 'Powtórka'),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
