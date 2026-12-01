import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../viewmodels/connectivity_viewmodel.dart';
import 'info_banner.dart';

/// Shows a warning on screens that need the internet (login, register,
/// password reset). It hides itself automatically when the phone is online.
class OfflineNotice extends StatelessWidget {
  const OfflineNotice({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ConnectivityViewModel>().isOnline;
    if (isOnline) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InfoBanner(
        icon: Icons.wifi_off,
        color: AppColors.calories,
        message: message,
      ),
    );
  }
}