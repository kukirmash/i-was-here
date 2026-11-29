package handler

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"log/slog"
	"net/http"
	"strconv"
	"strings"

	"github.com/go-playground/validator/v10"
	"github.com/kukirmash/i-was-here/internal/apperr"
	"github.com/kukirmash/i-was-here/internal/models"
)

var requestValidator = validator.New()

// ------------------------------------------------------------------------
type UserService interface {
	Authenticate(token string) (int, error)
	Register(ctx context.Context, login, password string) (models.UserAuth, error)
	Login(ctx context.Context, login, password string) (models.UserAuth, error)

	GetUsers(ctx context.Context, limit, cursor int) (models.UserPage, error)
	GetByID(ctx context.Context, id int) (models.User, error)
	Update(ctx context.Context, id int, patch models.UserPatch, currPassword string) (models.User, error)
	Delete(ctx context.Context, id int) error
}

// ------------------------------------------------------------------------
type UserHandler struct {
	service UserService
	logger  *slog.Logger
}

// ------------------------------------------------------------------------
func NewUserHandler(service UserService, logger *slog.Logger) *UserHandler {
	return &UserHandler{
		service: service,
		logger:  logger,
	}
}

// ------------------------------------------------------------------------
func (h *UserHandler) RegisterRoutes(mux *http.ServeMux) {
	mux.HandleFunc("POST /auth/register", h.Register)
	mux.HandleFunc("POST /auth/login", h.Login)

	mux.HandleFunc("GET /users", h.GetUsers)
	mux.HandleFunc("GET /users/{id}", h.GetByID)
	mux.HandleFunc("PATCH /users/{id}", h.Update)
	mux.HandleFunc("DELETE /users/{id}", h.Delete)
}

// ------------------------------------------------------------------------
func (h *UserHandler) Register(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()

	var input struct {
		Login    string `json:"login"    validate:"required,min=3,max=32"`
		Password string `json:"password" validate:"required,min=8,max=64"`
	}

	// декодирование
	if err := json.NewDecoder(r.Body).Decode(&input); err != nil {
		h.logger.Warn("failed to decode request body", slog.Any("err", err))
		http.Error(w, "invalid request body", http.StatusBadRequest)
		return
	}

	// валидация
	input.Login = strings.TrimSpace(input.Login)
	if input.Login == "" {
		http.Error(w, "validate error", http.StatusBadRequest)
		return
	}
	if err := requestValidator.Struct(input); err != nil {
		h.logger.Warn("failed to validate request body", slog.Any("err", err))
		http.Error(w, "validate error", http.StatusBadRequest)
		return
	}

	// создание
	userAuth, err := h.service.Register(ctx, input.Login, input.Password)
	if err != nil {
		h.logger.Error("failed to create user",
			slog.String("login", input.Login),
			slog.Any("err", err),
		)
		h.responseError(w, err)
		return
	}

	// логирование
	h.logger.Info("user created",
		slog.Int("id", userAuth.User.ID),
		slog.String("login", userAuth.User.Login),
		slog.String("auth_token", userAuth.AuthToken),
	)

	// ответ
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(http.StatusCreated)
	if err := json.NewEncoder(w).Encode(userAuth); err != nil {
		h.logger.Error("failed to encode response", slog.Any("err", err))
	}
}

// ------------------------------------------------------------------------
func (h *UserHandler) Login(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()

	var input struct {
		Login    string `json:"login"    validate:"required,min=3,max=32"`
		Password string `json:"password" validate:"required,min=8,max=64"`
	}

	// декодирование
	if err := json.NewDecoder(r.Body).Decode(&input); err != nil {
		h.logger.Warn("failed to decode request body", slog.Any("err", err))
		http.Error(w, "invalid request body", http.StatusBadRequest)
		return
	}

	// валидация
	input.Login = strings.TrimSpace(input.Login)
	if input.Login == "" {
		http.Error(w, "validate error", http.StatusBadRequest)
		return
	}
	if err := requestValidator.Struct(input); err != nil {
		h.logger.Warn("failed to validate request body", slog.Any("err", err))
		http.Error(w, "validate error", http.StatusBadRequest)
		return
	}

	// логин
	userAuth, err := h.service.Login(ctx, input.Login, input.Password)
	if err != nil {
		h.logger.Error("failed to login user",
			slog.String("login", input.Login),
			slog.Any("err", err),
		)
		h.responseError(w, err)
		return
	}

	// логирование
	h.logger.Info("user login",
		slog.Int("id", userAuth.User.ID),
		slog.String("login", userAuth.User.Login),
		slog.String("login", userAuth.AuthToken),
	)

	// ответ
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(http.StatusOK)
	if err := json.NewEncoder(w).Encode(userAuth); err != nil {
		h.logger.Error("failed to encode response", slog.Any("err", err))
	}
}

