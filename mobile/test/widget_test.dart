import 'package:flutter_test/flutter_test.dart';
import 'package:aqar_manager/core/components/building_progress.dart';
import 'package:aqar_manager/core/utils/constants/app_enums.dart';
import 'package:aqar_manager/core/utils/constants/stage_templates.dart';
import 'package:aqar_manager/core/utils/functions/common_fun.dart';
import 'package:aqar_manager/core/model/app_models.dart';

void main() {
  test('floorStateFor flags an overdue unfinished stage as late', () {
    final past = DateTime.now().subtract(const Duration(days: 3));
    expect(
      floorStateFor(status: 'in_progress', deadline: past),
      FloorState.late,
    );
    expect(
      floorStateFor(status: 'completed', deadline: past),
      FloorState.done,
    );
    expect(
      floorStateFor(status: 'not_started', deadline: null),
      FloorState.todo,
    );
    expect(
      floorStateFor(
        status: 'in_progress',
        deadline: DateTime.now().add(const Duration(days: 5)),
      ),
      FloorState.progress,
    );
  });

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

  test('OrganizationModel reads the access level', () {
    final org = OrganizationModel.fromMap({
      'id': 'o1',
      'name': 'Org',
      'owner_id': 'u2',
      'level': 'CLIENT',
      'job_title': 'صاحب الشقة',
    });
    expect(org.isOwner, isFalse);
    expect(org.isClient, isTrue);
    expect(org.jobTitle, 'صاحب الشقة');
  });

  test('a client can read but never write', () {
    const level = AccessLevel.client;
    expect(level.canViewStatistics, isTrue);
    expect(level.canAddNotes, isTrue);
    expect(level.canEdit, isFalse);
    expect(level.canAddExpense, isFalse);
    expect(level.canCloseTask, isFalse);
    expect(level.isReadOnly, isTrue);
  });

  test('only owners and managers see the whole org', () {
    expect(AccessLevel.owner.seesWholeOrg, isTrue);
    expect(AccessLevel.manager.seesWholeOrg, isTrue);
    expect(AccessLevel.supervisor.seesWholeOrg, isFalse);
    expect(AccessLevel.worker.seesWholeOrg, isFalse);
  });

  test('closing a property is reserved for owners and managers', () {
    expect(AccessLevel.supervisor.canCloseStage, isTrue);
    expect(AccessLevel.supervisor.canCloseProperty, isFalse);
    expect(AccessLevel.manager.canCloseProperty, isTrue);
    expect(AccessLevel.manager.canReopen, isTrue);
    expect(AccessLevel.supervisor.canReopen, isFalse);
  });

  test('a worker closes tasks but cannot edit', () {
    expect(AccessLevel.worker.canCloseTask, isTrue);
    expect(AccessLevel.worker.canEdit, isFalse);
    expect(AccessLevel.worker.canViewStatistics, isFalse);
  });

  test('access levels round-trip through the wire format', () {
    for (final level in AccessLevel.values) {
      expect(AccessLevel.parse(level.wire), level);
    }
    expect(AccessLevel.parse('NOPE'), isNull);
    expect(AccessLevel.parse(null), isNull);
  });

  test('a closed stage reports done regardless of its deadline', () {
    final stage = StageModel.fromMap({
      'id': 's1',
      'property_id': 'p1',
      'name': 'painting',
      'order': 1,
      'deadline': '2020-01-01',
      'closed_at': '2026-09-20T10:00:00Z',
    });
    expect(stage.isClosed, isTrue);
    expect(stage.status, 'completed');
    // Past its deadline, but closed, so not late.
    expect(stage.isLate, isFalse);
  });

  test('an open stage past its deadline is late', () {
    final stage = StageModel.fromMap({
      'id': 's2',
      'property_id': 'p1',
      'name': 'plumbing',
      'order': 2,
      'deadline': '2020-01-01',
    });
    expect(stage.isClosed, isFalse);
    expect(stage.isLate, isTrue);
    expect(stage.status, 'not_started');
  });

  test('property status is derived from its timestamps and stages', () {
    final planning = PropertyModel.fromMap({
      'id': 'p1',
      'name': 'Villa',
      'type': 'villa',
    });
    expect(planning.status, 'planning');
    expect(planning.isClosed, isFalse);

    final closed = PropertyModel.fromMap({
      'id': 'p2',
      'name': 'Flat',
      'type': 'apartment',
      'closed_at': '2026-09-01T00:00:00Z',
    });
    expect(closed.status, 'completed');
    expect(closed.isClosed, isTrue);

    final delayed = PropertyModel.fromMap({
      'id': 'p3',
      'name': 'Shop',
      'type': 'shop',
      'started_at': '2026-01-01T00:00:00Z',
      'stages': [
        {'id': 's1', 'property_id': 'p3', 'name': 'x', 'order': 1, 'deadline': '2020-01-01'},
      ],
    });
    expect(delayed.status, 'delayed');
    expect(delayed.isLate, isTrue);
  });

  test('PropertyModel maps supabase payload', () {
    final model = PropertyModel.fromMap({
      'id': '1',
      'name': 'Villa',
      'type': 'villa',
      'stages': [
        {
          'id': 's1',
          'property_id': '1',
          'name': 'construction',
          'order': 1,
          'closed_at': '2026-09-01T00:00:00Z',
        },
        {'id': 's2', 'property_id': '1', 'name': 'painting', 'order': 2},
      ],
    });
    expect(model.name, 'Villa');
    expect(model.stages, hasLength(2));
    // One of two stages closed.
    expect(model.completionPercentage, 50);
  });

  test('a task moves between the three board states', () {
    final task = TaskModel.fromMap({
      'id': 't1',
      'stage_id': 's1',
      'title': 'paint the wall',
    });
    expect(task.status, 'pending');

    final running = task.copyWith(status: 'in_progress');
    expect(running.status, 'in_progress');
    expect(running.startedAt, isNotNull);
    expect(running.closedAt, isNull);

    final done = running.copyWith(status: 'done');
    expect(done.status, 'done');
    expect(done.isClosed, isTrue);
    // Closing keeps the start time, so the duration survives the move.
    expect(done.startedAt, running.startedAt);

    // Undoing clears only what that state requires.
    expect(done.copyWith(status: 'in_progress').status, 'in_progress');
    expect(done.copyWith(status: 'pending').startedAt, isNull);
    expect(done.copyWith(status: 'pending').status, 'pending');

    // Renaming must not disturb either timestamp.
    final renamed = done.copyWith(title: 'paint the ceiling');
    expect(renamed.status, 'done');
    expect(renamed.startedAt, done.startedAt);
  });

  test('stage templates produce ordered stages for create_property', () {
    final stages = StageTemplates.stagesFor('villa');
    expect(stages, hasLength(9));
    expect(stages.first, {'name': 'construction', 'order': 1});
    expect(stages.last['order'], 9);
    // An unknown key falls back instead of throwing.
    expect(StageTemplates.stagesFor('nope'), hasLength(6));
    expect(StageTemplates.defaultTemplateFor('shop'), 'shop');
    expect(StageTemplates.defaultTemplateFor('apartment'), 'residential_apartment');
  });

  test('parseInviteToken pulls the hex out of a pasted share message', () {
    const pasted =
        'Test دعاك بدور صاحب العقار. افتح Aqar Manager والصق الرمز:d516b062992f88d6694d2d599c185217a0d1a8c43eeee414';
    expect(
      parseInviteToken(pasted),
      'd516b062992f88d6694d2d599c185217a0d1a8c43eeee414',
    );
    expect(
      parseInviteToken('  d516b062992f88d6694d2d599c185217a0d1a8c43eeee414  '),
      'd516b062992f88d6694d2d599c185217a0d1a8c43eeee414',
    );
  });
}
