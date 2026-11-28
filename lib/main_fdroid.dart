// Application entry point for the F-Droid build.
// Starts FuelHogLog with Bluetooth sharing disabled to avoid unavailable dependencies.
import 'app.dart';
import 'pages/btshare.dart';
import 'startup.dart';

/// Starts the F-Droid build with Bluetooth sharing controls disabled.
Future<void> main() async {
  await startFuelHogLog(
    FuelLogApp(
      bluetoothShareEnabled: false,
      bluetoothSharePageBuilder: (snapshot, onSnapshotReceived) => BtSharePage(
        snapshot: snapshot,
        onSnapshotReceived: onSnapshotReceived,
        enabled: false,
      ),
    ),
  );
}
