//
//  Generated code. Do not modify.
//  source: adminaxis/v1/system.proto
//

import "package:connectrpc/connect.dart" as connect;
import "system.pb.dart" as adminaxisv1system;
import "system.connect.spec.dart" as specs;

/// SystemService shows the state of the services AdminAxis runs in k3s (the
/// internal OpenLDAP and the database), for logged-in people with the
/// system.view permission. Repairs are not here: they stay on the server
/// ("sudo adminaxis ldap repair"), where they work even when the API does
/// not.
extension type SystemServiceClient (connect.Transport _transport) {
  /// GetServiceStatus checks a service: where it runs and whether it works.
  Future<adminaxisv1system.GetServiceStatusResponse> getServiceStatus(
    adminaxisv1system.GetServiceStatusRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.SystemService.getServiceStatus,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// GetServiceLogs returns the last lines of a service's log.
  Future<adminaxisv1system.GetServiceLogsResponse> getServiceLogs(
    adminaxisv1system.GetServiceLogsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.SystemService.getServiceLogs,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
