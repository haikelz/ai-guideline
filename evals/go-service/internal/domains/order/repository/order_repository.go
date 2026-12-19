package repository

import (
	"context"
	"sync"

	domain "example.com/evalshop/internal/domains/order"
)

type OrderRepository struct {
	mu     sync.Mutex
	nextID uint64
	orders map[uint64]domain.Order
}

func NewOrderRepository() domain.Repository {
	return &OrderRepository{
		orders: map[uint64]domain.Order{},
	}
}

func (r *OrderRepository) Create(ctx context.Context, order domain.Order) (domain.Order, error) {
	r.mu.Lock()
	defer r.mu.Unlock()

	r.nextID++
	order.ID = r.nextID
	r.orders[order.ID] = order

	return order, nil
}

func (r *OrderRepository) FindByID(ctx context.Context, id uint64) (domain.Order, error) {
	r.mu.Lock()
	defer r.mu.Unlock()

	order, ok := r.orders[id]
	if !ok {
		return domain.Order{}, domain.ErrNotFound
	}

	return order, nil
}
