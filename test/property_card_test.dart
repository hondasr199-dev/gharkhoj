import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gharkhoj/core/widgets/property_card.dart';
import 'package:gharkhoj/features/property/domain/property.dart';

void main() {
  testWidgets('sale card shows price, badge and title', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 340,
              child: PropertyCard(property: _saleProperty(), onTap: () {}),
            ),
          ),
        ),
      ),
      ),
    );

    expect(find.text('₹1.85 Cr'), findsOneWidget);
    expect(find.text('For Sale'), findsOneWidget);
    expect(find.textContaining('3 BHK'), findsWidgets);
    expect(find.text('Bodakdev, Ahmedabad'), findsOneWidget);
  });

  testWidgets('rent card shows /mo price, deposit and badge', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 340,
              child: PropertyCard(property: _rentProperty(), onTap: () {}),
            ),
          ),
        ),
      ),
      ),
    );

    expect(find.text('₹45,000/mo'), findsOneWidget);
    expect(find.text('To Rent'), findsOneWidget);
    expect(find.textContaining('Deposit 3 mo'), findsOneWidget);
  });
}

Property _saleProperty() => Property(
      id: 'p1',
      purpose: Purpose.sale,
      type: PropertyType.apartment,
      status: ListingStatus.active,
      title: '3 BHK Apartment · 1,650 sq ft carpet',
      description: 'Test property',
      price: 18500000,
      postedAt: DateTime(2026, 12, 1),
      bedrooms: 3,
      bathrooms: 2,
      parking: 1,
      yearBuilt: 1998,
      locality: 'Bodakdev',
    );

Property _rentProperty() => Property(
      id: 'p3',
      purpose: Purpose.rent,
      type: PropertyType.apartment,
      status: ListingStatus.active,
      title: '3 BHK Apartment · Semi-furnished',
      description: 'Test property',
      price: 45000,
      postedAt: DateTime(2026, 12, 1),
      depositMonths: 3,
      maintenance: 2500,
      bedrooms: 3,
      bathrooms: 2,
      locality: 'Thaltej',
    );
