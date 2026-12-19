import '../entities/plan.dart';

abstract interface class PlanRepository {
  Future<Plan> load(String account, DateTime today);
  Future<void> save(String account, Plan plan);
  bool get temporary;
}
