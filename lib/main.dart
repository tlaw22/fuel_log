// Application entry point for the standard build.
// Starts FuelHogLog with the native Bluetooth sharing page enabled.
import 'app.dart';
import 'pages/btshare.dart';
import 'startup.dart';

export 'app.dart';
export 'pages/btshare.dart';

/// Starts the full FuelHogLog application with Bluetooth sharing enabled.
Future<void> main() async {
  await startFuelHogLog(
    FuelLogApp(
      bluetoothSharePageBuilder: (snapshot, onSnapshotReceived) => BtSharePage(
        snapshot: snapshot,
        onSnapshotReceived: onSnapshotReceived,
      ),
    ),
  );
}
