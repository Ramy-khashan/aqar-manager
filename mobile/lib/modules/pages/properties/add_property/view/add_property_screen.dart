import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/components/app_widgets.dart';
import '../../../../../core/utils/constants/app_enums.dart';
import '../../../../../core/utils/functions/common_fun.dart';
import '../../../../../core/utils/functions/router_handler.dart';
import '../../../../../core/utils/functions/validate.dart';
import '../../../home/controller/home_bloc.dart';
import '../controller/add_property_bloc.dart';

class AddPropertyScreen extends StatelessWidget {
  const AddPropertyScreen({super.key});

  static const types = ['apartment', 'house', 'building', 'farm', 'shop', 'land', 'villa'];
  static const templates = ['residential_apartment', 'villa', 'shop'];

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AddPropertyBloc, AddPropertyState>(
      listener: (context, state) {
        if (state.status == RequestStatus.failed) AppToast(state.errorMsg?.tr());
        if (state.status == RequestStatus.success) {
          if (context.mounted && context.findAncestorWidgetOfExactType<HomeScreenMarker>() == null) {
            try {
              HomeBloc.get(context).add(const HomeLoaded());
            } catch (_) {}
          }
          RouterHandler.pop(context);
        }
      },
      builder: (context, state) {
        final bloc = AddPropertyBloc.get(context);
        return Scaffold(
          appBar: AppBar(title: Text('add_property'.tr())),
          body: Form(
            key: bloc.formKey,
            autovalidateMode: state.autoValidate,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                AppTextField(controller: bloc.nameController, label: 'property_name'.tr(), validator: Validators.requiredField),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: state.type,
                  items: types.map((t) => DropdownMenuItem(value: t, child: Text('type_$t'.tr()))).toList(),
                  onChanged: (v) => bloc.add(AddPropertyTypeChanged(v ?? state.type)),
                  decoration: InputDecoration(labelText: 'property_type'.tr()),
                ),
                const SizedBox(height: 12),
                AppTextField(controller: bloc.addressController, label: 'address'.tr()),
                const SizedBox(height: 12),
                AppTextField(controller: bloc.areaController, label: 'area'.tr(), keyboardType: TextInputType.number),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: state.template,
                  items: templates.map((t) => DropdownMenuItem(value: t, child: Text('template_$t'.tr()))).toList(),
                  onChanged: (v) => bloc.add(AddPropertyTemplateChanged(v)),
                  decoration: InputDecoration(labelText: 'use_template'.tr()),
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: 'save'.tr(),
                  loading: state.status == RequestStatus.loading,
                  onPressed: () => bloc.add(const AddPropertySubmitted()),
                ),
              ].animate(interval: 40.ms).fadeIn().slideY(begin: 0.04),
            ),
          ),
        );
      },
    );
  }
}

class HomeScreenMarker extends StatelessWidget {
  const HomeScreenMarker({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => child;
}