// ------------------------------------------------------------------------
func (h *UserHandler) GetUsers(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()

	// query-параметры
	limitStr := r.URL.Query().Get("limit")
	if limitStr == "" {
		limitStr = "20"
	}

	cursorStr := r.URL.Query().Get("cursor")
	if cursorStr == "" {
		cursorStr = "0"
	}

	// конвертация из string
	limit, err := strconv.Atoi(limitStr)
	if err != nil {
		h.logger.Warn("failed to read query params", slog.Any("err", err))
		http.Error(w, "invalid query params", http.StatusBadRequest)
		return
	}

	cursor, err := strconv.Atoi(cursorStr)
	if err != nil {
		h.logger.Warn("failed to read query params", slog.Any("err", err))
		http.Error(w, "invalid query params", http.StatusBadRequest)
		return
	}

	// получение страницы пользователей
	userPage, err := h.service.GetUsers(ctx, limit, cursor)
	if err != nil {
		h.logger.Error("failed to get user page", slog.Any("err", err))
		h.responseError(w, err)
		return
	}

	h.logger.Info("get user page",
		slog.Int("len", len(userPage.Users)))

	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(http.StatusOK)
	if err := json.NewEncoder(w).Encode(userPage); err != nil {
		h.logger.Error("failed to encode response", slog.Any("err", err))
	}
}

// ------------------------------------------------------------------------
func (h *UserHandler) GetByID(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()

	// url путь
	pathValue := r.PathValue("id")
	if pathValue == "" {
		h.logger.Warn("failed to get user id from path value")
		http.Error(w, "invalid path value", http.StatusBadRequest)
		return
	}

	// конвертация из string
	id, err := strconv.Atoi(pathValue)
	if err != nil {
		h.logger.Warn("failed read user id", slog.Any("err", err))
		http.Error(w, "invalid user id", http.StatusBadRequest)
		return
	}

	// валидация
	if id <= 0 {
		h.logger.Warn("negative or zero user id")
		http.Error(w, "negative or zero user id", http.StatusBadRequest)
		return
	}

	// получение пользователя
	user, err := h.service.GetByID(ctx, id)
	if err != nil {
		h.logger.Error("failed to get user", slog.Any("err", err))
		h.responseError(w, err)
		return
	}

	h.logger.Info("get user", slog.Int("id", user.ID))

	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(http.StatusOK)
	if err := json.NewEncoder(w).Encode(user); err != nil {
		h.logger.Error("failed to encode response", slog.Any("err", err))
	}
}

