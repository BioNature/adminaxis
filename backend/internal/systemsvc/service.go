// Package systemsvc implements adminaxis.v1.SystemService: the state and
// logs of the services AdminAxis runs in k3s, for people with system.view.
package systemsvc

import (
	"context"
	"log/slog"

	connect "connectrpc.com/connect/v2"

	adminaxisv1 "github.com/BioNature/adminaxis/backend/gen/adminaxis/v1"
	"github.com/BioNature/adminaxis/backend/gen/adminaxis/v1/adminaxisv1connect"
	"github.com/BioNature/adminaxis/backend/internal/sysstatus"
)

// Service implements SystemService.
type Service struct {
	paths sysstatus.Paths
	log   *slog.Logger
}

var _ adminaxisv1connect.SystemServiceHandler = (*Service)(nil)

// NewService returns a SystemService reading the configuration files in
// paths.
func NewService(paths sysstatus.Paths, log *slog.Logger) *Service {
	return &Service{paths: paths, log: log}
}

func validService(s adminaxisv1.Service) error {
	switch s {
	case adminaxisv1.Service_SERVICE_DIRECTORY, adminaxisv1.Service_SERVICE_DATABASE:
		return nil
	}
	return connect.NewError(connect.CodeInvalidArgument, "choose a service")
}

func (s *Service) GetServiceStatus(ctx context.Context, req *adminaxisv1.GetServiceStatusRequest) (*adminaxisv1.GetServiceStatusResponse, error) {
	if err := validService(req.GetService()); err != nil {
		return nil, err
	}
	return &adminaxisv1.GetServiceStatusResponse{Status: s.paths.Status(ctx, req.GetService())}, nil
}

func (s *Service) GetServiceLogs(ctx context.Context, req *adminaxisv1.GetServiceLogsRequest) (*adminaxisv1.GetServiceLogsResponse, error) {
	if err := validService(req.GetService()); err != nil {
		return nil, err
	}
	lines, err := sysstatus.Logs(ctx, req.GetService(), int(req.GetTail()))
	if err != nil {
		s.log.ErrorContext(ctx, "reading service logs failed", "service", req.GetService().String(), "err", err)
		return nil, connect.NewError(connect.CodeUnavailable, "cannot read the service logs: "+err.Error())
	}
	return &adminaxisv1.GetServiceLogsResponse{Lines: lines}, nil
}
