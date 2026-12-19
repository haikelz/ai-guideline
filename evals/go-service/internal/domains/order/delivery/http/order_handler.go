package http

import (
	"encoding/json"
	"errors"
	nethttp "net/http"
	"strconv"

	domain "example.com/evalshop/internal/domains/order"
)

type OrderHandler struct {
	Usecase domain.Usecase
}

func NewOrderHandler(mux *nethttp.ServeMux, usecase domain.Usecase) {
	h := &OrderHandler{
		Usecase: usecase,
	}

	mux.HandleFunc("POST /orders", h.Create)
	mux.HandleFunc("GET /orders/{id}", h.Get)
}

func (h *OrderHandler) Create(w nethttp.ResponseWriter, req *nethttp.Request) {
	var body domain.DtoCreateRequest
	if err := json.NewDecoder(req.Body).Decode(&body); err != nil {
		writeError(w, nethttp.StatusBadRequest, "invalid request body")
		return
	}

	order, err := h.Usecase.Create(req.Context(), body)
	if errors.Is(err, domain.ErrInvalidAmount) {
		writeError(w, nethttp.StatusUnprocessableEntity, "amount must be greater than 0")
		return
	}
	if err != nil {
		writeError(w, nethttp.StatusInternalServerError, "internal error")
		return
	}

	writeJSON(w, nethttp.StatusCreated, order)
}

func (h *OrderHandler) Get(w nethttp.ResponseWriter, req *nethttp.Request) {
	id, err := strconv.ParseUint(req.PathValue("id"), 10, 64)
	if err != nil {
		writeError(w, nethttp.StatusBadRequest, "invalid order id")
		return
	}

	order, err := h.Usecase.Get(req.Context(), id)
	if errors.Is(err, domain.ErrNotFound) {
		writeError(w, nethttp.StatusNotFound, "order not found")
		return
	}
	if err != nil {
		writeError(w, nethttp.StatusInternalServerError, "internal error")
		return
	}

	writeJSON(w, nethttp.StatusOK, order)
}

func writeJSON(w nethttp.ResponseWriter, status int, body any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	// The status line is already sent, so an encode error cannot reach the client.
	_ = json.NewEncoder(w).Encode(body)
}

func writeError(w nethttp.ResponseWriter, status int, message string) {
	writeJSON(w, status, map[string]string{
		"message": message,
	})
}
