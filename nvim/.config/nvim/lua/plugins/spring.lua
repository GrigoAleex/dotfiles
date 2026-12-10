-- Spring Boot support: Spring Boot Language Server (same engine as VS Code / Spring Tools)
-- gives completion + validation in application.properties/yml, bean/endpoint symbols,
-- @Value / @ConfigurationProperties navigation, live hovers on running apps.
return {
  {
    "mason-org/mason.nvim",
    opts = { ensure_installed = { "vscode-spring-boot-tools", "lemminx" } },
  },
  {
    "JavaHello/spring-boot.nvim",
    ft = { "java", "yaml", "jproperties" },
    dependencies = { "mfussenegger/nvim-jdtls" },
    opts = {},
  },
  {
    "mfussenegger/nvim-jdtls",
    dependencies = { "JavaHello/spring-boot.nvim" },
    opts = {
      -- Hook into LazyVim's jdtls config to add the Spring Boot jdtls extensions
      jdtls = function(config)
        -- jdtls itself needs a Java 25 runtime; JAVA_HOME (SDKMAN current) may be older
        local jdk25 = vim.fn.glob(vim.fn.expand("~/.sdkman/candidates/java/25*"), false, true)[1]
        if jdk25 then
          table.insert(config.cmd, 2, "--java-executable=" .. jdk25 .. "/bin/java")
        end
        local ok, spring = pcall(require, "spring_boot")
        if ok then
          config.init_options = config.init_options or {}
          config.init_options.bundles = config.init_options.bundles or {}
          vim.list_extend(config.init_options.bundles, spring.java_extensions())
        end
        return config
      end,
      settings = {
        java = {
          configuration = { updateBuildConfiguration = "interactive" },
          inlayHints = { parameterNames = { enabled = "none" } },
          referencesCodeLens = { enabled = true },
          implementationsCodeLens = { enabled = true },
          signatureHelp = { enabled = true },
          contentProvider = { preferred = "fernflower" }, -- decompile .class like IntelliJ
          saveActions = { organizeImports = false },
          completion = {
            favoriteStaticMembers = {
              "org.junit.jupiter.api.Assertions.*",
              "org.assertj.core.api.Assertions.*",
              "org.mockito.Mockito.*",
              "org.mockito.ArgumentMatchers.*",
              "org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*",
              "org.springframework.test.web.servlet.result.MockMvcResultMatchers.*",
              "org.hamcrest.Matchers.*",
            },
            importOrder = { "java", "javax", "jakarta", "org", "com", "" },
          },
          sources = { organizeImports = { starThreshold = 99, staticStarThreshold = 99 } },
          codeGeneration = {
            toString = { template = "${object.className}{${member.name()}=${member.value}, ${otherMembers}}" },
            hashCodeEquals = { useJava7Objects = true },
            useBlocks = true,
          },
        },
      },
    },
  },
}
