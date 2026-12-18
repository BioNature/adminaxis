//
//  Generated code. Do not modify.
//  source: adminaxis/v1/system.proto
//

import "package:connectrpc/connect.dart" as connect;
import "system.pb.dart" as adminaxisv1system;

/// SystemService shows the state of the services AdminAxis runs in k3s (the
/// internal OpenLDAP and the database), for logged-in people with the
/// system.view permission. Repairs are not here: they stay on the server
/// ("sudo adminaxis ldap repair"), where they work even when the API does
/// not.
abstract final class SystemService {
  /// Fully-qualified name of the SystemService service.
  static const name = 'adminaxis.v1.SystemService';

  /// GetServiceStatus checks a service: where it runs and whether it works.
  static const getServiceStatus = connect.Spec(
    '/$name/GetServiceStatus',
    connect.StreamType.unary,
    adminaxisv1system.GetServiceStatusRequest.new,
    adminaxisv1system.GetServiceStatusResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// GetServiceLogs returns the last lines of a service's log.
  static const getServiceLogs = connect.Spec(
    '/$name/GetServiceLogs',
    connect.StreamType.unary,
    adminaxisv1system.GetServiceLogsRequest.new,
    adminaxisv1system.GetServiceLogsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );
}
