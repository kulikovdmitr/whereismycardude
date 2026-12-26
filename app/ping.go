package app

import (
	"context"
	"whereismycar/gen"
)

func (h *handler) GetPing(ctx context.Context) (*gen.GetPingOK, error) {
	return &gen.GetPingOK{Status: "ok"}, nil
}
