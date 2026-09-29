part of 'navbar_bloc.dart';

class NavbarState extends Equatable {
  const NavbarState({
    required this.index,
    required this.offline,
    required this.orgName,
    required this.isOwner,
    required this.isClient,
    required this.canViewTeam,
    required this.canViewStatistics,
    required this.canInvite,
    required this.unread,
    required this.pendingSync,
    required this.writesBlocked,
  });

  factory NavbarState.initial() => const NavbarState(
        index: 0,
        offline: false,
        orgName: '',
        isOwner: false,
        isClient: false,
        canViewTeam: false,
        canViewStatistics: false,
        canInvite: false,
        unread: 0,
        pendingSync: 0,
        writesBlocked: false,
      );

  final int index;
  final bool offline;
  final String orgName;
  final bool isOwner;
  final bool isClient;
  final bool canViewTeam;
  final bool canViewStatistics;
  final bool canInvite;
  final int unread;
  final int pendingSync;
  final bool writesBlocked;

  NavbarState copyWith({
    int? index,
    bool? offline,
    String? orgName,
    bool? isOwner,
    bool? isClient,
    bool? canViewTeam,
    bool? canViewStatistics,
    bool? canInvite,
    int? unread,
    int? pendingSync,
    bool? writesBlocked,
  }) {
    return NavbarState(
      index: index ?? this.index,
      offline: offline ?? this.offline,
      orgName: orgName ?? this.orgName,
      isOwner: isOwner ?? this.isOwner,
      isClient: isClient ?? this.isClient,
      canViewTeam: canViewTeam ?? this.canViewTeam,
      canViewStatistics: canViewStatistics ?? this.canViewStatistics,
      canInvite: canInvite ?? this.canInvite,
      unread: unread ?? this.unread,
      pendingSync: pendingSync ?? this.pendingSync,
      writesBlocked: writesBlocked ?? this.writesBlocked,
    );
  }

  @override
  List<Object?> get props => [
        index,
        offline,
        orgName,
        isOwner,
        isClient,
        canViewTeam,
        canViewStatistics,
        canInvite,
        unread,
        pendingSync,
        writesBlocked,
      ];
}
