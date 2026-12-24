import 'package:material_ui/material_ui.dart';

import '../../skillbridge_route_names.dart';
import 'product_workflow_store.dart';

enum OrbitPage {
  levels,
  checks,
  score,
  correction,
  found,
  schedule,
  split,
  progress,
  portfolio,
  preview,
  share,
  choices,
  ui,
  qa,
  history,
  recheck,
  sources,
  result,
  edit,
  jobs,
  evidence,
  verification,
  evaluation,
  plan,
  execution,
  paused,
  stopped,
  failure,
  rationale,
  recommendation,
  reviewProgress,
}

enum AgentStage { waiting, running, paused, failed, stopped, finished }

class OrbitSession extends ChangeNotifier {
  static const ranks = ['Belalang', 'Katak', 'Ular', 'Elang'];
  static final _sessions = Expando<OrbitSession>();
  static OrbitSession forStore(ProductWorkflowStore store) =>
      _sessions[store] ??= OrbitSession();
  final checks = <int>{};
  final decisions = <String>[];
  final messages = <(String, bool)>[];
  bool confirmed = false, split = false, approved = false;
  int contribution = 0;
  String access = 'Pribadi', evidence = '', outcome = '';
  AgentStage stage = AgentStage.waiting;
  int get rankIndex => confirmed && approved
      ? 3
      : approved
      ? 2
      : evidence.isNotEmpty
      ? 1
      : 0;
  String get rank => ranks[rankIndex];
  void change(VoidCallback fn) {
    fn();
    notifyListeners();
  }

  void reset() => change(() {
    checks.clear();
    decisions.clear();
    messages.clear();
    confirmed = split = approved = false;
    contribution = 0;
    access = 'Pribadi';
    evidence = outcome = '';
    stage = AgentStage.waiting;
  });
}

class OrbitScope extends InheritedNotifier<OrbitSession> {
  const OrbitScope({super.key, required super.notifier, required super.child});
  static OrbitSession? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OrbitScope>()?.notifier;
}

Future<void> openOrbit(BuildContext context, OrbitPage page) {
  if (page == OrbitPage.jobs) {
    return Navigator.pushNamed(context, SkillBridgeRouteNames.opportunities);
  }
  return Navigator.pushNamed(
    context,
    SkillBridgeRouteNames.orbit,
    arguments: page,
  );
}
