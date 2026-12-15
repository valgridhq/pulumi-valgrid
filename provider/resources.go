// Package valgrid maps the Valgrid Terraform provider to Pulumi. Every
// resource and data source comes from the Terraform provider in
// ../terraform-provider-valgrid, so behaviour is defined in one place.
package valgrid

import (
	"bytes"
	_ "embed"
	"os"
	"path"

	pfbridge "github.com/pulumi/pulumi-terraform-bridge/v3/pkg/pf/tfbridge"
	"github.com/pulumi/pulumi-terraform-bridge/v3/pkg/tfbridge"
	"github.com/pulumi/pulumi-terraform-bridge/v3/pkg/tfbridge/tokens"

	"github.com/valgridhq/terraform-provider-valgrid/shim"

	"github.com/valgridhq/pulumi-valgrid/provider/pkg/version"
)

const (
	// mainPkg is the package name: valgrid in every SDK.
	mainPkg = "valgrid"
	// mainMod puts every resource at the top of the package, so programs
	// write valgrid.Zone rather than valgrid.zone.Zone.
	mainMod = "index"
)

// localUpstream is the Terraform provider's directory, relative to the
// directory make runs tfgen from.
const localUpstream = "../terraform-provider-valgrid"

//go:embed cmd/pulumi-resource-valgrid/bridge-metadata.json
var metadata []byte

// Provider returns the Pulumi mapping of the Valgrid Terraform provider.
func Provider() tfbridge.ProviderInfo {
	prov := tfbridge.ProviderInfo{
		P:       pfbridge.ShimProvider(shim.New("pulumi-valgrid", version.Version)()),
		Name:    "valgrid",
		Version: version.Version,

		DisplayName: "Valgrid",
		Publisher:   "Valgrid",
		LogoURL:     "https://raw.githubusercontent.com/valgridhq/pulumi-valgrid/main/docs/valgrid-icon.png",
		// Plugin binaries are attached to the public repository's releases.
		PluginDownloadURL: "github://api.github.com/valgridhq/pulumi-valgrid",
		Description:       "A Pulumi package for managing Valgrid internal DNS: namespaces, zones, records, agents, teams, users and API tokens.",
		Keywords:          []string{"valgrid", "dns", "internal dns", "category/network"},
		License:           "Apache-2.0",
		Homepage:          "https://valgrid.io",
		Repository:        "https://github.com/valgridhq/pulumi-valgrid",
		// Matches the module path of the Terraform provider.
		GitHubOrg:    "valgridhq",
		MetadataInfo: tfbridge.NewProviderMetadata(metadata),

		Config: map[string]*tfbridge.SchemaInfo{
			"endpoint": {Default: &tfbridge.DefaultInfo{EnvVars: []string{"VALGRID_API_URL"}}},
			"api_key":  {Default: &tfbridge.DefaultInfo{EnvVars: []string{"VALGRID_API_KEY"}}, Secret: tfbridge.True()},
		},

		DocRules: &tfbridge.DocRuleInfo{EditRules: editRules},

		JavaScript: &tfbridge.JavaScriptInfo{
			PackageName:          "@valgridhq/pulumi-valgrid",
			RespectSchemaVersion: true,
		},
		Python: &tfbridge.PythonInfo{
			PackageName:          "pulumi_valgrid",
			RespectSchemaVersion: true,
			PyProject:            struct{ Enabled bool }{true},
		},
		Golang: &tfbridge.GolangInfo{
			ImportBasePath: path.Join(
				"github.com/valgridhq/pulumi-valgrid/sdk/",
				tfbridge.GetModuleMajorVersion(version.Version),
				"go",
				mainPkg,
			),
			GenerateResourceContainerTypes: true,
			GenerateExtraInputTypes:        true,
			RespectSchemaVersion:           true,
		},
		CSharp: &tfbridge.CSharpInfo{
			RootNamespace:        "Valgridhq",
			RespectSchemaVersion: true,
			PackageReferences:    map[string]string{"Pulumi": "3.*"},
		},
	}

	// In the monorepo, read resource docs and examples from the Terraform
	// provider next to this one. The public repository has no such directory,
	// so tfgen finds the docs in the published Go module instead.
	if _, err := os.Stat(localUpstream); err == nil {
		prov.UpstreamRepoPath = localUpstream
	}

	// Map valgrid_zone to valgrid.Zone, data.valgrid_zone to valgrid.getZone,
	// and so on for every resource and data source.
	prov.MustComputeTokens(tokens.SingleModule("valgrid_", mainMod, tokens.MakeStandard(mainPkg)))
	prov.MustApplyAutoAliases()

	return prov
}

// pulumiWording rewrites the Terraform provider's Terraform-specific advice
// for Pulumi users.
var pulumiWording = []struct{ from, to string }{
	{
		"Terraform manages the whole set: records added outside Terraform are removed on the next apply.",
		"Pulumi manages the whole set: records added outside Pulumi are removed on the next update.",
	},
	{
		"it is kept in the Terraform state; use a state backend that encrypts state.",
		"it is kept in the Pulumi state as a secret.",
	},
	{
		"so it is kept in the Terraform state; use a state backend that encrypts state.",
		"so it is kept in the Pulumi state as a secret.",
	},
}

func editRules(defaults []tfbridge.DocsEdit) []tfbridge.DocsEdit {
	return append(defaults, tfbridge.DocsEdit{
		Path: "*",
		Edit: func(_ string, content []byte) ([]byte, error) {
			for _, w := range pulumiWording {
				content = bytes.ReplaceAll(content, []byte(w.from), []byte(w.to))
			}
			return content, nil
		},
	})
}
