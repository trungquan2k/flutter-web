import 'package:personal_ideal_web/bootstrap.dart';
import 'package:personal_ideal_web/core/config/flavor_config.dart';

Future<void> main() async {
  await bootstrap(AppFlavor.prod);
}
