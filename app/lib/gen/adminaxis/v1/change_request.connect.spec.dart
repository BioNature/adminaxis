//
//  Generated code. Do not modify.
//  source: adminaxis/v1/change_request.proto
//

import "package:connectrpc/connect.dart" as connect;
import "change_request.pb.dart" as adminaxisv1change_request;

/// ChangeRequestService handles requests to change one's own data that need
/// approval (docs/architektura/plan-backendu.md, section 7, "Zarządzanie
/// kontami i samoobsługa"): given name, surname and job title. A person has
/// at most one pending request. Someone with users.approve_changes approves
/// it (the change is then written to the directory) or rejects it; nobody
/// decides on their own request.
abstract final class ChangeRequestService {
  /// Fully-qualified name of the ChangeRequestService service.
  static const name = 'adminaxis.v1.ChangeRequestService';

  /// CreateChangeRequest submits a request for the caller's own account
  /// (permission self.request_changes).
  static const createChangeRequest = connect.Spec(
    '/$name/CreateChangeRequest',
    connect.StreamType.unary,
    adminaxisv1change_request.CreateChangeRequestRequest.new,
    adminaxisv1change_request.CreateChangeRequestResponse.new,
  );

  /// ListChangeRequests returns requests, newest first: all of them for
  /// someone with users.approve_changes, otherwise only the caller's own.
  static const listChangeRequests = connect.Spec(
    '/$name/ListChangeRequests',
    connect.StreamType.unary,
    adminaxisv1change_request.ListChangeRequestsRequest.new,
    adminaxisv1change_request.ListChangeRequestsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// ApproveChangeRequest writes the change to the directory
  /// (users.approve_changes).
  static const approveChangeRequest = connect.Spec(
    '/$name/ApproveChangeRequest',
    connect.StreamType.unary,
    adminaxisv1change_request.ApproveChangeRequestRequest.new,
    adminaxisv1change_request.ApproveChangeRequestResponse.new,
  );

  /// RejectChangeRequest closes the request without a change
  /// (users.approve_changes).
  static const rejectChangeRequest = connect.Spec(
    '/$name/RejectChangeRequest',
    connect.StreamType.unary,
    adminaxisv1change_request.RejectChangeRequestRequest.new,
    adminaxisv1change_request.RejectChangeRequestResponse.new,
  );

  /// CancelChangeRequest withdraws the caller's own pending request.
  static const cancelChangeRequest = connect.Spec(
    '/$name/CancelChangeRequest',
    connect.StreamType.unary,
    adminaxisv1change_request.CancelChangeRequestRequest.new,
    adminaxisv1change_request.CancelChangeRequestResponse.new,
  );
}
