package api

import (
	"testing"
	"github.com/stretchr/testify/require"
	"github.com/grafana/grafana/pkg/setting"
)

func TestBrandingConsistency(t *testing.T) {
	t.Run("ApplicationName should be Optimaxx", func(t *testing.T) {
		require.Equal(t, "Optimaxx", setting.ApplicationName)
	})
}
