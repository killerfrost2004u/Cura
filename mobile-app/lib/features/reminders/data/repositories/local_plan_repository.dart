import '../../domain/entities/plan.dart';
import '../../domain/repositories/plan_repository.dart';
import '../datasources/local_plan_source.dart';
import '../models/plan_model.dart';

class LocalPlanRepository implements PlanRepository {
  const LocalPlanRepository(this._local, this._mock);
  final LocalPlanSource _local;
  final MockPlanSource _mock;
  @override
  bool get temporary => _local.temporary;
  @override
  Future<Plan> load(String account, DateTime today) async {
    final existing = await _local.load(account);
    if (existing != null) return existing.value;
    final initial = _mock.seed(today);
    await save(account, initial);
    return initial;
  }

  @override
  Future<void> save(String account, Plan plan) =>
      _local.save(account, PlanModel(plan));
}
