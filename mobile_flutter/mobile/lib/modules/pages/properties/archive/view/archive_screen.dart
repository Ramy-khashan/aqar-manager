import 'package:easy_localization/easy_localization.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter/material.dart';

import '../../../../../config/router/app_router_keys.dart';
import '../../../../../core/components/app_surfaces.dart';
import '../../../../../core/components/app_widgets.dart';
import '../../../../../core/model/app_models.dart';
import '../../../../../core/repository/apis/property_apis.dart';
import '../../../../../core/utils/constants/app_colors.dart';
import '../../../../../core/utils/functions/common_fun.dart';
import '../../../../../core/utils/functions/router_handler.dart';

/// Everything that was closed. Read-only here; reopening happens inside the
/// property itself.
class ArchiveScreen extends StatefulWidget {
  const ArchiveScreen({super.key});

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen> {
  List<PropertyModel>? _properties;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await PropertyApis.list(closed: true);
    if (!mounted) return;
    result.fold(
      (err) => setState(() => _error = err),
      (items) => setState(() {
        _properties = items;
        _error = null;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final properties = _properties;
    return Scaffold(
      appBar: AppBar(title: Text('archive'.tr())),
      body: _error != null
          ? AppEmpty(message: _error!.tr())
          : properties == null
              ? const AppLoader()
              : properties.isEmpty
                  ? AppEmpty(message: 'archive_empty'.tr())
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                        itemCount: properties.length,
                        itemBuilder: (context, i) {
                          final p = properties[i];
                          return FadeSlide(
                            index: i,
                            child: FeedRow(
                              author: p.name,
                              text: p.name,
                              meta: p.closedAt == null
                                  ? 'closed_label'.tr()
                                  : 'closed_on'
                                      .tr(args: [shortDate(context, p.closedAt!)]),
                              trailing: Icon(
                                PhosphorIconsRegular.lock,
                                size: 18,
                                color: AppColors.mutedText(context),
                              ),
                              onTap: () => RouterHandler.navigate(
                                context,
                                AppRouterKeys.propertyDetails,
                                pathParameters: {'id': p.id},
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
