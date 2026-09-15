import '../../model/app_models.dart';

class SessionService {
  UserModel? user;
  OrganizationModel? organization;

  bool get isLoggedIn => user != null;
  bool get isOwner =>
      organization?.isOwner == true || organization?.ownerId == user?.id;
  bool get canViewStatistics => isOwner;

  void clear() {
    user = null;
    organization = null;
  }
}
