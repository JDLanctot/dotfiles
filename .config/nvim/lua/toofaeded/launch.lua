LAZY_PLUGIN_SPEC = {}

---@param item string
---@return nil
function spec(item)
  table.insert(LAZY_PLUGIN_SPEC, { import = item })
end
