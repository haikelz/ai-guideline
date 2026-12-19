package order

import "context"

type Usecase interface {
	Create(ctx context.Context, req DtoCreateRequest) (Order, error)
	Get(ctx context.Context, id uint64) (Order, error)
}
