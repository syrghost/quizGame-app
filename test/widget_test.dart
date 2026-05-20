import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:devquiz/main.dart';

void main() {
  testWidgets('DevQuiz app démarre correctement', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: DevQuizApp(),
      ),
    );

    // Vérifie que l'écran d'accueil s'affiche
    expect(find.text('Accueil'), findsWidgets);
  });
}
