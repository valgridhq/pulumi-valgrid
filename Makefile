# Builds the Valgrid Pulumi provider and its SDKs. Everything is generated
# from the Terraform provider in ../terraform-provider-valgrid.
#
#   make generate   schema + SDKs (commit the result)
#   make provider   bin/pulumi-resource-valgrid for this machine
#   make build      provider + build every SDK
#   make test       run the example programs against a Valgrid API
#   make dist       release archives for every platform in dist/

PACK         := valgrid
PROJECT      := github.com/valgridhq/pulumi-$(PACK)
CODEGEN      := pulumi-tfgen-$(PACK)
PROVIDER     := pulumi-resource-$(PACK)
SCHEMA_DIR   := provider/cmd/$(PROVIDER)
WORKING_DIR  := $(shell pwd)

# Releases set PROVIDER_VERSION (no leading v). Committed SDKs use this dev
# version, so regenerating them in a pull request only shows real changes.
PROVIDER_VERSION ?= 0.0.1-dev
ifeq ($(shell echo $(PROVIDER_VERSION) | cut -c1),v)
$(error PROVIDER_VERSION must not start with a "v")
endif

LDFLAGS := -s -w -X $(PROJECT)/provider/pkg/version.Version=$(PROVIDER_VERSION)
# Example conversion runs in-process: no Pulumi plugins are downloaded.
GEN_ENV := PULUMI_HOME=$(WORKING_DIR)/.pulumi PULUMI_CONVERT=0 PULUMI_DISABLE_AUTOMATIC_PLUGIN_ACQUISITION=1

PLATFORMS := linux-amd64 linux-arm64 darwin-amd64 darwin-arm64 windows-amd64 windows-arm64

.PHONY: all generate schema tfgen provider build generate_sdks build_sdks clean test dist tidy
all: build

tfgen:
	cd provider && go build -o $(WORKING_DIR)/bin/$(CODEGEN) -ldflags "$(LDFLAGS)" ./cmd/$(CODEGEN)

schema: tfgen
	$(GEN_ENV) bin/$(CODEGEN) schema --out $(SCHEMA_DIR)

# Builds against the committed schema.json; run make schema first after
# changing the Terraform provider or resources.go.
provider:
	cd provider && CGO_ENABLED=0 go build -o $(WORKING_DIR)/bin/$(PROVIDER) -ldflags "$(LDFLAGS)" ./cmd/$(PROVIDER)

generate: schema generate_sdks
generate_sdks: generate_go generate_nodejs generate_python generate_dotnet
build_sdks: build_go build_nodejs build_python build_dotnet
build: schema provider generate_sdks build_sdks

.PHONY: generate_go generate_nodejs generate_python generate_dotnet
generate_go: tfgen
	$(GEN_ENV) bin/$(CODEGEN) go --out sdk/go/
generate_nodejs: tfgen
	$(GEN_ENV) bin/$(CODEGEN) nodejs --out sdk/nodejs/
	printf "module fake_nodejs_module // Exclude this directory from Go tools\n\ngo 1.17\n" > sdk/nodejs/go.mod
generate_python: tfgen
	$(GEN_ENV) bin/$(CODEGEN) python --out sdk/python/
	printf "module fake_python_module // Exclude this directory from Go tools\n\ngo 1.17\n" > sdk/python/go.mod
	cp README.md sdk/python/
generate_dotnet: tfgen
	$(GEN_ENV) bin/$(CODEGEN) dotnet --out sdk/dotnet/
	printf "module fake_dotnet_module // Exclude this directory from Go tools\n\ngo 1.17\n" > sdk/dotnet/go.mod
	cp docs/valgrid-icon.png sdk/dotnet/logo.png

# Build each SDK into a package ready to publish, from the generated code as it
# is: the SDKs carry the provider version, so a release regenerates them with
# PROVIDER_VERSION set first (make generate PROVIDER_VERSION=X.Y.Z).
.PHONY: build_go build_nodejs build_python build_dotnet
build_go:
	cd sdk && go build ./go/...
build_nodejs:
	cd sdk/nodejs && npm install --no-audit --no-fund && npx tsc && \
		cp ../../README.md ../../LICENSE package.json ./bin/
build_python:
	cd sdk/python && python3 -m venv .venv && .venv/bin/python -m pip install -q build && \
		.venv/bin/python -m build --outdir bin .
build_dotnet:
	cd sdk/dotnet && dotnet build -c Release

# The example programs create real resources: point VALGRID_API_URL and
# VALGRID_API_KEY at a test tenant first.
test: provider
	scripts/test-examples.sh

# Release archives in the layout the Pulumi CLI downloads:
# pulumi-resource-valgrid-vX.Y.Z-<os>-<arch>.tar.gz holding the binary.
dist:
	./scripts/dist.sh "$(PROVIDER_VERSION)" "$(LDFLAGS)" $(PLATFORMS)

tidy:
	cd provider && go mod tidy
	cd sdk && go mod tidy
	cd examples && go mod tidy

clean:
	git clean -fdX -- bin dist .pulumi sdk examples
