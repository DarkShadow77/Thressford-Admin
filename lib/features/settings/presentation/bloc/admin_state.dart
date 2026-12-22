part of 'admin_bloc.dart';

enum AdminType { getAllAdmins, addAdmin, deleteAdmin, updateAdminStatus }

@immutable
class AdminState extends Equatable {
  final List<AdminModel> admins;

  const AdminState({required this.admins});

  /// True until the first load finishes; refreshes keep showing old data.
  bool get isFirstLoad {
    final state = this;
    return admins.isEmpty &&
        (state is AdminInitialState ||
            state is AdminLoadingState && state.type == AdminType.getAllAdmins);
  }

  /// The error to show when loading failed and there is nothing to display.
  String? get loadError {
    final state = this;
    return admins.isEmpty &&
            state is AdminFailureState &&
            state.type == AdminType.getAllAdmins
        ? state.message
        : null;
  }

  AdminState copyWith({List<AdminModel>? admins}) {
    return AdminState(admins: admins ?? this.admins);
  }

  @override
  List<Object?> get props => [admins];
}

final class AdminInitialState extends AdminState {
  const AdminInitialState({required super.admins});

  @override
  List<Object> get props => [];
}

class AdminLoadingState extends AdminState {
  final AdminType type;
  final String? data;

  const AdminLoadingState({
    required this.type,
    this.data,
    required super.admins,
  });
  @override
  List<Object?> get props => [type, data];
}

class AdminSuccessState extends AdminState {
  final String message;
  final AdminType type;
  final String? data;

  const AdminSuccessState({
    required this.message,
    required this.type,
    this.data,
    required super.admins,
  });
  @override
  List<Object?> get props => [message, type, data];
}

class AdminFailureState extends AdminState {
  final String message;
  final AdminType type;
  final String? data;

  const AdminFailureState({
    required this.message,
    required this.type,
    this.data,
    required super.admins,
  });
  @override
  List<Object?> get props => [type, message, data];
}
