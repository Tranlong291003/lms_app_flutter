import 'package:bloc/bloc.dart';
import 'package:lms/blocs/mentors/mentors_event.dart';
import 'package:lms/blocs/mentors/mentors_state.dart';
import 'package:lms/repositories/mentor_repository.dart';
import 'package:lms/services/base_service.dart';

class MentorsBloc extends Bloc<MentorsEvent, MentorsState> {
  final MentorRepository _mentorRepository;

  MentorsBloc(this._mentorRepository) : super(MentorsLoading()) {
    on<GetAllMentorsEvent>(_onGetAllMentors);
    on<GetMentorByUidEvent>(_onGetMentorByUid);
    on<RefreshMentorsEvent>(_onRefreshMentors);
  }

  Future<void> _onGetAllMentors(
    GetAllMentorsEvent e,
    Emitter<MentorsState> emit,
  ) async {
    emit(MentorsLoading());

    try {
      final list = await _mentorRepository.getAllMentors(search: e.search);

      emit(MentorsLoaded(list));
    } catch (e) {
      if (isClosed) return;
      emit(MentorsError('Không thể tải danh sách mentor: $e'));
    }
  }

  Future<void> _onGetMentorByUid(
    GetMentorByUidEvent event,
    Emitter<MentorsState> emit,
  ) async {
    try {
      emit(MentorsLoading());
      final Mentor = await _mentorRepository.getMentorByUid(event.uid);
      emit(MentorsLoaded([Mentor]));
    } catch (e) {
      if (isClosed) return;
      emit(MentorsError('Không thể tải thông tin người dùng: $e'));
    }
  }

  Future<void> _onRefreshMentors(
    RefreshMentorsEvent event,
    Emitter<MentorsState> emit,
  ) async {
    emit(MentorsLoading());
    BaseService.clearCache();
    add(GetAllMentorsEvent());
  }
}
