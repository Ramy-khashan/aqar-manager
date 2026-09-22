import 'package:flutter_test/flutter_test.dart';
import 'package:aqar_manager/core/utils/constants/app_enums.dart';
import 'package:aqar_manager/core/model/app_models.dart';

void main() {
  test('RequestStatus exposes async states', () {
    expect(RequestStatus.values, containsAll([
      RequestStatus.init,
      RequestStatus.loading,
      RequestStatus.success,
      RequestStatus.failed,
    ]));
  });

  test('FollowUpNoteModel maps supabase payload', () {
    final note = FollowUpNoteModel.fromMap({
      'id': 'n1',
      'property_id': 'p1',
      'author_id': 'u1',
      'body': 'check tiles',
      'created_at': '2026-09-14T10:00:00Z',
      'profiles': {'full_name': 'Owner'},
    });
    expect(note.body, 'check tiles');
    expect(note.authorName, 'Owner');
    expect(note.propertyId, 'p1');
  });

  test('OrganizationModel detects property owner role', () {
    final org = OrganizationModel.fromMap({
      'id': 'o1',
      'name': 'Org',
      'owner_id': 'u2',
      'myRole': 'PROPERTY_OWNER',
    });
    expect(org.isOwner, isFalse);
    expect(org.isPropertyOwner, isTrue);
  });

  test('PropertyModel maps supabase payload', () {
    final model = PropertyModel.fromMap({
      'id': '1',
      'name': 'Villa',
      'type': 'villa',
      'status': 'planning',
      'stages': [
        {'id': 's1', 'property_id': '1', 'name': 'construction', 'order': 1, 'status': 'completed'},
        {'id': 's2', 'property_id': '1', 'name': 'painting', 'order': 2, 'status': 'not_started'},
      ],
    });
    expect(model.name, 'Villa');
    expect(model.stages, hasLength(2));
    expect(model.completionPercentage, 50);
  });
}
