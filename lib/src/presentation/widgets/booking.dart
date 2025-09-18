import 'package:flutter/material.dart';
import 'package:mtest/src/presentation/screens/booking_list_page.dart';

class BookingCard extends StatelessWidget {
  const BookingCard({super.key, 
    required this.index,
    required this.name,
    required this.treatment,
    required this.date,
    required this.executive,
    required this.selected,
    required this.onTap,
    this.showRegisterSpacer = false,
  });

  final int index;
  final String name;
  final String treatment;
  final String date;
  final String executive;
  final bool selected;
  final VoidCallback onTap;
  final bool showRegisterSpacer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: Border.all(
              color: selected ? kGreen : Colors.transparent,
              width: 1.2,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                // ignore: deprecated_member_use
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '$index.',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            name,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 18,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            treatment,
                            style: TextStyle(color: Colors.black87),
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 10),
                          Row(
                            children: <Widget>[
                              Icon(
                                Icons.event,
                                color: Colors.deepOrange,
                                size: 18,
                              ),
                              SizedBox(width: 6),
                              Builder(
                                builder: (context) {
                                  return Text(formatDate(date));
                                },
                              ),
                              SizedBox(width: 16),
                              Icon(
                                Icons.people_alt_rounded,
                                color: Colors.deepOrange,
                                size: 18,
                              ),
                              SizedBox(width: 6),
                              Text(executive),
                            ],
                          ),
                        ],
                      ),
                    ),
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
              if (showRegisterSpacer) const SizedBox(height: 70),
            ],
          ),
        ),
      ),
    );
  }
}
