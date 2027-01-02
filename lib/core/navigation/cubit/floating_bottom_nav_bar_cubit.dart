import 'package:flutter_bloc/flutter_bloc.dart';

class FloatingBottomNavBarCubit extends Cubit<int> {
  FloatingBottomNavBarCubit({int initialIndex = 0}) : super(initialIndex);

  void changeindex(int index) => emit(index);
}
