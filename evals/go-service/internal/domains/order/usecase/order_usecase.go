package usecase

import (
	"context"
	"fmt"

	domain "example.com/evalshop/internal/domains/order"
)

type OrderUsecase struct {
	Repo domain.Repository
}

func NewOrderUsecase(repo domain.Repository) domain.Usecase {
	return &OrderUsecase{
		Repo: repo,
	}
}

func (u *OrderUsecase) Create(ctx context.Context, req domain.DtoCreateRequest) (domain.Order, error) {
	if req.Amount <= 0 {
		return domain.Order{}, domain.ErrInvalidAmount
	}

	order, err := u.Repo.Create(ctx, domain.Order{
		Amount: req.Amount,
		Status: domain.StatusDraft,
	})
	if err != nil {
		return domain.Order{}, fmt.Errorf("create order: %w", err)
	}

	return order, nil
}

func (u *OrderUsecase) Get(ctx context.Context, id uint64) (domain.Order, error) {
	return u.Repo.FindByID(ctx, id)
}
