part of 'profile_cubit.dart';

abstract class ProfileState {
  const ProfileState();
}

class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

class ProfileLoaded extends ProfileState {
  final List<String> categories;
  final int selectedCategoryIndex;

  const ProfileLoaded({
    required this.categories,
    this.selectedCategoryIndex = 0,
  });

  ProfileLoaded copyWith({
    List<String>? categories,
    int? selectedCategoryIndex,
  }) {
    return ProfileLoaded(
      categories: categories ?? this.categories,
      selectedCategoryIndex:
          selectedCategoryIndex ?? this.selectedCategoryIndex,
    );
  }
}

class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

class ProfileError extends ProfileState {
  final String message;

  const ProfileError(this.message);
}
