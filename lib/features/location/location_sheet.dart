import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../profile/profile_state.dart';
import '../profile/profile_widgets.dart';
import 'location_state.dart';

/// Pesan singkat setelah mencoba mengambil lokasi.
void reportLocationResult(BuildContext context, UserLocation loc) {
  switch (loc.status) {
    case LocationStatus.ready:
      showSnack(
        context,
        loc.outOfArea
            ? "You're outside Surabaya (demo area), so sample distances are shown."
            : 'Location updated. Distances are now based on where you are.',
      );
    case LocationStatus.denied:
      showSnack(context, 'Location permission was denied.');
    case LocationStatus.deniedForever:
      showSnack(context, 'Location is blocked. Enable it in your phone settings.');
    case LocationStatus.serviceOff:
      showSnack(context, 'Turn on location services to use your current location.');
    case LocationStatus.error:
      showSnack(context, "Couldn't get your location. Please try again.");
    case LocationStatus.idle:
    case LocationStatus.loading:
      break;
  }
}

Future<void> showLocationSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (_) => const _LocationSheet(),
  );
}

class _LocationSheet extends ConsumerWidget {
  const _LocationSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final loc = ref.watch(locationProvider);
    final usingGps = loc.hasFix && !loc.outOfArea;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Your location',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            SettingsGroup(children: [
              SettingsTile(
                icon: Icons.my_location,
                title: 'Use my current location',
                subtitle: switch (loc.status) {
                  LocationStatus.loading => 'Finding you…',
                  LocationStatus.ready when loc.outOfArea => 'Outside demo area',
                  LocationStatus.ready => 'Active',
                  _ => 'Distances are measured from GPS',
                },
                trailing: loc.status == LocationStatus.loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.5))
                    : usingGps
                        ? const Icon(Icons.check_circle, color: AppColors.primary)
                        : null,
                onTap: loc.status == LocationStatus.loading
                    ? null
                    : () async {
                        final notifier = ref.read(locationProvider.notifier);
                        await notifier.locate();
                        final result = ref.read(locationProvider);
                        if (!context.mounted) return;
                        reportLocationResult(context, result);
                        if (result.status == LocationStatus.deniedForever) {
                          await Geolocator.openAppSettings();
                        }
                        if (context.mounted && result.status == LocationStatus.ready) {
                          Navigator.pop(context);
                        }
                      },
              ),
            ]),
            const SizedBox(height: 16),
            const Text('Saved addresses',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            if (settings.addresses.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('No saved addresses yet.',
                    style: TextStyle(color: AppColors.textSecondary)),
              ),
            for (final a in settings.addresses)
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  ref.read(settingsProvider.notifier).setDefaultAddress(a.id);
                  ref.read(locationProvider.notifier).clear();
                  Navigator.pop(context);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(children: [
                    const IconBadge(Icons.place_outlined, color: Color(0xFF2563EB)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(a.label,
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text(a.detail,
                            style: const TextStyle(
                                fontSize: 12.5, color: AppColors.textSecondary)),
                      ]),
                    ),
                    if (!usingGps && a.id == settings.defaultAddressId)
                      const Icon(Icons.check_circle, color: AppColors.primary),
                  ]),
                ),
              ),
            TextButton.icon(
              onPressed: () {
                Navigator.pop(context);
                context.push('/profile/addresses');
              },
              icon: const Icon(Icons.edit_location_alt_outlined, size: 18),
              label: const Text('Manage addresses'),
            ),
          ],
        ),
      ),
    );
  }
}
