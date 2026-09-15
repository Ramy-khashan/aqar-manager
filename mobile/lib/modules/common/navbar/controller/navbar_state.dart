part of 'navbar_bloc.dart';

class NavbarState extends Equatable {
  const NavbarState({
    required this.index,
    required this.offline,
    required this.orgName,
    required this.isOwner,
    required this.canViewStatistics,
    required this.unread,
  });

  factory NavbarState.initial() => const NavbarState(
        index: 0,
        offline: false,
        orgName: '',
        isOwner: false,
        canViewStatistics: false,
        unread: 0,
      );

  final int index;
  final bool offline;
  final String orgName;
  final bool isOwner;
  final bool canViewStatistics;
  final int unread;

  NavbarState copyWith({
    int? index,
    bool? offline,
    String? orgName,
    bool? isOwner,
    bool? canViewStatistics,
    int? unread,
  }) {
    return NavbarState(
      index: index ?? this.index,
      offline: offline ?? this.offline,
      orgName: orgName ?? this.orgName,
      isOwner: isOwner ?? this.isOwner,
      canViewStatistics: canViewStatistics ?? this.canViewStatistics,
      unread: unread ?? this.unread,
    );
  }

  @override
  List<Object?> get props =>
      [index, offline, orgName, isOwner, canViewStatistics, unread];
}
