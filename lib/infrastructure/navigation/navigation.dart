import 'package:flutter/material.dart';

import '../../config.dart';
import 'package:gym_trainer/app/modules/favorite/views/favorite_view.dart';
import 'package:gym_trainer/app/modules/favorite/bindings/favorite_binding.dart';
// ...existing code...
import 'routes.dart';

// Local lightweight GetPage shim to avoid a hard dependency on GetX during migration.
class GetPage {
  final String name;
  final Widget Function() page;
  final dynamic binding;
  const GetPage({required this.name, required this.page, this.binding});
}

class EnvironmentsBadge extends StatelessWidget {
  final Widget child;
  EnvironmentsBadge({required this.child});
  @override
  Widget build(BuildContext context) {
    var env = ConfigEnvironments.getEnvironments()['env'];
    return env != Environments.PRODUCTION
        ? Banner(
          location: BannerLocation.topStart,
          message: env!,
          color: env == Environments.QAS ? Colors.blue : Colors.purple,
          child: child,
        )
        : SizedBox(child: child);
  }
}

class Nav {
  static List<GetPage> routes = [
    GetPage(
      name: Routes.FAVOURITE,
      page: () => const FavouriteView(),
      binding: FavoriteBinding(),
    ),
  ];
}
