// A small shop that sends traces, logs and errors to Flowhawk with the Flowhawk Go SDK.
package main

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	flowhawk "github.com/flowhawk-dev/flowhawk-go"
)

type product struct {
	ID    string `json:"id"`
	Name  string `json:"name"`
	Price int    `json:"price"`
}

var products = []product{
	{"p1", "Coffee beans", 14},
	{"p2", "Grinder", 89},
	{"p3", "Filter papers", 4},
}

func main() {
	// Keep Init first in main. It reads FLOWHAWK_API_KEY and the addresses from the environment.
	shutdown, err := flowhawk.Init(flowhawk.Options{Service: "shop-go"})
	if err != nil {
		log.Fatal(err)
	}

	logger := flowhawk.Logger() // log/slog, sent with the request's trace and flow

	mux := http.NewServeMux()
	mux.HandleFunc("GET /products", func(w http.ResponseWriter, r *http.Request) {
		logger.InfoContext(r.Context(), fmt.Sprintf("listed %d products", len(products)))
		writeJSON(w, http.StatusOK, products)
	})
	mux.HandleFunc("POST /checkout", func(w http.ResponseWriter, r *http.Request) {
		ctx := r.Context()
		logger.InfoContext(ctx, "checkout started")
		if r.URL.Query().Get("card") == "declined" {
			err := errors.New("card declined")
			logger.WarnContext(ctx, "payment refused by the card issuer")
			// RecordError makes it an issue and counts the request as failed.
			flowhawk.RecordError(ctx, err)
			writeJSON(w, http.StatusInternalServerError, map[string]string{"error": err.Error()})
			return
		}
		writeJSON(w, http.StatusOK, map[string]string{"order": fmt.Sprintf("ord_%d", time.Now().UnixMilli())})
	})
	mux.HandleFunc("GET /health", func(w http.ResponseWriter, r *http.Request) { w.Write([]byte("ok")) })

	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}
	srv := &http.Server{Addr: ":" + port, Handler: flowhawk.Middleware(mux)}

	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()
	go func() {
		log.Printf("shop-go listening on http://localhost:%s", port)
		if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			log.Fatal(err)
		}
	}()
	<-ctx.Done()

	// Stop taking requests, then flush what is buffered.
	end, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	srv.Shutdown(end)
	shutdown(end)
}

func writeJSON(w http.ResponseWriter, status int, v any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	json.NewEncoder(w).Encode(v)
}
