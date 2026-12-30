import 'package:personal_ideal_web/bootstrap.dart';
import 'package:personal_ideal_web/core/config/flavor_config.dart';

export 'package:personal_ideal_web/app.dart';

Future<void> main() async {
  const envFlavor = String.fromEnvironment('FLAVOR', defaultValue: 'dev');
  await bootstrap(AppFlavor.fromString(envFlavor));
}
