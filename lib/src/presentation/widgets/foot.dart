import 'package:flutter/material.dart';
import 'package:mtest/src/presentation/screens/booking_list_page.dart';

class FooterBookingCard extends StatelessWidget {
  const FooterBookingCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: const BoxDecoration(
          color: kChipGrey,
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: const <Widget>[
                  Icon(Icons.event, color: Colors.deepOrange, size: 18),
                  SizedBox(width: 6),
                  Text('31/01/2024'),
                  Spacer(),
                  Icon(
                    Icons.people_alt_rounded,
                    color: Colors.deepOrange,
                    size: 18,
                  ),
                  SizedBox(width: 6),
                  Text('Jithesh'),
                ],
              ),
            ),
            const Divider(height: 1, color: kDivider),
            InkWell(
              onTap: () {},
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: const <Widget>[
                    Text(
                      'View Booking details',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Spacer(),
                    Icon(Icons.chevron_right_rounded, color: kGreen),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}