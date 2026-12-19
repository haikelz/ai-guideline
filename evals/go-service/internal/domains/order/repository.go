package order

import "context"

type Repository interface {
	Create(ctx context.Context, order Order) (Order, error)
	FindByID(ctx context.Context, id uint64) (Order, error)
}
