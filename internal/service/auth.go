package service

import (
	"errors"
	"fmt"
	"strconv"
	"time"

	"github.com/golang-jwt/jwt/v5"
	"github.com/google/uuid"
)

const (
	iwh    = "iwh"
	iwhapi = "iwh-api"
)

// -----------------------------------------------------------------------
type Claims struct {
	UserID int `json:"uid"`
	jwt.RegisteredClaims
}

// -----------------------------------------------------------------------
func IssueToken(secret []byte, userID int) (string, error) {
	now := time.Now()
	claims := Claims{
		UserID: userID,
		RegisteredClaims: jwt.RegisteredClaims{
			// Издатель - тот, кто выпустил токен
			Issuer: iwh,
			// Субъект - тот, кому выдали токен
			Subject: strconv.Itoa(userID),
			// Аудитория - те, кому выдается токен ([]string)
			Audience: jwt.ClaimStrings{iwhapi},
			// Истекает в
			ExpiresAt: jwt.NewNumericDate(now.Add(3 * 24 * time.Hour)),
			// Не действует до - Момент, раньше которого токен нельзя принимать
			//NotBefore: jwt.NewNumericDate(now),
			IssuedAt: jwt.NewNumericDate(now),
			ID:       uuid.NewString(),
		},
	}
	token, err := jwt.NewWithClaims(jwt.SigningMethodHS256, claims).SignedString(secret)
	if err != nil {
		return "", fmt.Errorf("create jwt: %w", err)
	}
	return token, nil
}

// -----------------------------------------------------------------------
func ParseToken(secret []byte, token string) (*Claims, error) {
	claims := &Claims{}

	keyFunc := func(t *jwt.Token) (any, error) {
		return secret, nil
	}

	t, err := jwt.ParseWithClaims(
		token,
		claims,
		keyFunc,
		jwt.WithExpirationRequired(),
		jwt.WithValidMethods([]string{"HS256"}),
		jwt.WithIssuer(iwh),
		jwt.WithAudience(iwhapi),
	)

	if err != nil {
		return nil, fmt.Errorf("parse jwt: %w", err)
	}
	if !t.Valid {
		return nil, errors.New("invalid jwt")
	}

	return claims, nil
}

// -----------------------------------------------------------------------
