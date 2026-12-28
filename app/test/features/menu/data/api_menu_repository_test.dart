import 'package:brewline_app/features/menu/data/api_menu_repository.dart';
import 'package:brewline_app/features/menu/data/menu_repository.dart';
import 'package:brewline_app/features/menu/domain/menu_item.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/fake_live_updates.dart';

void main() {
  test('reads the menu for one branch and channel', () async {
    final adapter = FakeHttpAdapter([
      const FakeReply(200, {
        'currency': 'PKR',
        'tax_rate_bp': 1600,
        'categories': [
          {'id': 3, 'name': 'Coffee'},
        ],
        'items': [
          {
            'id': 7,
            'category_id': 3,
            'name': 'Latte',
            'long_description': ' ',
            'price': 650,
            'kind': 'something-new',
            'sold_out': true,
            'is_popular': false,
            'groups': [
              {
                'id': 1,
                'name': 'Size',
                'role': 'primary',
                'choices': [
                  {'id': 1, 'name': 'Regular'},
                  {
                    'id': 2,
                    'name': 'Large',
                    'price_delta': 100,
                    'is_default': true,
                  },
                ],
              },
              {'id': 2, 'name': 'Empty', 'role': 'extras', 'choices': []},
            ],
          },
        ],
      }),
    ]);
    final repository = ApiMenuRepository(
      Dio()..httpClientAdapter = adapter,
      FakeLiveUpdates(),
    );
    final menu = await repository
        .watchMenu(branchId: 2, channel: MenuChannel.values.first)
        .first;

    expect(adapter.requests.single.queryParameters['branch_id'], 2);
    expect(menu.taxRateBp, 1600);
    final latte = menu.itemById(7)!;
    expect(latte.isSoldOut, isTrue);
    expect(latte.longDescription, isNull);
    expect(latte.kind, ItemKind.hot);
    expect(latte.groups.single.defaultChoice.name, 'Large');
  });
}
