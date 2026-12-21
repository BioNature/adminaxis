// This is a generated file - do not edit.
//
// Generated from adminaxis/v1/certificate.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart'
    as $0;

import 'certificate.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'certificate.pbenum.dart';

class CertificateAuthority extends $pb.GeneratedMessage {
  factory CertificateAuthority({
    CertificateAuthorityState? state,
    $core.String? domain,
    $core.String? directoryDomain,
    $core.String? rootCertPem,
    $core.String? rootFingerprint,
    $0.Timestamp? rootExpireTime,
    $0.Timestamp? intermediateExpireTime,
    $core.String? initializedBy,
    $0.Timestamp? initializeTime,
    $0.Timestamp? activateTime,
    $core.String? serviceError,
    ServerCertificate? panelCertificate,
  }) {
    final result = CertificateAuthority._();
    if (state != null) result.state = state;
    if (domain != null) result.domain = domain;
    if (directoryDomain != null) result.directoryDomain = directoryDomain;
    if (rootCertPem != null) result.rootCertPem = rootCertPem;
    if (rootFingerprint != null) result.rootFingerprint = rootFingerprint;
    if (rootExpireTime != null) result.rootExpireTime = rootExpireTime;
    if (intermediateExpireTime != null)
      result.intermediateExpireTime = intermediateExpireTime;
    if (initializedBy != null) result.initializedBy = initializedBy;
    if (initializeTime != null) result.initializeTime = initializeTime;
    if (activateTime != null) result.activateTime = activateTime;
    if (serviceError != null) result.serviceError = serviceError;
    if (panelCertificate != null) result.panelCertificate = panelCertificate;
    return result;
  }

  CertificateAuthority._();

