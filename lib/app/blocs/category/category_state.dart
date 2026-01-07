part of 'category_bloc.dart';

@immutable
abstract class CategoryState {}

abstract class CategoryActionState extends CategoryState{}

class CategoryInitial extends CategoryState {}

class CategoryLoadingState extends CategoryState {}

class CategoryFetchSuccessfulState extends CategoryState{
  final List<ModelCategory> category;

  CategoryFetchSuccessfulState({
    required this.category,
  });
}

class CategoryErrorState extends CategoryState {
  final String message;
  CategoryErrorState({required this.message});
}
