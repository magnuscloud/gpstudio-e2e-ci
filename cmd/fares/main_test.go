package main

import (
	"net/http/httptest"
	"testing"
)

func TestHandle(t *testing.T) {
	r := httptest.NewRecorder()
	handle(r, httptest.NewRequest("GET", "/health", nil))
	if r.Code != 200 || r.Body.String() != body {
		t.Fatalf("got %d %s", r.Code, r.Body)
	}
}
