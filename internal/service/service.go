package service

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/kukirmash/i-was-here/internal/apperr"
	"github.com/kukirmash/i-was-here/internal/models"
)

// ------------------------------------------------------------------------
type UserRepository interface {
	Create(ctx context.Context, user models.User) (models.User, error)
	GetUsers(ctx context.Context, limit, cursor int) ([]models.User, error)
	GetByID(ctx context.Context, id int) (models.User, error)
	GetByLogin(ctx context.Context, login string) (models.User, error)
	Update(ctx context.Context, id int, user models.User) (models.User, error)
	Delete(ctx context.Context, id int) error
}

// ------------------------------------------------------------------------
type UserService struct {
	repository UserRepository
	config     Config
}

// ------------------------------------------------------------------------
func NewUserService(repository UserRepository, config Config) *UserService {
	return &UserService{
		repository: repository,
		config:     config,
	}
}

// -----------------------------------------------------------------------
func (s *UserService) Authenticate(token string) (int, error) {
	claims, err := ParseToken([]byte(s.config.JWTSecret), token)
	if err != nil {
		return 0, fmt.Errorf("authenticate: %w", apperr.ErrUnauthorized)
	}

	return claims.UserID, nil
}

// -----------------------------------------------------------------------
func (s *UserService) Register(ctx context.Context, login, password string) (models.UserAuth, error) {
	passwordHash, err := HashPassword(password)
	if err != nil {
		return models.UserAuth{}, fmt.Errorf("hash password: %w", err)
	}

	user := models.User{
		Login:     login,
		Password:  passwordHash,
		CreatedAt: time.Now().UTC(),
	}

	createdUser, err := s.repository.Create(ctx, user)
	if err != nil {
		return models.UserAuth{}, fmt.Errorf("create user: %w", err)
	}

	token, err := IssueToken([]byte(s.config.JWTSecret), createdUser.ID)
	if err != nil {
		return models.UserAuth{}, fmt.Errorf("issue token: %w", err)
	}

	return models.UserAuth{
		User:      createdUser,
		AuthToken: token,
	}, nil
}

// -----------------------------------------------------------------------
func (s *UserService) Login(ctx context.Context, login, password string) (models.UserAuth, error) {
	user, err := s.repository.GetByLogin(ctx, login)
	if err != nil {
		if !errors.Is(err, apperr.ErrNotFound) {
			return models.UserAuth{}, fmt.Errorf("get user: %w", err)
		}
		return models.UserAuth{}, apperr.ErrInvalidCredentials
	}

	if ok := CheckPassword(password, user.Password); !ok {
		return models.UserAuth{}, fmt.Errorf("check password: %w", apperr.ErrInvalidCredentials)
	}

	token, err := IssueToken([]byte(s.config.JWTSecret), user.ID)
	if err != nil {
		return models.UserAuth{}, fmt.Errorf("issue token: %w", err)
	}

	return models.UserAuth{
		User:      user,
		AuthToken: token,
	}, nil
}

// ------------------------------------------------------------------------
func (s *UserService) GetUsers(ctx context.Context, limit, cursor int) (models.UserPage, error) {
	if limit <= 0 {
		limit = 20
	}
	if limit > 50 {
		limit = 50
	}
	if cursor < 0 {
		cursor = 0
	}

	users, err := s.repository.GetUsers(ctx, limit+1, cursor)
	if err != nil {
		return models.UserPage{}, fmt.Errorf("get users: %w", err)
	}

	var nextCursor *int
	if len(users) > limit {
		users = users[:limit]
		lastID := users[len(users)-1].ID
		nextCursor = &lastID
	}

	return models.UserPage{
		Users:      users,
		NextCursor: nextCursor,
	}, nil
}

// ------------------------------------------------------------------------
func (s *UserService) GetByID(ctx context.Context, id int) (models.User, error) {
	user, err := s.repository.GetByID(ctx, id)
	if err != nil {
		return models.User{}, fmt.Errorf("get user: %w", err)
	}

	return user, nil
}

// ------------------------------------------------------------------------
func (s *UserService) Update(ctx context.Context, id int, patch models.UserPatch, currPassword string) (models.User, error) {
	// пользователь
	user, err := s.repository.GetByID(ctx, id)
	if err != nil {
		return models.User{}, fmt.Errorf("get user: %w", err)
	}

	// проверка текущего пароля
	if ok := CheckPassword(currPassword, user.Password); !ok {
		return models.User{}, fmt.Errorf("check password: %w", apperr.ErrWrongPassword)
	}

	if patch.Password != nil {
		hashPswd, err := HashPassword(*patch.Password)
		if err != nil {
			return models.User{}, fmt.Errorf("hash password: %w", err)
		}
		patch.Password = &hashPswd
	}

	if patch.HasChanges() == false {
		return user, nil
	}

	user.ApplyPatch(patch)

	updatedUser, err := s.repository.Update(ctx, id, user)
	if err != nil {
		return models.User{}, fmt.Errorf("update user: %w", err)
	}

	return updatedUser, nil
}

// ------------------------------------------------------------------------
func (s *UserService) Delete(ctx context.Context, id int) error {
	if err := s.repository.Delete(ctx, id); err != nil {
		return fmt.Errorf("delete user: %w", err)
	}

	return nil
}

// ------------------------------------------------------------------------
