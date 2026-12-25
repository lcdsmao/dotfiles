local get_target_paths = ya.sync(function()
  local paths = {}

  local function local_path(item)
    if not item then
      return nil
    end

    local url = item.url or item
    local spec = url.spec
    if spec and not (spec.is_regular or spec.is_search) then
      return nil
    end

    return tostring(url.path or url)
  end

  for _, item in pairs(cx.yanked) do
    local path = local_path(item)
    if path then
      table.insert(paths, path)
    end
  end

  if #paths == 0 and cx.active.current.hovered then
    local path = local_path(cx.active.current.hovered)
    if path then
      table.insert(paths, path)
    end
  end

  return paths
end)

local function trim(s)
  return (s or ""):gsub("^%s+", ""):gsub("%s+$", "")
end

return {
  entry = function()
    local paths = get_target_paths()

    if #paths == 0 then
      return ya.notify({
        title = "Clipboard",
        content = "No local file selected",
        level = "warn",
        timeout = 5,
      })
    end

    local output, err = Command("clippy"):arg("--"):arg(paths):output()
    if err then
      ya.err("clippy", "spawn failed", tostring(err))
      return ya.notify({
        title = "Clipboard",
        content = string.format("Failed to run clippy: %s", tostring(err)),
        level = "error",
        timeout = 5,
      })
    end

    if not output.status.success then
      local detail = trim(output.stderr)
      if detail == "" then
        detail = string.format("exit code %s", tostring(output.status.code))
      end
      ya.err("clippy", "command failed", output.status.code, output.stderr)
      return ya.notify({
        title = "Clipboard",
        content = string.format("Could not copy file(s): %s", detail),
        level = "error",
        timeout = 5,
      })
    end

    ya.notify({
      title = string.format("Clipboard: Copied %d file(s)", #paths),
      content = table.concat(paths, "\n"),
      level = "info",
      timeout = 5,
    })
  end,
}
