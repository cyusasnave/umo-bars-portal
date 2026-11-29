import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/permissions/menu_resource.dart';

class GetMenuRequest extends ApiRequest<MenuTree> {
  GetMenuRequest({super.cancelToken})
    : super(
        path: '/access/resource/type/MENU',
        method: HttpMethod.get,
        decoder: (body) => MenuTree(decodeList(body, MenuResource.fromJson)),
      );
}

class GetRouteScopesRequest extends ApiRequest<Set<String>> {
  GetRouteScopesRequest({required String alias, super.cancelToken})
    : super(
        path: '/access/resource/alias/scopes',
        method: HttpMethod.get,
        queryParameters: {'alias': alias},
        decoder: (body) {
          final data = envelopeData(body);
          return data is List
              ? data.map((s) => '$s'.toUpperCase()).toSet()
              : <String>{};
        },
      );
}
