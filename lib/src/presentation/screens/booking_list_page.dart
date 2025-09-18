import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mtest/src/presentation/widgets/booking.dart';
import 'package:mtest/src/presentation/widgets/chip.dart';
import 'package:mtest/src/presentation/widgets/red.dart';
import 'package:provider/provider.dart';
import 'register_page.dart';
import '../providers/booking_provider.dart';
import '../providers/patients_provider.dart';

const Color kGreen = Color(0xFF0B6B3D);
const Color kChipGrey = Color(0xFFF3F3F3);
const Color kDivider = Color(0xFFE9E9E9);

class BookingListPage extends StatefulWidget {
  const BookingListPage({super.key});

  @override
  State<BookingListPage> createState() => _BookingListPageState();
}

class _BookingListPageState extends State<BookingListPage> {
  final TextEditingController _searchController = TextEditingController();
  final String _searchQuery = '';
  final bool _sortByDateAscending = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PatientsProvider>().fetchPatients();
    });
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    const double threshold = 200;
    if (!_scrollController.hasClients) return;
    final double maxScroll = _scrollController.position.maxScrollExtent;
    final double current = _scrollController.position.pixels;
    if (maxScroll - current <= threshold) {
      context.read<PatientsProvider>().fetchNextPage();
    }
  }

  List<PatientItem> _getFilteredAndSortedPatients(List<PatientItem> patients) {
    List<PatientItem> filtered = patients;

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered =
          patients.where((patient) {
            return patient.treatment.toLowerCase().contains(
              _searchQuery.toLowerCase(),
            );
          }).toList();
    }

    // Sort by date
    filtered.sort((a, b) {
      // Parse dates (assuming format like "31/01/2024")
      try {
        final dateA = DateTime.parse(a.date.split('/').reversed.join('-'));
        final dateB = DateTime.parse(b.date.split('/').reversed.join('-'));

        if (_sortByDateAscending) {
          return dateA.compareTo(dateB);
        } else {
          return dateB.compareTo(dateA);
        }
      } catch (e) {
        // If date parsing fails, sort alphabetically
        return _sortByDateAscending
            ? a.date.compareTo(b.date)
            : b.date.compareTo(a.date);
      }
    });

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            Consumer2<PatientsProvider, BookingProvider>(
              builder: (
                BuildContext context,
                PatientsProvider patients,
                BookingProvider booking,
                Widget? _,
              ) {
                return RefreshIndicator(
                  onRefresh: () => patients.fetchPatients(reset: true),
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: <Widget>[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: _HeaderBar(),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Expanded(
                                child: _SearchField(
                                  controller: _searchController,
                                  onChanged: (value) {},
                                ),
                              ),
                              const SizedBox(width: 12),
                              SizedBox(
                                height: 44,
                                child: FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: kGreen,
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(12),
                                      ),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                    ),
                                  ),
                                  onPressed: () {},
                                  child: const Text(
                                    'Search',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 16)),
                      SliverToBoxAdapter(
                        child: Container(
                          decoration: const BoxDecoration(
                            border: Border(bottom: BorderSide(color: kDivider)),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Expanded(
                                child: const Text(
                                  'Sort by :',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                              const SizedBox(width: 12),
                              SortChip(
                                label:
                                    'Date ${_sortByDateAscending ? '↑' : '↓'}',
                                onTap: () {},
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 12)),
                      if (patients.isLoading)
                        const SliverToBoxAdapter(
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: CircularProgressIndicator(),
                            ),
                          ),
                        )
                      else if (patients.patients.isEmpty)
                        const SliverToBoxAdapter(
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: Text('No patients'),
                            ),
                          ),
                        )
                      else
                        ...() {
                          final filteredPatients =
                              _getFilteredAndSortedPatients(patients.patients);
                          if (filteredPatients.isEmpty &&
                              _searchQuery.isNotEmpty) {
                            return <Widget>[
                              const SliverToBoxAdapter(
                                child: Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(24),
                                    child: Text(
                                      'No treatments found matching your search',
                                    ),
                                  ),
                                ),
                              ),
                            ];
                          }
                          return <Widget>[
                            SliverList(
                              delegate: SliverChildBuilderDelegate((
                                BuildContext context,
                                int i,
                              ) {
                                final PatientItem patient = filteredPatients[i];
                                return BookingCard(
                                  index: i + 1,
                                  name: patient.name,
                                  treatment: patient.treatment,
                                  date: patient.date,
                                  executive: patient.executive,
                                  selected: booking.selectedIndex == i + 1,
                                  onTap: () {},
                                  showRegisterSpacer: false,
                                );
                              }, childCount: filteredPatients.length),
                            ),
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                child: Center(
                                  child:
                                      patients.isLoadingMore
                                          ? const SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.5,
                                            ),
                                          )
                                          : (!patients.hasMore
                                              ? const SizedBox(height: 8)
                                              : const SizedBox.shrink()),
                                ),
                              ),
                            ),
                          ];
                        }(),
                    ],
                  ),
                );
              },
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 24,
              child: SizedBox(
                height: 56,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: kGreen,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (BuildContext context) => const RegisterPage(),
                      ),
                    );
                  },
                  child: const Text(
                    'Register Now',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String formatDate(String isoDate) {
  final DateTime parsedDate = DateTime.parse(isoDate);
  return DateFormat('dd MMM yyyy, hh:mm a').format(parsedDate);
}

class _HeaderBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back),
        ),
        Stack(
          children: <Widget>[
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.notifications_none_rounded),
            ),
            const Positioned(right: 12, top: 12, child: RedDot()),
          ],
        ),
      ],
    );
  }
}



class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: kChipGrey,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: <Widget>[
          const Icon(Icons.search, color: Colors.black45),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              decoration: const InputDecoration(
                hintText: 'Search for treatments',
                hintStyle: TextStyle(color: Colors.black45),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}





