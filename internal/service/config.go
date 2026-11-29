package service

import (
	"errors"
	"fmt"

	"github.com/kelseyhightower/envconfig"
)

// ------------------------------------------------------------------------

type Config struct {
	JWTSecret string `envconfig:"SECRET" required:"true"`
}

// ------------------------------------------------------------------------
func newConfig() (Config, error) {
	var config Config

	if err := envconfig.Process("JWT", &config); err != nil {
		return Config{}, fmt.Errorf("process envconfig: %w", err)
	}

	if len(config.JWTSecret) < 32 {
		return Config{}, errors.New("invalid secret")
	}

	return config, nil
}

// ------------------------------------------------------------------------
func NewConfigMust() Config {
	config, err := newConfig()
	if err != nil {
		err = fmt.Errorf("get service config: %w", err)
		panic(err)
	}

	return config
}

// ------------------------------------------------------------------------
