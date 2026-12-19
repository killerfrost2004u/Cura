import '../entities/plan.dart';
import '../repositories/plan_repository.dart';

class LoadPlan {
  const LoadPlan(this._repository);
  final PlanRepository _repository;
  Future<Plan> call(String account, DateTime now) =>
      _repository.load(account, now.toLocal());
  bool get temporary => _repository.temporary;
}

class SavePlan {
  const SavePlan(this._repository);
  final PlanRepository _repository;
  Future<void> call(String account, Plan plan) {
    if (plan.entries.any((item) => item.title.trim().isEmpty) ||
        plan.entries.map((e) => e.id).toSet().length != plan.entries.length) {
      throw ArgumentError('Invalid planner entry');
    }
    return _repository.save(account, plan);
  }
}
