import 'package:cura/core/di/injection_container.dart';
import 'package:cura/core/services/auth_session_service.dart';
import 'package:cura/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:cura/features/reminders/data/models/plan_model.dart';
import 'package:cura/features/reminders/domain/entities/plan.dart';
import 'package:cura/features/reminders/domain/repositories/plan_repository.dart';
import 'package:cura/features/reminders/domain/usecases/manage_plan.dart';
import 'package:cura/features/reminders/presentation/cubit/planner_cubit.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main(){
 TestWidgetsFlutterBinding.ensureInitialized();
 setUp(()async{
 SharedPreferences.setMockInitialValues({});
 await initServiceLocator(useMockData:true);
 });
 tearDown(()=>sl.reset());

 Future<PlannerCubit> open(String email)async{
 await sl<AuthCubit>().login(email:email,password:'demo1234');
 final c=sl<PlannerCubit>();
 addTearDown(c.close);
 await c.load();
 return c;
 }

 test('Reminder CRUD, completion, undo, persisted empty list and validation',()async{
 final c=await open('alex@example.com');
 final at=DateTime(2027,2,17,12);
 final item=PlanEntry(id:'custom',title:'Test sketch',at:at);
 expect(await c.saveEntry(item),isTrue);
 expect(c.state.plan!.items(EntryKind.reminder,day:at).single.title,item.title);
 final edited=PlanEntry(id:'custom',title:'Test revised',at:at,high:true,category:Category.wellness);
 expect(await c.saveEntry(edited),isTrue);
 await c.complete(edited);
 final done=c.state.plan!.items(EntryKind.reminder,day:at).single;
 expect(done.done,isTrue);
 expect(done.high,isTrue);
 await c.complete(done);
 expect(c.state.plan!.items(EntryKind.reminder,day:at).single.done,isFalse);
 expect(await c.saveEntry(PlanEntry(id:'blank',title:' ',at:at)),isFalse);
 expect(c.state.failed,isTrue);
 for(final e in c.state.plan!.items(EntryKind.reminder)){expect(await c.delete(e),isTrue);}
 await c.load();
 expect(c.state.plan!.items(EntryKind.reminder),isEmpty);
 expect(c.state.plan!.items(EntryKind.event),hasLength(2));
 expect(c.state.notices.any((n)=>n.entry?.id=='custom'),isFalse);
 });

 test('Secure records, read state and shortcut order stay isolated across mock sign-ins',()async{
 final a=await open('a@example.com');
 final entry=PlanEntry(id:'private',title:'Sample 8842',at:DateTime.now());
 await a.saveEntry(entry);
 await a.move(Shortcut.timer,-1);
 await a.favorite(Shortcut.apps);
 await a.markAllRead();
 final prefs=await SharedPreferences.getInstance();
 expect(prefs.getKeys().any((key)=>prefs.get(key).toString().contains(entry.title)),isFalse);
 await sl<AuthCubit>().logout();
 final b=await open('b@example.com');
 expect(b.state.plan!.entries.any((e)=>e.id==entry.id),isFalse);
 expect(b.state.plan!.favorites,Shortcut.values);
 expect(b.state.unread,greaterThan(0));
 expect(await a.delete(entry),isFalse);
 await sl<AuthCubit>().logout();
 final restored=await open('A@example.com');
 expect(restored.state.plan!.entries.any((e)=>e.title==entry.title),isTrue);
 expect(restored.state.plan!.favorites,[Shortcut.timer,Shortcut.reminders,Shortcut.chat]);
 expect(restored.state.unread,0);
 });

 test('Schedule sorts local calendar days, changes months and round trips UTC instants',()async{
 final date=DateTime(2028,2,29);
 final day=ScheduleCubit(date);
 addTearDown(day.close);
 day.shift(1);
 expect(day.state,DateTime(2028,3,1));
 day.shift(-1);
 expect(day.state,date);
 final early=PlanEntry(id:'a',title:'Early',at:DateTime(2028,2,29,7),kind:EntryKind.event);
 final late=PlanEntry(id:'b',title:'Late',at:DateTime(2028,2,29,21),kind:EntryKind.event);
 final next=PlanEntry(id:'c',title:'Next',at:DateTime(2028,3,1),kind:EntryKind.event);
 final data=PlanModel(Plan(entries:[late,next,early])).toJson();
 final restored=PlanModel.fromJson(data).value.items(EntryKind.event,day:day.state);
 expect(restored.map((e)=>e.title),['Early','Late']);
 expect(restored.first.utc.isUtc,isTrue);
 expect(restored.first.local,early.local);
 expect(restored.last.local,late.local);
 });

 test('Snooze crosses midnight and a due event becomes unread exactly once',()async{
 var now=DateTime(2027,12,31,23,56);
 final session=sl<AuthSessionService>()..setSessionUid('fixture');
 final c=PlannerCubit(sl<LoadPlan>(),sl<SavePlan>(),session,'clock',clock:()=>now);
 addTearDown(c.close);
 await c.load();
 final e=PlanEntry(id:'one',title:'Check in',at:now);
 await c.saveEntry(e);
 await c.snooze(e);
 final snoozed=c.state.plan!.items(EntryKind.reminder,day:DateTime(2028)).single;
 expect(snoozed.local,DateTime(2028,1,1,0,6));
 expect(snoozed.progress,Progress.snoozed);
 await c.markAllRead();
 expect(c.state.unread,0);
 now=snoozed.local;
 await c.load();
 expect(c.state.unread,1);
 final due=c.state.notices.singleWhere((n)=>n.entry?.id=='one');
 expect(due.due,isTrue);
 await c.toggleRead(due.id);
 await c.load();
 expect(c.state.unread,0);
 await c.toggleRead(due.id);
 expect(c.state.unread,1);
 await c.complete(snoozed);
 expect(c.state.notices.where((n)=>n.entry?.id=='one'),hasLength(1));
 });

 test('Damaged secure payload surfaces an error and is never overwritten with seed data',()async{
 const storage=FlutterSecureStorage();
 const key='cura.local.plans.v1';
 await storage.write(key:key,value:'{broken');
 final c=await open('alex@example.com');
 expect(c.state.failed,isTrue);
 expect(c.state.plan,isNull);
 expect(await storage.read(key:key),'{broken');
 await storage.delete(key:key);
 await c.load();
 expect(c.state.failed,isFalse);
 expect(c.state.plan,isNotNull);
 expect(sl<PlanRepository>().temporary,isFalse);
 });
}