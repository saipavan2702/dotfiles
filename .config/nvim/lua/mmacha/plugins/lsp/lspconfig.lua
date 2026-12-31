local enabled_servers = require("mmacha.lsp.servers")

local server_configs = {
    jdtls = require("mmacha.lsp.java"),
    astro = {
        before_init = function(_, config)
            -- Prefer project TypeScript. Mason bundles a compatible SDK for standalone files.
            local tsdk = require("lspconfig.util").get_typescript_server_path(config.root_dir)
            if vim.fn.filereadable(tsdk .. "/typescript.js") == 0 then
                tsdk = vim.fn.stdpath("data") .. "/mason/packages/astro-language-server/node_modules/typescript/lib"
            end
            config.init_options.typescript.tsdk = tsdk
        end,
    },

    lua_ls = {
        settings = {
            Lua = {
                diagnostics = { globals = { "vim" } },
                completion = { callSnippet = "Replace" },
                workspace = {
                    checkThirdParty = false,
                    library = {
                        vim.env.VIMRUNTIME .. "/lua",
                        vim.fn.stdpath("config") .. "/lua",
                    },
                },
            },
        },
    },

    emmet_ls = {
        filetypes = {
            "html",
            "typescriptreact",
            "javascriptreact",
            "css",
            "sass",
            "scss",
            "less",
            "svelte",
        },
    },

    gopls = {
        settings = {
            gopls = {
                analyses = { unusedparams = true },
                staticcheck = true,
                gofumpt = true,
            },
        },
    },

    pyright = {
        settings = {
            pyright = { disableOrganizeImports = true },
            python = {
                analysis = {
                    autoSearchPaths = true,
                    diagnosticMode = "workspace",
                    typeCheckingMode = "basic",
                    useLibraryCodeForTypes = true,
                },
            },
        },
    },

    rust_analyzer = {
        settings = {
            ["rust-analyzer"] = {
                cargo = { allFeatures = true },
                check = { command = "clippy" },
            },
        },
    },

    clangd = {
        cmd = {
            "clangd",
            "--background-index",
            "--completion-style=detailed",
            "--header-insertion=iwyu",
            "--fallback-style=llvm",
            "--query-driver=/opt/homebrew/bin/g++-*,/usr/local/bin/g++-*",
        },
        init_options = {
            fallbackFlags = {
                "-std=c++20",
                "-I" .. vim.fs.joinpath(vim.fn.stdpath("config"), "clangd", "include"),
            },
        },
    },

    tailwindcss = {
        filetypes = {
            "html",
            "css",
            "javascript",
            "typescript",
            "javascriptreact",
            "typescriptreact",
            "svelte",
            "vue",
            "astro",
        },
        settings = {
            tailwindCSS = { includeLanguages = { astro = "html" } },
        },
    },

    ts_ls = {
        single_file_support = true,
        init_options = {
            preferences = {
                includeCompletionsForImportStatements = true,
                includeCompletionsForModuleExports = true,
            },
        },
    },

    yamlls = {
        settings = {
            yaml = { keyOrdering = false },
        },
    },
}

return {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
        "saghen/blink.cmp",
        { "antosha417/nvim-lsp-file-operations", config = true },
    },
    config = function()
        local function picker(name, opts)
            return function()
                require("snacks").picker[name](opts or {})
            end
        end

        vim.api.nvim_create_autocmd("LspAttach", {
            group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
            callback = function(ev)
                local client = vim.lsp.get_client_by_id(ev.data.client_id)
                if client and client.name == "ruff" then
                    -- Pyright provides type-aware hover; Ruff owns import actions.
                    client.server_capabilities.hoverProvider = false
                end

                local function map(mode, lhs, rhs, desc)
                    vim.keymap.set(mode, lhs, rhs, { buf = ev.buf, silent = true, desc = desc })
                end

                map("n", "grr", picker("lsp_references"), "Show LSP references")
                map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
                map("n", "gd", picker("lsp_definitions"), "Show LSP definitions")
                map("n", "gri", picker("lsp_implementations"), "Show LSP implementations")
                map("n", "grt", picker("lsp_type_definitions"), "Show LSP type definitions")
                map({ "n", "v" }, "<leader>la", vim.lsp.buf.code_action, "Code actions")
                map("n", "<leader>ln", vim.lsp.buf.rename, "Smart rename")
                map("n", "<leader>lD", picker("diagnostics", { bufnr = ev.buf }), "Show buffer diagnostics")
                map("n", "<leader>ld", vim.diagnostic.open_float, "Show line diagnostics")
                map("n", "K", vim.lsp.buf.hover, "Show documentation")
                map("n", "<leader>lr", "<cmd>lsp restart<CR>", "Restart LSP")
                map("n", "[d", function()
                    vim.diagnostic.jump({ count = -vim.v.count1 })
                end, "Go to previous diagnostic")
                map("n", "]d", function()
                    vim.diagnostic.jump({ count = vim.v.count1 })
                end, "Go to next diagnostic")
                map("n", "<leader>lh", function()
                    vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = ev.buf }), {
                        bufnr = ev.buf,
                    })
                end, "Toggle inlay hints")
                map("i", "<C-s>", vim.lsp.buf.signature_help, "Signature help")
                local function symbols(kinds)
                    return function()
                        require("snacks").picker.lsp_workspace_symbols({
                            filter = { default = kinds, [vim.bo[ev.buf].filetype] = kinds },
                        })
                    end
                end
                map("n", "<leader>ls", symbols(true), "Search workspace symbols")
                map("n", "<leader>lf", symbols({ "Function", "Method", "Constructor" }), "Search functions")
                map("n", "<leader>lc", symbols({ "Class", "Interface", "Struct", "Trait" }), "Search classes")
                map("n", "<leader>lv", symbols({ "Variable", "Constant", "Field", "Property" }), "Search variables")
            end,
        })

        vim.diagnostic.config({
            signs = {
                text = {
                    [vim.diagnostic.severity.ERROR] = " ",
                    [vim.diagnostic.severity.WARN] = " ",
                    [vim.diagnostic.severity.HINT] = "󰠠 ",
                    [vim.diagnostic.severity.INFO] = " ",
                },
            },
            underline = true,
            severity_sort = true,
            update_in_insert = false,
            float = { source = "if_many" },
            jump = {
                on_jump = function(diagnostic, bufnr)
                    if diagnostic then
                        vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
                    end
                end,
            },
            virtual_text = {
                spacing = 4,
                source = "if_many",
            },
        })

        vim.lsp.config("*", {
            capabilities = require("blink.cmp").get_lsp_capabilities(),
        })

        for _, server in ipairs(enabled_servers) do
            vim.lsp.config(server, server_configs[server] or {})
            vim.lsp.enable(server)
        end
    end,
}
