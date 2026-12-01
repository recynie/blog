-- Deduplicate identical Pandoc footnotes so repeated citations point to the
-- first footnote entry instead of emitting duplicate endnotes.

local function note_key(blocks)
  return pandoc.write(pandoc.Pandoc(blocks), "html")
end

function Pandoc(doc)
  if not FORMAT:match("html") then
    return doc
  end

  local seen = {}
  local counts = {}
  local next_num = 1

  doc.blocks = doc.blocks:walk({
    traverse = "topdown",
    Note = function(el)
      local key = note_key(el.content)
      local num = seen[key]
      if num == nil then
        num = next_num
        seen[key] = num
        counts[num] = 1
        next_num = next_num + 1
        return el
      end

      counts[num] = counts[num] + 1
      local html = string.format(
        '<a href="#fn%d" class="footnote-ref" id="fnref%d-%d" role="doc-noteref"><sup>%d</sup></a>',
        num,
        num,
        counts[num],
        num
      )
      return pandoc.RawInline("html", html)
    end,
  })

  return doc
end
