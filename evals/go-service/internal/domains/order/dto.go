package order

const (
	StatusDraft     = "draft"
	StatusPaid      = "paid"
	StatusCancelled = "cancelled"
)

type Order struct {
	ID     uint64 `json:"id"`
	Amount int64  `json:"amount"`
	Status string `json:"status"`
}

type DtoCreateRequest struct {
	Amount int64 `json:"amount"`
}
