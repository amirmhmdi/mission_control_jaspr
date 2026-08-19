import 'package:bloc_test/bloc_test.dart';
import 'package:mission_control_jaspr/bloc/missions/missions_bloc.dart';
import 'package:mission_control_jaspr/bloc/missions/missions_event.dart';
import 'package:mission_control_jaspr/bloc/missions/missions_state.dart';
import 'package:mission_control_jaspr/models/mission.dart';
import 'package:test/test.dart';

import '../mocks/mock_services.dart';

void main() {
  group('MissionsBloc', () {
    late MockStorageService mockStorage;
    late MissionsBloc missionsBloc;

    setUp(() {
      mockStorage = MockStorageService();
      missionsBloc = MissionsBloc(storageService: mockStorage);
    });

    tearDown(() {
      missionsBloc.close();
    });

    test('initial state has empty missions list and empty errorText', () {
      expect(missionsBloc.state.missions, isEmpty);
      expect(missionsBloc.state.errorText, isEmpty);
      expect(missionsBloc.state.doneCount, equals(0));
      expect(missionsBloc.state.incompleteCount, equals(0));
    });

    blocTest<MissionsBloc, MissionsState>(
      'loads initial missions from storage when LoadMissions is added',
      setUp: () {
        mockStorage.saveJSON('missions', [
          {'id': '1', 'text': 'Orbit Moon', 'completed': false, 'isCurrent': true},
          {'id': '2', 'text': 'Check Engine', 'completed': true, 'isCurrent': false},
        ]);
      },
      build: () => MissionsBloc(storageService: mockStorage),
      act: (bloc) => bloc.add(const LoadMissions()),
      expect: () => [
        isA<MissionsState>()
            .having((s) => s.missions.length, 'missions length', 2)
            .having((s) => s.doneCount, 'doneCount', 1)
            .having((s) => s.incompleteCount, 'incompleteCount', 1),
      ],
    );

    blocTest<MissionsBloc, MissionsState>(
      'adds a new mission when AddMission is added with valid text',
      build: () => MissionsBloc(storageService: mockStorage),
      act: (bloc) => bloc.add(const AddMission('Deploy Satellite')),
      expect: () => [
        isA<MissionsState>()
            .having((s) => s.missions.length, 'length', 1)
            .having((s) => s.missions.first.text, 'text', 'Deploy Satellite')
            .having((s) => s.errorText, 'errorText', isEmpty),
      ],
      verify: (_) {
        expect(mockStorage.data.containsKey('missions'), isTrue);
      },
    );

    blocTest<MissionsBloc, MissionsState>(
      'emits error text when AddMission is added with empty text',
      build: () => MissionsBloc(storageService: mockStorage),
      act: (bloc) => bloc.add(const AddMission('   ')),
      expect: () => [
        isA<MissionsState>()
            .having((s) => s.errorText, 'errorText', 'Enter a mission before adding it.'),
      ],
    );

    blocTest<MissionsBloc, MissionsState>(
      'toggles mission completion status',
      build: () => MissionsBloc(storageService: mockStorage),
      seed: () => const MissionsState(missions: [
        Mission(id: '101', text: 'Spacewalk', completed: false),
      ]),
      act: (bloc) => bloc.add(const ToggleMissionComplete('101')),
      expect: () => [
        isA<MissionsState>()
            .having((s) => s.missions.first.completed, 'completed', isTrue)
            .having((s) => s.doneCount, 'doneCount', 1),
      ],
    );

    blocTest<MissionsBloc, MissionsState>(
      'sets current mission exclusively',
      build: () => MissionsBloc(storageService: mockStorage),
      seed: () => const MissionsState(missions: [
        Mission(id: '1', text: 'Task 1', isCurrent: true),
        Mission(id: '2', text: 'Task 2', isCurrent: false),
      ]),
      act: (bloc) => bloc.add(const SetCurrentMission('2')),
      expect: () => [
        isA<MissionsState>()
            .having((s) => s.missions.firstWhere((m) => m.id == '1').isCurrent, 'Task 1 isCurrent', isFalse)
            .having((s) => s.missions.firstWhere((m) => m.id == '2').isCurrent, 'Task 2 isCurrent', isTrue),
      ],
    );

    blocTest<MissionsBloc, MissionsState>(
      'deletes mission from list',
      build: () => MissionsBloc(storageService: mockStorage),
      seed: () => const MissionsState(missions: [
        Mission(id: '1', text: 'Task 1'),
        Mission(id: '2', text: 'Task 2'),
      ]),
      act: (bloc) => bloc.add(const DeleteMission('1')),
      expect: () => [
        isA<MissionsState>()
            .having((s) => s.missions.length, 'length', 1)
            .having((s) => s.missions.first.id, 'id', '2'),
      ],
    );
  });
}
