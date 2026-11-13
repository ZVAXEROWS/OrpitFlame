import 'package:flutter_bloc/flutter_bloc.dart';

class NavigationCubit extends Cubit<int> {
  NavigationCubit([super.initialPage = 0]);

  void setPage(int page) {
    if (state != page) {
      emit(page);
    }
  }
}
