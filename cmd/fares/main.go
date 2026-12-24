// Command fares is a throwaway sample app for GP Studio end-to-end CI runs.
package main

import (
	"log"
	"net/http"
	"time"
)

const body = `{"app":"gpstudio-e2e-ci","kind":"go","status":"ok"}`

func handle(w http.ResponseWriter, _ *http.Request) {
	w.Header().Set("Content-Type", "application/json")
	if _, err := w.Write([]byte(body)); err != nil {
		log.Print(err)
	}
}

func main() {
	s := &http.Server{Addr: ":8080", Handler: http.HandlerFunc(handle), ReadHeaderTimeout: 5 * time.Second}
	log.Fatal(s.ListenAndServe())
}
