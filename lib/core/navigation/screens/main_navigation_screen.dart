import 'package:egypto/core/navigation/cubit/floating_bottom_nav_bar_cubit.dart';
import 'package:egypto/core/navigation/floating_bottom_nav_bar.dart';
import 'package:egypto/core/widgets/egypto_loading.dart';
import 'package:egypto/features/admin/presentation/screens/admin_home_screen.dart';
import 'package:egypto/features/bookings/presentation/screens/guest_bookings_screen.dart';
import 'package:egypto/features/home/presentaion/home_screen.dart';
import 'package:egypto/features/messages/screens/messages_screen.dart';
import 'package:egypto/features/my_account/screens/my_account_screen.dart';
import 'package:egypto/features/my_account/data/models/user_profile_model.dart';
import 'package:egypto/features/host_properties/screens/add_property_screen.dart';
import 'package:egypto/features/host_properties/screens/host_properties_screen.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  UserProfileModel? _profile;
  bool _roleResolved = false;

  void _onProfileChanged(UserProfileModel? profile) {
    if (!mounted) return;
    final changed =
        !_roleResolved ||
        _profile?.id != profile?.id ||
        _profile?.isHost != profile?.isHost ||
        _profile?.isAdmin != profile?.isAdmin ||
        _profile?.identityVerificationStatus !=
            profile?.identityVerificationStatus;
    if (!changed) return;
    setState(() {
      _profile = profile;
      _roleResolved = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          FloatingBottomNavBarCubit(initialIndex: widget.initialIndex),
      child: BlocBuilder<FloatingBottomNavBarCubit, int>(
        builder: (context, currentIndex) {
          if (_profile?.isAdmin == true) {
            return AdminHomeScreen(
              profile: _profile!,
              onProfileChanged: _onProfileChanged,
            );
          }
          final isHost = _profile?.isHost == true;
          final screens = <Widget>[
            HomeScreen(profile: _profile, onProfileChanged: _onProfileChanged),
            const MessagesScreen(),
            if (isHost) ...[
              MyAccountScreen(
                isActive: currentIndex == 2 || !_roleResolved,
                onProfileChanged: _onProfileChanged,
              ),
              AddPropertyScreen(
                profile: _profile!,
                onSubmitted: () {
                  context.read<FloatingBottomNavBarCubit>().changeindex(2);
                  Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => const HostPropertiesScreen(),
                    ),
                  );
                },
              ),
            ] else ...[
              GuestBookingsScreen(
                profile: _profile,
                onProfileChanged: _onProfileChanged,
              ),
              MyAccountScreen(
                isActive: currentIndex == 3 || !_roleResolved,
                onProfileChanged: _onProfileChanged,
              ),
            ],
          ];

          final safeIndex = currentIndex < screens.length
              ? currentIndex
              : (isHost ? 2 : 3);

          return EgyptoLoadingOverlay(
            isLoading: !_roleResolved,
            child: Scaffold(
              body: Stack(
                children: [
                  IndexedStack(index: safeIndex, children: screens),
                  if (_roleResolved)
                    Positioned(
                      left: 20.w,
                      right: 20.w,
                      bottom: MediaQuery.paddingOf(context).bottom + 16.h,
                      child: FloatingBottomNavBar(
                        currentIndex: safeIndex,
                        onItemSelected: (index) {
                          context.read<FloatingBottomNavBarCubit>().changeindex(
                            index,
                          );
                        },
                        items: [
                          FloatingBottomNavItem(
                            icon: SvgPicture.asset('assets/svgs/house.svg'),
                            label: S.of(context).home,
                          ),
                          FloatingBottomNavItem(
                            icon: SvgPicture.asset('assets/svgs/messages.svg'),
                            label: S.of(context).messages,
                          ),
                          if (isHost) ...[
                            FloatingBottomNavItem(
                              icon: SvgPicture.asset('assets/svgs/home.svg'),
                              label: S.of(context).MyAccount,
                            ),
                            FloatingBottomNavItem(
                              icon: const Icon(Icons.add_home_rounded),
                              label: S.of(context).addPropertyTitle,
                            ),
                          ] else ...[
                            FloatingBottomNavItem(
                              icon: const Icon(Icons.bookmark_border_rounded),
                              label: S.of(context).guestBookingsTitle,
                            ),
                            FloatingBottomNavItem(
                              icon: SvgPicture.asset('assets/svgs/home.svg'),
                              label: S.of(context).MyAccount,
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