// ------------------------------------------------------------------------
func (h *UserHandler) Update(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()

	// url путь
	pathValue := r.PathValue("id")
	if pathValue == "" {
		h.logger.Warn("failed to get user id from path value")
		http.Error(w, "invalid path value", http.StatusBadRequest)
		return
	}

	// конвертация из string
	id, err := strconv.Atoi(pathValue)
	if err != nil {
		h.logger.Warn("failed read user id", slog.Any("err", err))
		http.Error(w, "invalid user id", http.StatusBadRequest)
		return
	}

	// валидация
	if id <= 0 {
		h.logger.Warn("negative or zero user id")
		http.Error(w, "negative or zero user id", http.StatusBadRequest)
		return
	}

	// аутентификация
	callerID, err := h.getUserID(r)
	if err != nil {
		w.Header().Set("WWW-Authenticate", "Bearer")
		h.responseError(w, err)
		return
	}

	if callerID != id {
		http.Error(w, "forbidden", http.StatusForbidden)
		return
	}

	var input struct {
		Login        *string `json:"login"    validate:"omitempty,min=3,max=32"`
		NewPassword  *string `json:"new_password" validate:"omitempty,min=8,max=64"`
		CurrPassword string  `json:"curr_password" validate:"required,min=8,max=64"`
	}

	if err := json.NewDecoder(r.Body).Decode(&input); err != nil {
		h.logger.Warn("failed to decode request body", slog.Any("err", err))
		http.Error(w, "invalid request body", http.StatusBadRequest)
		return
	}

	// валидация
	if input.Login != nil {
		trimmed := strings.TrimSpace(*input.Login)
		input.Login = &trimmed
	}
	if err := requestValidator.Struct(input); err != nil {
		h.logger.Warn("failed to validate request body", slog.Any("err", err))
		http.Error(w, "validate error", http.StatusBadRequest)
		return
	}

	var patch models.UserPatch = models.UserPatch{
		Login:    input.Login,
		Password: input.NewPassword,
	}

	user, err := h.service.Update(ctx, id, patch, input.CurrPassword)
	if err != nil {
		h.logger.Error("failed to patch user", slog.Any("err", err))
		h.responseError(w, err)
		return
	}

	h.logger.Info("update user", slog.Int("id", user.ID))

	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(http.StatusOK)
	if err := json.NewEncoder(w).Encode(user); err != nil {
		h.logger.Error("failed to encode response", slog.Any("err", err))
	}
}

// ------------------------------------------------------------------------
func (h *UserHandler) Delete(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()

	// url путь
	pathValue := r.PathValue("id")
	if pathValue == "" {
		h.logger.Warn("failed to get user id from path value")
		http.Error(w, "invalid path value", http.StatusBadRequest)
		return
	}

	// конвертация из string
	id, err := strconv.Atoi(pathValue)
	if err != nil {
		h.logger.Warn("failed read user id", slog.Any("err", err))
		http.Error(w, "invalid user id", http.StatusBadRequest)
		return
	}

	// валидация
	if id <= 0 {
		h.logger.Warn("negative or zero user id")
		http.Error(w, "negative or zero user id", http.StatusBadRequest)
		return
	}

	// аутентификация
	callerID, err := h.getUserID(r)
	if err != nil {
		w.Header().Set("WWW-Authenticate", "Bearer")
		h.responseError(w, err)
		return
	}

	if callerID != id {
		http.Error(w, "forbidden", http.StatusForbidden)
		return
	}

	if err := h.service.Delete(ctx, id); err != nil {
		h.logger.Error("failed to delete user", slog.Any("err", err))
		h.responseError(w, err)
		return
	}

	h.logger.Info("delete user", slog.Int("id", id))

	w.WriteHeader(http.StatusNoContent)
}

// ------------------------------------------------------------------------
func (h *UserHandler) getUserID(r *http.Request) (int, error) {
	header := r.Header.Get("Authorization")
	if !strings.HasPrefix(header, "Bearer ") {
		return 0, fmt.Errorf("get token: %w", apperr.ErrUnauthorized)
	}
	token := strings.TrimPrefix(header, "Bearer ")
	id, err := h.service.Authenticate(token)
	if err != nil {
		return 0, fmt.Errorf("get user id: %w", err)
	}

	return id, nil
}

// ------------------------------------------------------------------------
func (h *UserHandler) responseError(w http.ResponseWriter, err error) {
	switch {
	case errors.Is(err, apperr.ErrNotFound):
		http.Error(w, "not found", http.StatusNotFound)
	case errors.Is(err, apperr.ErrAlreadyExists):
		http.Error(w, "already exists", http.StatusConflict)
	case errors.Is(err, apperr.ErrInvalidCredentials):
		http.Error(w, "invalid login or password", http.StatusUnauthorized)
	case errors.Is(err, apperr.ErrPasswordTooLong):
		http.Error(w, "password too long", http.StatusBadRequest)
	case errors.Is(err, apperr.ErrUnauthorized):
		http.Error(w, "unauthorized", http.StatusUnauthorized)
	case errors.Is(err, apperr.ErrWrongPassword):
		http.Error(w, "invalid current password", http.StatusForbidden)
	default:
		http.Error(w, "internal error", http.StatusInternalServerError)
	}
}

// ------------------------------------------------------------------------
