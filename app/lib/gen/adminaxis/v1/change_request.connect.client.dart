//
//  Generated code. Do not modify.
//  source: adminaxis/v1/change_request.proto
//

import "package:connectrpc/connect.dart" as connect;
import "change_request.pb.dart" as adminaxisv1change_request;
import "change_request.connect.spec.dart" as specs;

/// ChangeRequestService handles requests to change one's own data that need
/// approval (docs/architektura/plan-backendu.md, section 7, "Zarządzanie
/// kontami i samoobsługa"): given name, surname and job title. A person has
/// at most one pending request. Someone with users.approve_changes approves
/// it (the change is then written to the directory) or rejects it; nobody
/// decides on their own request.
extension type ChangeRequestServiceClient (connect.Transport _transport) {
  /// CreateChangeRequest submits a request for the caller's own account
  /// (permission self.request_changes).
  Future<adminaxisv1change_request.CreateChangeRequestResponse> createChangeRequest(
    adminaxisv1change_request.CreateChangeRequestRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ChangeRequestService.createChangeRequest,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ListChangeRequests returns requests, newest first: all of them for
  /// someone with users.approve_changes, otherwise only the caller's own.
  Future<adminaxisv1change_request.ListChangeRequestsResponse> listChangeRequests(
    adminaxisv1change_request.ListChangeRequestsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ChangeRequestService.listChangeRequests,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ApproveChangeRequest writes the change to the directory
  /// (users.approve_changes).
  Future<adminaxisv1change_request.ApproveChangeRequestResponse> approveChangeRequest(
    adminaxisv1change_request.ApproveChangeRequestRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ChangeRequestService.approveChangeRequest,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RejectChangeRequest closes the request without a change
  /// (users.approve_changes).
  Future<adminaxisv1change_request.RejectChangeRequestResponse> rejectChangeRequest(
    adminaxisv1change_request.RejectChangeRequestRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ChangeRequestService.rejectChangeRequest,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CancelChangeRequest withdraws the caller's own pending request.
  Future<adminaxisv1change_request.CancelChangeRequestResponse> cancelChangeRequest(
    adminaxisv1change_request.CancelChangeRequestRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ChangeRequestService.cancelChangeRequest,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
