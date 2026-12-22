part of 'transaction_bloc.dart';

enum TransactionType { getAllTransactions, updateTransactionStatus }

@immutable
class TransactionState extends Equatable {
  final List<TransactionModel> transactions;

  const TransactionState({required this.transactions});

  /// True until the first load finishes; refreshes keep showing old data.
  bool get isFirstLoad {
    final state = this;
    return transactions.isEmpty &&
        (state is TransactionInitialState ||
            state is TransactionLoadingState &&
                state.type == TransactionType.getAllTransactions);
  }

  /// The error to show when loading failed and there is nothing to display.
  String? get loadError {
    final state = this;
    return transactions.isEmpty &&
            state is TransactionFailureState &&
            state.type == TransactionType.getAllTransactions
        ? state.message
        : null;
  }

  TransactionState copyWith({List<TransactionModel>? transactions}) {
    return TransactionState(transactions: transactions ?? this.transactions);
  }

  @override
  List<Object?> get props => [transactions];
}

final class TransactionInitialState extends TransactionState {
  const TransactionInitialState({required super.transactions});

  @override
  List<Object> get props => [];
}

class TransactionLoadingState extends TransactionState {
  final TransactionType type;
  final String? data;

  const TransactionLoadingState({
    required this.type,
    this.data,
    required super.transactions,
  });
  @override
  List<Object?> get props => [type, data];
}

class TransactionSuccessState extends TransactionState {
  final String message;
  final TransactionType type;
  final String? data;

  const TransactionSuccessState({
    required this.message,
    required this.type,
    this.data,
    required super.transactions,
  });
  @override
  List<Object?> get props => [message, type, data];
}

class TransactionFailureState extends TransactionState {
  final String message;
  final TransactionType type;
  final String? data;

  const TransactionFailureState({
    required this.message,
    required this.type,
    this.data,
    required super.transactions,
  });
  @override
  List<Object?> get props => [type, message, data];
}
