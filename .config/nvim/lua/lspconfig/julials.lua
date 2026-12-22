local mason_julia_lsp = vim.fn.stdpath("data")
	.. "/mason/packages/julia-lsp/extension/scripts/environments/languageserver/v1.12"

return {
	cmd = {
		"julia",
		"--startup-file=no",
		"--history-file=no",
		"--project=" .. mason_julia_lsp,
		"-e",
		[[
project_path = something(Base.current_project(), pwd())
depot_path = get(ENV, "JULIA_DEPOT_PATH", "")
using LanguageServer, SymbolServer, StaticLint
server = LanguageServer.LanguageServerInstance(stdin, stdout, project_path, depot_path)
server.runlinter = true
run(server)
]],
	},
	settings = {
		julia = {
			format = {
				enable = true,
			},
			lint = {
				missingrefs = "none",
			},
			telemetry = {
				enable = false,
			},
		},
	},
}
