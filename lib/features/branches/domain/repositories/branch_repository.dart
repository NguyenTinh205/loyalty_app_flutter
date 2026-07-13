import '../../data/models/branch_model.dart';

abstract class BranchRepository {
  Future<List<BranchModel>> getBranches();
}
