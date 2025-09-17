part of 'checkout_bloc.dart';

@freezed
class CheckoutEvent with _$CheckoutEvent {
  const factory CheckoutEvent.started() = _Started;
  // ini buat tambah checkout
  const factory CheckoutEvent.addCheckout(Product product) = _AddCheckout;

  // hapus data checkout
  const factory CheckoutEvent.removeCheckout(Product product) = _RemoveCheckout;
}