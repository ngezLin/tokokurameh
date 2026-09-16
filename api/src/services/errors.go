package services

import "errors"

var (
	ErrItemNotFound          = errors.New("item not found")
	ErrItemAlreadyExists     = errors.New("item with this name already exists")
	ErrCategoryNotFound      = errors.New("category not found")
	ErrCategoryAlreadyExists = errors.New("category with this name already exists")
	ErrTransactionNotFound   = errors.New("transaction not found")
	ErrInvalidStatus         = errors.New("invalid transaction status")
	ErrPaymentNotEnough      = errors.New("payment not enough")
)
