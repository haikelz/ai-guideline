package usecase_test

import (
	"context"
	"errors"
	"testing"

	domain "example.com/evalshop/internal/domains/order"
	"example.com/evalshop/internal/domains/order/repository"
	"example.com/evalshop/internal/domains/order/usecase"
)

func TestOrderUsecaseCreate(t *testing.T) {
	cases := []struct {
		name   string
		amount int64
		want   error
	}{
		{name: "rejects zero amount", amount: 0, want: domain.ErrInvalidAmount},
		{name: "creates a draft", amount: 1, want: nil},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			u := usecase.NewOrderUsecase(repository.NewOrderRepository())

			order, err := u.Create(context.Background(), domain.DtoCreateRequest{Amount: tc.amount})

			if !errors.Is(err, tc.want) {
				t.Fatalf("error = %v, want %v", err, tc.want)
			}
			if err == nil && order.Status != domain.StatusDraft {
				t.Fatalf("status = %q, want %q", order.Status, domain.StatusDraft)
			}
		})
	}
}
