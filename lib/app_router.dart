import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:animations/animations.dart';
import 'user_app/booking/booking_screen.dart';
import 'user_app/queue/queue_screen.dart';
import 'user_app/appointments/appointments_screen.dart';
import 'user_app/search/search_screen.dart';
import 'admin_app/dashboard/admin_dashboard_screen.dart';
import 'admin_app/appointments/admin_appointments_screen.dart';
import 'core/widgets/bottom_nav_scaffold.dart';

final router = GoRouter(
  initialLocation: '/booking',
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        return BottomNavScaffold(child: child);
      },
      routes: [
        GoRoute(
          path: '/booking',
          pageBuilder: (context, state) => CustomTransitionPage(
            key: state.pageKey,
            child: const BookingScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeThroughTransition(
                animation: animation,
                secondaryAnimation: secondaryAnimation,
                child: child,
              );
            },
          ),
        ),
        GoRoute(
          path: '/queue',
          pageBuilder: (context, state) => CustomTransitionPage(
            key: state.pageKey,
            child: const QueueScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeThroughTransition(
                animation: animation,
                secondaryAnimation: secondaryAnimation,
                child: child,
              );
            },
          ),
        ),
        GoRoute(
          path: '/appointments',
          pageBuilder: (context, state) => CustomTransitionPage(
            key: state.pageKey,
            child: const AppointmentsScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeThroughTransition(
                animation: animation,
                secondaryAnimation: secondaryAnimation,
                child: child,
              );
            },
          ),
        ),
        GoRoute(
          path: '/search',
          pageBuilder: (context, state) => CustomTransitionPage(
            key: state.pageKey,
            child: const SearchScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeThroughTransition(
                animation: animation,
                secondaryAnimation: secondaryAnimation,
                child: child,
              );
            },
          ),
        ),
      ],
    ),
    GoRoute(
      path: '/admin',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const AdminDashboardScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SharedAxisTransition(
            animation: animation,
            secondaryAnimation: secondaryAnimation,
            transitionType: SharedAxisTransitionType.horizontal,
            child: child,
          );
        },
      ),
      routes: [
        GoRoute(
          path: 'appointments',
          builder: (context, state) => const AdminAppointmentsScreen(),
        ),
      ],
    ),
  ],
);
