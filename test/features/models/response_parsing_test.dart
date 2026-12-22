import 'package:flutter_test/flutter_test.dart';
import 'package:thressford_admin/features/referral_management/data/models/response/referral_response_model.dart';
import 'package:thressford_admin/features/user_management/data/models/response/users_response_model.dart';

void main() {
  test('commission sent as a number keeps its value', () {
    expect(ReferralModel.fromJson({'comm': 100}).expectedCommission, '100');
  });

  test('paid date prefers the commission date over the enrolment date', () {
    final json = {
      'reg_date': '2026-08-10 20:29:06',
      'enroll_mod_date': '2026-08-12 08:05:32',
      'comm_date': '2026-09-01 12:38:53',
    };
    expect(ReferralModel.fromJson(json).paidDate, '2026-09-01 12:38:53');
    expect(
      ReferralModel.fromJson({...json, 'comm_date': null}).paidDate,
      '2026-08-12 08:05:32',
    );
  });

  test('deleted users are flagged', () {
    expect(UsersModel.fromJson({'is_delete': 1}).isDeleted, isTrue);
    expect(UsersModel.fromJson({'is_delete': 0}).isDeleted, isFalse);
  });
}
