#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS        shop-backend pay-backend ship-backend
choose APP       orders-api payments-api
choose POLICY    api-guard backend-isolation
choose ROLE      frontend gateway
choose CLIENT_NS shop-frontend web-frontend
choose DB_NS     shop-db data-store
choose PORT      8080 3000 5000
choose DB_PORT   5432 3306 6379
