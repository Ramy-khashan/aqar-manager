part of '../property_details_bloc.dart';

mixin PropertyDetailsMediaMixin
    on Bloc<PropertyDetailsEvent, PropertyDetailsState> {
  Future<void> pickPhoto(
    PropertyPhotoPicked event,
    Emitter<PropertyDetailsState> emit,
  ) async {
    final property = state.property;
    if (property == null) return;
    if (!sl<SessionService>().canEditProperty(property.id)) return;
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (picked == null) return;
    final client = sl<SupabaseClient>();
    final path = '${property.id}/${const Uuid().v4()}.jpg';
    final bytes = await picked.readAsBytes();
    await client.storage.from('property-images').uploadBinary(path, bytes);
    final url = client.storage.from('property-images').getPublicUrl(path);
    final images = [...property.images, url];
    await PropertyApis.updateImages(
      id: property.id,
      images: images,
      cover: property.coverImageUrl ?? url,
    );
    add(const PropertyDetailsLoaded());
  }
}
