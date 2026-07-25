package services

import "errors"

var (
	ErrItemNotFound          = errors.New("item not found")
	ErrItemAlreadyExists     = errors.New("item dengan nama ini sudah ada")
	ErrCategoryNotFound      = errors.New("category not found")
	ErrCategoryAlreadyExists = errors.New("kategori dengan nama ini sudah ada")
	ErrTransactionNotFound   = errors.New("transaction not found")
	ErrInvalidStatus         = errors.New("invalid transaction status")
	ErrPaymentNotEnough      = errors.New("payment not enough")
)