  factory CertificateAuthority.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CertificateAuthority()..mergeFromBuffer(data, registry);
  factory CertificateAuthority.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CertificateAuthority()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CertificateAuthority',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: CertificateAuthority.$_createMessage)
    ..aE<CertificateAuthorityState>(1, _omitFieldNames ? '' : 'state',
        enumValues: CertificateAuthorityState.values)
    ..aOS(2, _omitFieldNames ? '' : 'domain')
    ..aOS(3, _omitFieldNames ? '' : 'directoryDomain')
    ..aOS(4, _omitFieldNames ? '' : 'rootCertPem')
    ..aOS(5, _omitFieldNames ? '' : 'rootFingerprint')
    ..aOM<$0.Timestamp>(6, _omitFieldNames ? '' : 'rootExpireTime',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aOM<$0.Timestamp>(7, _omitFieldNames ? '' : 'intermediateExpireTime',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aOS(8, _omitFieldNames ? '' : 'initializedBy')
    ..aOM<$0.Timestamp>(9, _omitFieldNames ? '' : 'initializeTime',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aOM<$0.Timestamp>(10, _omitFieldNames ? '' : 'activateTime',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aOS(11, _omitFieldNames ? '' : 'serviceError')
    ..aOM<ServerCertificate>(12, _omitFieldNames ? '' : 'panelCertificate',
        subBuilder: ServerCertificate.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CertificateAuthority clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CertificateAuthority copyWith(void Function(CertificateAuthority) updates) =>
      super.copyWith((message) => updates(message as CertificateAuthority))
          as CertificateAuthority;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CertificateAuthority() / CertificateAuthority.new instead')
  static CertificateAuthority create() => CertificateAuthority._();
  static $pb.GeneratedMessage $_createMessage() => CertificateAuthority._();
  @$core.override
  CertificateAuthority createEmptyInstance() => CertificateAuthority._();
  @$core.pragma('dart2js:noInline')
  static CertificateAuthority getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CertificateAuthority>(
          CertificateAuthority.$_createMessage);
  static CertificateAuthority? _defaultInstance;

  @$pb.TagNumber(1)
  CertificateAuthorityState get state => $_getN(0);
  @$pb.TagNumber(1)
  set state(CertificateAuthorityState value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasState() => $_has(0);
  @$pb.TagNumber(1)
  void clearState() => $_clearField(1);

  /// The company domain the CA issues names in, e.g. "firma.lan" (pending
  /// or active).
  @$pb.TagNumber(2)
  $core.String get domain => $_getSZ(1);
  @$pb.TagNumber(2)
  set domain($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDomain() => $_has(1);
  @$pb.TagNumber(2)
  void clearDomain() => $_clearField(2);

  /// The domain to initialize with: the Active Directory domain in mode 2
  /// (then no other is accepted), empty otherwise.
  @$pb.TagNumber(3)
  $core.String get directoryDomain => $_getSZ(2);
  @$pb.TagNumber(3)
  set directoryDomain($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDirectoryDomain() => $_has(2);
  @$pb.TagNumber(3)
  void clearDirectoryDomain() => $_clearField(3);

  /// Pending or active: the root certificate (PEM), its SHA-256 fingerprint
  /// (hex, upper case) and validity.
  @$pb.TagNumber(4)
  $core.String get rootCertPem => $_getSZ(3);
  @$pb.TagNumber(4)
  set rootCertPem($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRootCertPem() => $_has(3);
  @$pb.TagNumber(4)
  void clearRootCertPem() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get rootFingerprint => $_getSZ(4);
  @$pb.TagNumber(5)
  set rootFingerprint($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasRootFingerprint() => $_has(4);
  @$pb.TagNumber(5)
  void clearRootFingerprint() => $_clearField(5);

  @$pb.TagNumber(6)
  $0.Timestamp get rootExpireTime => $_getN(5);
  @$pb.TagNumber(6)
  set rootExpireTime($0.Timestamp value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasRootExpireTime() => $_has(5);
  @$pb.TagNumber(6)
  void clearRootExpireTime() => $_clearField(6);
  @$pb.TagNumber(6)
  $0.Timestamp ensureRootExpireTime() => $_ensure(5);

  @$pb.TagNumber(7)
  $0.Timestamp get intermediateExpireTime => $_getN(6);
  @$pb.TagNumber(7)
  set intermediateExpireTime($0.Timestamp value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasIntermediateExpireTime() => $_has(6);
  @$pb.TagNumber(7)
  void clearIntermediateExpireTime() => $_clearField(7);
  @$pb.TagNumber(7)
  $0.Timestamp ensureIntermediateExpireTime() => $_ensure(6);

  /// Who initialized it and when; when it was confirmed.
  @$pb.TagNumber(8)
  $core.String get initializedBy => $_getSZ(7);
  @$pb.TagNumber(8)
  set initializedBy($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasInitializedBy() => $_has(7);
  @$pb.TagNumber(8)
  void clearInitializedBy() => $_clearField(8);

  @$pb.TagNumber(9)
  $0.Timestamp get initializeTime => $_getN(8);
  @$pb.TagNumber(9)
  set initializeTime($0.Timestamp value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasInitializeTime() => $_has(8);
  @$pb.TagNumber(9)
  void clearInitializeTime() => $_clearField(9);
  @$pb.TagNumber(9)
  $0.Timestamp ensureInitializeTime() => $_ensure(8);

  @$pb.TagNumber(10)
  $0.Timestamp get activateTime => $_getN(9);
  @$pb.TagNumber(10)
  set activateTime($0.Timestamp value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasActivateTime() => $_has(9);
  @$pb.TagNumber(10)
  void clearActivateTime() => $_clearField(10);
  @$pb.TagNumber(10)
  $0.Timestamp ensureActivateTime() => $_ensure(9);

  /// Active: empty while step-ca answers, otherwise what is wrong.
  @$pb.TagNumber(11)
  $core.String get serviceError => $_getSZ(10);
  @$pb.TagNumber(11)
  set serviceError($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasServiceError() => $_has(10);
  @$pb.TagNumber(11)
  void clearServiceError() => $_clearField(11);

  /// The Control Plane's own HTTPS certificate (the panel's).
  @$pb.TagNumber(12)
  ServerCertificate get panelCertificate => $_getN(11);
  @$pb.TagNumber(12)
  set panelCertificate(ServerCertificate value) => $_setField(12, value);
  @$pb.TagNumber(12)
  $core.bool hasPanelCertificate() => $_has(11);
  @$pb.TagNumber(12)
  void clearPanelCertificate() => $_clearField(12);
  @$pb.TagNumber(12)
  ServerCertificate ensurePanelCertificate() => $_ensure(11);
}

/// ServerCertificate describes a certificate a server presents.
class ServerCertificate extends $pb.GeneratedMessage {
  factory ServerCertificate({
    $core.Iterable<$core.String>? dnsNames,
    $core.Iterable<$core.String>? ipAddresses,
    $0.Timestamp? expireTime,
    $core.bool? issuedByAuthority,
    $core.String? error,
  }) {
    final result = ServerCertificate._();
    if (dnsNames != null) result.dnsNames.addAll(dnsNames);
    if (ipAddresses != null) result.ipAddresses.addAll(ipAddresses);
    if (expireTime != null) result.expireTime = expireTime;
    if (issuedByAuthority != null) result.issuedByAuthority = issuedByAuthority;
    if (error != null) result.error = error;
    return result;
  }

  ServerCertificate._();

  factory ServerCertificate.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ServerCertificate()..mergeFromBuffer(data, registry);
  factory ServerCertificate.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ServerCertificate()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ServerCertificate',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ServerCertificate.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'dnsNames')
    ..pPS(2, _omitFieldNames ? '' : 'ipAddresses')
    ..aOM<$0.Timestamp>(3, _omitFieldNames ? '' : 'expireTime',
        subBuilder: $0.Timestamp.$_createMessage)
    ..aOB(4, _omitFieldNames ? '' : 'issuedByAuthority')
    ..aOS(5, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServerCertificate clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServerCertificate copyWith(void Function(ServerCertificate) updates) =>
      super.copyWith((message) => updates(message as ServerCertificate))
          as ServerCertificate;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ServerCertificate() / ServerCertificate.new instead')
  static ServerCertificate create() => ServerCertificate._();
  static $pb.GeneratedMessage $_createMessage() => ServerCertificate._();
  @$core.override
  ServerCertificate createEmptyInstance() => ServerCertificate._();
  @$core.pragma('dart2js:noInline')
  static ServerCertificate getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ServerCertificate>(
          ServerCertificate.$_createMessage);
  static ServerCertificate? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get dnsNames => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get ipAddresses => $_getList(1);

  @$pb.TagNumber(3)
  $0.Timestamp get expireTime => $_getN(2);
  @$pb.TagNumber(3)
  set expireTime($0.Timestamp value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasExpireTime() => $_has(2);
  @$pb.TagNumber(3)
  void clearExpireTime() => $_clearField(3);
  @$pb.TagNumber(3)
  $0.Timestamp ensureExpireTime() => $_ensure(2);

  /// Issued by this CA (false: the temporary self-signed one).
  @$pb.TagNumber(4)
  $core.bool get issuedByAuthority => $_getBF(3);
  @$pb.TagNumber(4)
  set issuedByAuthority($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIssuedByAuthority() => $_has(3);
  @$pb.TagNumber(4)
  void clearIssuedByAuthority() => $_clearField(4);

  /// The last attempt to get or renew it failed: why. Empty otherwise.
  @$pb.TagNumber(5)
  $core.String get error => $_getSZ(4);
  @$pb.TagNumber(5)
  set error($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasError() => $_has(4);
  @$pb.TagNumber(5)
  void clearError() => $_clearField(5);
}

class GetCertificateAuthorityRequest extends $pb.GeneratedMessage {
  factory GetCertificateAuthorityRequest() =>
      GetCertificateAuthorityRequest._();

  GetCertificateAuthorityRequest._();

  factory GetCertificateAuthorityRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetCertificateAuthorityRequest()..mergeFromBuffer(data, registry);
  factory GetCertificateAuthorityRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetCertificateAuthorityRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetCertificateAuthorityRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: GetCertificateAuthorityRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetCertificateAuthorityRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetCertificateAuthorityRequest copyWith(
          void Function(GetCertificateAuthorityRequest) updates) =>
      super.copyWith(
              (message) => updates(message as GetCertificateAuthorityRequest))
          as GetCertificateAuthorityRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetCertificateAuthorityRequest() / GetCertificateAuthorityRequest.new instead')
  static GetCertificateAuthorityRequest create() =>
      GetCertificateAuthorityRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetCertificateAuthorityRequest._();
  @$core.override
  GetCertificateAuthorityRequest createEmptyInstance() =>
      GetCertificateAuthorityRequest._();
  @$core.pragma('dart2js:noInline')
  static GetCertificateAuthorityRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetCertificateAuthorityRequest>(
          GetCertificateAuthorityRequest.$_createMessage);
  static GetCertificateAuthorityRequest? _defaultInstance;
}

class GetCertificateAuthorityResponse extends $pb.GeneratedMessage {
  factory GetCertificateAuthorityResponse({
    CertificateAuthority? authority,
  }) {
    final result = GetCertificateAuthorityResponse._();
    if (authority != null) result.authority = authority;
    return result;
  }

  GetCertificateAuthorityResponse._();

  factory GetCertificateAuthorityResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetCertificateAuthorityResponse()..mergeFromBuffer(data, registry);
  factory GetCertificateAuthorityResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetCertificateAuthorityResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetCertificateAuthorityResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: GetCertificateAuthorityResponse.$_createMessage)
    ..aOM<CertificateAuthority>(1, _omitFieldNames ? '' : 'authority',
        subBuilder: CertificateAuthority.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetCertificateAuthorityResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetCertificateAuthorityResponse copyWith(
          void Function(GetCertificateAuthorityResponse) updates) =>
      super.copyWith(
              (message) => updates(message as GetCertificateAuthorityResponse))
          as GetCertificateAuthorityResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetCertificateAuthorityResponse() / GetCertificateAuthorityResponse.new instead')
  static GetCertificateAuthorityResponse create() =>
      GetCertificateAuthorityResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetCertificateAuthorityResponse._();
  @$core.override
  GetCertificateAuthorityResponse createEmptyInstance() =>
      GetCertificateAuthorityResponse._();
  @$core.pragma('dart2js:noInline')
  static GetCertificateAuthorityResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetCertificateAuthorityResponse>(
          GetCertificateAuthorityResponse.$_createMessage);
  static GetCertificateAuthorityResponse? _defaultInstance;

  @$pb.TagNumber(1)
  CertificateAuthority get authority => $_getN(0);
  @$pb.TagNumber(1)
  set authority(CertificateAuthority value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasAuthority() => $_has(0);
  @$pb.TagNumber(1)
  void clearAuthority() => $_clearField(1);
  @$pb.TagNumber(1)
  CertificateAuthority ensureAuthority() => $_ensure(0);
}

class InitializeCertificateAuthorityRequest extends $pb.GeneratedMessage {
  factory InitializeCertificateAuthorityRequest({
    $core.String? domain,
    $core.String? rootKeyPassword,
  }) {
    final result = InitializeCertificateAuthorityRequest._();
    if (domain != null) result.domain = domain;
    if (rootKeyPassword != null) result.rootKeyPassword = rootKeyPassword;
    return result;
  }

  InitializeCertificateAuthorityRequest._();

  factory InitializeCertificateAuthorityRequest.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InitializeCertificateAuthorityRequest()..mergeFromBuffer(data, registry);
  factory InitializeCertificateAuthorityRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InitializeCertificateAuthorityRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'InitializeCertificateAuthorityRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance:
          InitializeCertificateAuthorityRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'domain')
    ..aOS(2, _omitFieldNames ? '' : 'rootKeyPassword')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InitializeCertificateAuthorityRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InitializeCertificateAuthorityRequest copyWith(
          void Function(InitializeCertificateAuthorityRequest) updates) =>
      super.copyWith((message) =>
              updates(message as InitializeCertificateAuthorityRequest))
          as InitializeCertificateAuthorityRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use InitializeCertificateAuthorityRequest() / InitializeCertificateAuthorityRequest.new instead')
  static InitializeCertificateAuthorityRequest create() =>
      InitializeCertificateAuthorityRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      InitializeCertificateAuthorityRequest._();
  @$core.override
  InitializeCertificateAuthorityRequest createEmptyInstance() =>
      InitializeCertificateAuthorityRequest._();
  @$core.pragma('dart2js:noInline')
  static InitializeCertificateAuthorityRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              InitializeCertificateAuthorityRequest>(
          InitializeCertificateAuthorityRequest.$_createMessage);
  static InitializeCertificateAuthorityRequest? _defaultInstance;

  /// The company domain, e.g. "firma.lan". In mode 2 it must be the Active
  /// Directory domain; empty takes it.
  @$pb.TagNumber(1)
  $core.String get domain => $_getSZ(0);
  @$pb.TagNumber(1)
  set domain($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDomain() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomain() => $_clearField(1);

  /// Encrypts the root key that is handed over; at least 12 characters.
  /// Never stored.
  @$pb.TagNumber(2)
  $core.String get rootKeyPassword => $_getSZ(1);
  @$pb.TagNumber(2)
  set rootKeyPassword($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRootKeyPassword() => $_has(1);
  @$pb.TagNumber(2)
  void clearRootKeyPassword() => $_clearField(2);
}

class InitializeCertificateAuthorityResponse extends $pb.GeneratedMessage {
  factory InitializeCertificateAuthorityResponse({
    CertificateAuthority? authority,
    $core.String? rootKeyPem,
    $core.String? rootKeyFileName,
  }) {
    final result = InitializeCertificateAuthorityResponse._();
    if (authority != null) result.authority = authority;
    if (rootKeyPem != null) result.rootKeyPem = rootKeyPem;
    if (rootKeyFileName != null) result.rootKeyFileName = rootKeyFileName;
    return result;
  }

  InitializeCertificateAuthorityResponse._();

  factory InitializeCertificateAuthorityResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InitializeCertificateAuthorityResponse()..mergeFromBuffer(data, registry);
  factory InitializeCertificateAuthorityResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InitializeCertificateAuthorityResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'InitializeCertificateAuthorityResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance:
          InitializeCertificateAuthorityResponse.$_createMessage)
    ..aOM<CertificateAuthority>(1, _omitFieldNames ? '' : 'authority',
        subBuilder: CertificateAuthority.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'rootKeyPem')
    ..aOS(3, _omitFieldNames ? '' : 'rootKeyFileName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InitializeCertificateAuthorityResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InitializeCertificateAuthorityResponse copyWith(
          void Function(InitializeCertificateAuthorityResponse) updates) =>
      super.copyWith((message) =>
              updates(message as InitializeCertificateAuthorityResponse))
          as InitializeCertificateAuthorityResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use InitializeCertificateAuthorityResponse() / InitializeCertificateAuthorityResponse.new instead')
  static InitializeCertificateAuthorityResponse create() =>
      InitializeCertificateAuthorityResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      InitializeCertificateAuthorityResponse._();
  @$core.override
  InitializeCertificateAuthorityResponse createEmptyInstance() =>
      InitializeCertificateAuthorityResponse._();
  @$core.pragma('dart2js:noInline')
  static InitializeCertificateAuthorityResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              InitializeCertificateAuthorityResponse>(
          InitializeCertificateAuthorityResponse.$_createMessage);
  static InitializeCertificateAuthorityResponse? _defaultInstance;

  @$pb.TagNumber(1)
  CertificateAuthority get authority => $_getN(0);
  @$pb.TagNumber(1)
  set authority(CertificateAuthority value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasAuthority() => $_has(0);
  @$pb.TagNumber(1)
  void clearAuthority() => $_clearField(1);
  @$pb.TagNumber(1)
  CertificateAuthority ensureAuthority() => $_ensure(0);

  /// The root private key, PEM, encrypted with root_key_password (PKCS#8,
  /// AES-256). Given only here: save it offline.
  @$pb.TagNumber(2)
  $core.String get rootKeyPem => $_getSZ(1);
  @$pb.TagNumber(2)
  set rootKeyPem($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRootKeyPem() => $_has(1);
  @$pb.TagNumber(2)
  void clearRootKeyPem() => $_clearField(2);

  /// Suggested file name, e.g. "firma.lan-root-ca.key".
  @$pb.TagNumber(3)
  $core.String get rootKeyFileName => $_getSZ(2);
  @$pb.TagNumber(3)
  set rootKeyFileName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRootKeyFileName() => $_has(2);
  @$pb.TagNumber(3)
  void clearRootKeyFileName() => $_clearField(3);
}

class ConfirmCertificateAuthorityRequest extends $pb.GeneratedMessage {
  factory ConfirmCertificateAuthorityRequest({
    $core.String? rootKeyPem,
    $core.String? rootKeyPassword,
  }) {
    final result = ConfirmCertificateAuthorityRequest._();
    if (rootKeyPem != null) result.rootKeyPem = rootKeyPem;
    if (rootKeyPassword != null) result.rootKeyPassword = rootKeyPassword;
    return result;
  }

  ConfirmCertificateAuthorityRequest._();

  factory ConfirmCertificateAuthorityRequest.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmCertificateAuthorityRequest()..mergeFromBuffer(data, registry);
  factory ConfirmCertificateAuthorityRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmCertificateAuthorityRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmCertificateAuthorityRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ConfirmCertificateAuthorityRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'rootKeyPem')
    ..aOS(2, _omitFieldNames ? '' : 'rootKeyPassword')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmCertificateAuthorityRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmCertificateAuthorityRequest copyWith(
          void Function(ConfirmCertificateAuthorityRequest) updates) =>
      super.copyWith((message) =>
              updates(message as ConfirmCertificateAuthorityRequest))
          as ConfirmCertificateAuthorityRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfirmCertificateAuthorityRequest() / ConfirmCertificateAuthorityRequest.new instead')
  static ConfirmCertificateAuthorityRequest create() =>
      ConfirmCertificateAuthorityRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ConfirmCertificateAuthorityRequest._();
  @$core.override
  ConfirmCertificateAuthorityRequest createEmptyInstance() =>
      ConfirmCertificateAuthorityRequest._();
  @$core.pragma('dart2js:noInline')
  static ConfirmCertificateAuthorityRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfirmCertificateAuthorityRequest>(
          ConfirmCertificateAuthorityRequest.$_createMessage);
  static ConfirmCertificateAuthorityRequest? _defaultInstance;

  /// The saved root key file and its password.
  @$pb.TagNumber(1)
  $core.String get rootKeyPem => $_getSZ(0);
  @$pb.TagNumber(1)
  set rootKeyPem($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRootKeyPem() => $_has(0);
  @$pb.TagNumber(1)
  void clearRootKeyPem() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get rootKeyPassword => $_getSZ(1);
  @$pb.TagNumber(2)
  set rootKeyPassword($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRootKeyPassword() => $_has(1);
  @$pb.TagNumber(2)
  void clearRootKeyPassword() => $_clearField(2);
}

class ConfirmCertificateAuthorityResponse extends $pb.GeneratedMessage {
  factory ConfirmCertificateAuthorityResponse({
    CertificateAuthority? authority,
  }) {
    final result = ConfirmCertificateAuthorityResponse._();
    if (authority != null) result.authority = authority;
    return result;
  }

  ConfirmCertificateAuthorityResponse._();

  factory ConfirmCertificateAuthorityResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmCertificateAuthorityResponse()..mergeFromBuffer(data, registry);
  factory ConfirmCertificateAuthorityResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmCertificateAuthorityResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmCertificateAuthorityResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: ConfirmCertificateAuthorityResponse.$_createMessage)
    ..aOM<CertificateAuthority>(1, _omitFieldNames ? '' : 'authority',
        subBuilder: CertificateAuthority.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmCertificateAuthorityResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmCertificateAuthorityResponse copyWith(
          void Function(ConfirmCertificateAuthorityResponse) updates) =>
      super.copyWith((message) =>
              updates(message as ConfirmCertificateAuthorityResponse))
          as ConfirmCertificateAuthorityResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfirmCertificateAuthorityResponse() / ConfirmCertificateAuthorityResponse.new instead')
  static ConfirmCertificateAuthorityResponse create() =>
      ConfirmCertificateAuthorityResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ConfirmCertificateAuthorityResponse._();
  @$core.override
  ConfirmCertificateAuthorityResponse createEmptyInstance() =>
      ConfirmCertificateAuthorityResponse._();
  @$core.pragma('dart2js:noInline')
  static ConfirmCertificateAuthorityResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              ConfirmCertificateAuthorityResponse>(
          ConfirmCertificateAuthorityResponse.$_createMessage);
  static ConfirmCertificateAuthorityResponse? _defaultInstance;

  @$pb.TagNumber(1)
  CertificateAuthority get authority => $_getN(0);
  @$pb.TagNumber(1)
  set authority(CertificateAuthority value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasAuthority() => $_has(0);
  @$pb.TagNumber(1)
  void clearAuthority() => $_clearField(1);
  @$pb.TagNumber(1)
  CertificateAuthority ensureAuthority() => $_ensure(0);
}

class CancelCertificateAuthorityRequest extends $pb.GeneratedMessage {
  factory CancelCertificateAuthorityRequest() =>
      CancelCertificateAuthorityRequest._();

  CancelCertificateAuthorityRequest._();

  factory CancelCertificateAuthorityRequest.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelCertificateAuthorityRequest()..mergeFromBuffer(data, registry);
  factory CancelCertificateAuthorityRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelCertificateAuthorityRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CancelCertificateAuthorityRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: CancelCertificateAuthorityRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelCertificateAuthorityRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelCertificateAuthorityRequest copyWith(
          void Function(CancelCertificateAuthorityRequest) updates) =>
      super.copyWith((message) =>
              updates(message as CancelCertificateAuthorityRequest))
          as CancelCertificateAuthorityRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CancelCertificateAuthorityRequest() / CancelCertificateAuthorityRequest.new instead')
  static CancelCertificateAuthorityRequest create() =>
      CancelCertificateAuthorityRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      CancelCertificateAuthorityRequest._();
  @$core.override
  CancelCertificateAuthorityRequest createEmptyInstance() =>
      CancelCertificateAuthorityRequest._();
  @$core.pragma('dart2js:noInline')
  static CancelCertificateAuthorityRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CancelCertificateAuthorityRequest>(
          CancelCertificateAuthorityRequest.$_createMessage);
  static CancelCertificateAuthorityRequest? _defaultInstance;
}

class CancelCertificateAuthorityResponse extends $pb.GeneratedMessage {
  factory CancelCertificateAuthorityResponse({
    CertificateAuthority? authority,
  }) {
    final result = CancelCertificateAuthorityResponse._();
    if (authority != null) result.authority = authority;
    return result;
  }

  CancelCertificateAuthorityResponse._();

  factory CancelCertificateAuthorityResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelCertificateAuthorityResponse()..mergeFromBuffer(data, registry);
  factory CancelCertificateAuthorityResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelCertificateAuthorityResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CancelCertificateAuthorityResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'adminaxis.v1'),
      createEmptyInstance: CancelCertificateAuthorityResponse.$_createMessage)
    ..aOM<CertificateAuthority>(1, _omitFieldNames ? '' : 'authority',
        subBuilder: CertificateAuthority.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelCertificateAuthorityResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelCertificateAuthorityResponse copyWith(
          void Function(CancelCertificateAuthorityResponse) updates) =>
      super.copyWith((message) =>
              updates(message as CancelCertificateAuthorityResponse))
          as CancelCertificateAuthorityResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CancelCertificateAuthorityResponse() / CancelCertificateAuthorityResponse.new instead')
  static CancelCertificateAuthorityResponse create() =>
      CancelCertificateAuthorityResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CancelCertificateAuthorityResponse._();
  @$core.override
  CancelCertificateAuthorityResponse createEmptyInstance() =>
      CancelCertificateAuthorityResponse._();
  @$core.pragma('dart2js:noInline')
  static CancelCertificateAuthorityResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CancelCertificateAuthorityResponse>(
          CancelCertificateAuthorityResponse.$_createMessage);
  static CancelCertificateAuthorityResponse? _defaultInstance;

  @$pb.TagNumber(1)
  CertificateAuthority get authority => $_getN(0);
  @$pb.TagNumber(1)
  set authority(CertificateAuthority value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasAuthority() => $_has(0);
  @$pb.TagNumber(1)
  void clearAuthority() => $_clearField(1);
  @$pb.TagNumber(1)
  CertificateAuthority ensureAuthority() => $_ensure(0);
}

/// CertificateService is the company certificate authority (step-ca in k3s):
/// a root CA whose private key is kept offline by the administrator and an
/// intermediate CA that issues certificates for names in the company domain.
///
/// Initializing is account 0's and takes two steps:
/// InitializeCertificateAuthority creates both CAs and hands over the root
/// key (encrypted with the administrator's password) once; the server does
/// not keep it. ConfirmCertificateAuthority takes the saved file back with
/// its password: only when it matches does the CA start working, so the key
/// is not lost on the first day.
class CertificateServiceApi {
  final $pb.RpcClient _client;

  CertificateServiceApi(this._client);

  /// GetCertificateAuthority returns the state of the CA and its root
  /// certificate (to install on computers). Any signed-in person.
  $async.Future<GetCertificateAuthorityResponse> getCertificateAuthority(
          $pb.ClientContext? ctx, GetCertificateAuthorityRequest request) =>
      _client.invoke<GetCertificateAuthorityResponse>(
          ctx,
          'CertificateService',
          'GetCertificateAuthority',
          request,
          GetCertificateAuthorityResponse());

  /// InitializeCertificateAuthority creates the root and the intermediate
  /// CA (SuperAdmin only). Allowed until the CA is active; a pending
  /// initialization is replaced.
  $async.Future<InitializeCertificateAuthorityResponse>
      initializeCertificateAuthority($pb.ClientContext? ctx,
              InitializeCertificateAuthorityRequest request) =>
          _client.invoke<InitializeCertificateAuthorityResponse>(
              ctx,
              'CertificateService',
              'InitializeCertificateAuthority',
              request,
              InitializeCertificateAuthorityResponse());

  /// ConfirmCertificateAuthority checks the saved root key and starts the
  /// CA: step-ca is deployed and the Control Plane gets its HTTPS
  /// certificate from it (SuperAdmin only).
  $async.Future<ConfirmCertificateAuthorityResponse>
      confirmCertificateAuthority($pb.ClientContext? ctx,
              ConfirmCertificateAuthorityRequest request) =>
          _client.invoke<ConfirmCertificateAuthorityResponse>(
              ctx,
              'CertificateService',
              'ConfirmCertificateAuthority',
              request,
              ConfirmCertificateAuthorityResponse());

  /// CancelCertificateAuthority drops a pending initialization (SuperAdmin
  /// only). An active CA cannot be removed here.
  $async.Future<CancelCertificateAuthorityResponse> cancelCertificateAuthority(
          $pb.ClientContext? ctx, CancelCertificateAuthorityRequest request) =>
      _client.invoke<CancelCertificateAuthorityResponse>(
          ctx,
          'CertificateService',
          'CancelCertificateAuthority',
          request,
          CancelCertificateAuthorityResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
