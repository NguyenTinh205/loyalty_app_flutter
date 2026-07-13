import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/branch_repository.dart';
import 'branches_event.dart';
import 'branches_state.dart';

class BranchesBloc extends Bloc<BranchesEvent, BranchesState> {
  final BranchRepository branchRepository;

  BranchesBloc(this.branchRepository) : super(BranchesInitial()) {
    on<FetchBranches>(_onFetchBranches);
  }

  Future<void> _onFetchBranches(FetchBranches event, Emitter<BranchesState> emit) async {
    emit(BranchesLoading());
    try {
      final branches = await branchRepository.getBranches();
      emit(BranchesLoaded(branches));
    } catch (e) {
      emit(BranchesError(e.toString()));
    }
  }
}
