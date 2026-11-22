import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Gemeinsame Bottom-Navigation für die fünf Hauptbereiche aus
/// MASTER_SPEC.md Abschnitt 21 (Heute, Lebenskompass, Meine Wege,
/// Entwicklung, Profil). Der Coach hat bewusst keinen eigenen Tab.
///
/// Tab-Label "Wege" statt "Meine Wege": Der volle Titel wurde bei der
/// gewählten Icon-Größe abgeschnitten (Nutzerfeedback).
///
/// Jeder der fünf Screens bindet dieses Widget selbst über
/// `Scaffold(bottomNavigationBar: ...)` ein — keine Shell-Route, kein
/// zusätzlicher Router-Zustand. Tab-Wechsel nutzt `context.go`, ersetzt
/// also die aktuelle Route statt sie zu stapeln.
class MainBottomNavigation extends StatelessWidget {
  const MainBottomNavigation({super.key, required this.currentIndex});

  final int currentIndex;

  static const _destinations = [
    '/today',
    '/life-compass',
    '/paths',
    '/development',
    '/profile',
  ];

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      type: BottomNavigationBarType.fixed,
      onTap: (index) {
        if (index != currentIndex) context.go(_destinations[index]);
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.today_outlined),
          label: 'Heute',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.explore_outlined),
          label: 'Kompass',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.alt_route_outlined),
          label: 'Wege',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.self_improvement_outlined),
          label: 'Entwicklung',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          label: 'Profil',
        ),
      ],
    );
  }
}
