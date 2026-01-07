import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../models/category_model.dart';
import '../../repos/category_reop.dart';

part 'category_event.dart';
part 'category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  CategoryBloc() : super(CategoryInitial()) {
    on<CategoryInitialFetchEvent>(categoryInitialFetchEvent);
  }

  FutureOr<void> categoryInitialFetchEvent(
      CategoryInitialFetchEvent event, Emitter<CategoryState> emit) async {
    emit(CategoryLoadingState());
    try {
      List<ModelCategory> category = (await CategoryRepo.fetchCategory()).cast<ModelCategory>();
      if (category.isNotEmpty) {
        emit(CategoryFetchSuccessfulState(category: category));
      } else {
        emit(CategoryErrorState(message: "No categories found"));
      }
    } catch (e) {
      emit(CategoryErrorState(message: e.toString()));
    }
  }
}
