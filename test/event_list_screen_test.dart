import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:veria/features/events/presentation/event_list_screen.dart';
import 'package:veria/features/events/presentation/featured_event_carousel.dart';

void main() {
  testWidgets('EventListScreen renders mobile view with search and auto carousel',
      (tester) async {
    tester.view.physicalSize = const Size(500, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: EventListScreen(),
        ),
      ),
    );

    await tester.pump();
    expect(find.byType(EventListScreen), findsOneWidget);

    // Fast forward shimmer timer
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();

    // Expect search bar, newest auto-sliding carousel, and SPOTLIGHT section
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(FeaturedEventCarousel), findsOneWidget);
    expect(find.text('SPOTLIGHT'), findsOneWidget);
  });
}
