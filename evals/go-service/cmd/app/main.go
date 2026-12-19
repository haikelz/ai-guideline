package main

import (
	"log"
	"net/http"

	orderHTTP "example.com/evalshop/internal/domains/order/delivery/http"
	orderRepository "example.com/evalshop/internal/domains/order/repository"
	orderUsecase "example.com/evalshop/internal/domains/order/usecase"
)

func main() {
	mux := http.NewServeMux()

	repo := orderRepository.NewOrderRepository()
	usecase := orderUsecase.NewOrderUsecase(repo)
	orderHTTP.NewOrderHandler(mux, usecase)

	log.Fatal(http.ListenAndServe(":8080", mux))
}
