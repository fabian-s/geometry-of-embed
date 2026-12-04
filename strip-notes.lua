-- Public slide decks: drop speaker notes (prompts, answer keys) and HTML
-- comments (commented-out slides) so that neither reaches the published HTML.
function Div(el)
  if el.classes:includes("notes") then
    return {}
  end
end

local function drop_comment(el)
  if el.format:match("html") and el.text:match("^%s*<!%-%-") then
    return {}
  end
end

RawBlock = drop_comment
RawInline = drop_comment
