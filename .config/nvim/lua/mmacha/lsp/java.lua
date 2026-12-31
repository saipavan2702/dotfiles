-- JDTLS 1.64 needs Java 25. Project builds still use their own JAVA_HOME.
local function java_version(home)
    if not home or home == "" then
        return nil
    end
    local ok, lines = pcall(vim.fn.readfile, home .. "/release")
    if ok then
        return tonumber(table.concat(lines, "\n"):match('JAVA_VERSION="(%d+)'))
    end
end

local function server_java_home()
    if vim.env.JDTLS_JAVA_HOME and vim.env.JDTLS_JAVA_HOME ~= "" then
        return vim.env.JDTLS_JAVA_HOME
    end

    local sdkman = vim.env.SDKMAN_DIR or vim.fn.expand("~/.sdkman")
    local candidates = {
        vim.fn.stdpath("data") .. "/jdks/temurin-25",
        sdkman .. "/candidates/java/current",
        "/opt/homebrew/opt/openjdk@25/libexec/openjdk.jdk/Contents/Home",
        "/usr/local/opt/openjdk@25/libexec/openjdk.jdk/Contents/Home",
        vim.env.JAVA_HOME,
    }
    for _, home in ipairs(candidates) do
        if vim.fn.executable(home .. "/bin/java") == 1 and (java_version(home) or 0) >= 25 then
            return home
        end
    end
end

local server_home = server_java_home()
local runtimes = {}
local project_home = vim.env.JAVA_HOME
local version = java_version(project_home)
if version then
    runtimes[1] = { name = "JavaSE-" .. version, path = project_home, default = true }
end

return {
    cmd_env = server_home and { JAVA_HOME = server_home } or nil,
    settings = {
        java = {
            configuration = { runtimes = runtimes },
        },
    },
}
