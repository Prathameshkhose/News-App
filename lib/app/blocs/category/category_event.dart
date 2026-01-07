part of 'category_bloc.dart';

@immutable
abstract class CategoryEvent {}

class CategoryInitialFetchEvent extends CategoryEvent{}

class CategoryNavigateButtonEvent extends CategoryEvent{
  CategoryNavigateButtonEvent();
}
