-- The downloadable BibTeX is also the source of the public bibliography.
local f = assert(io.open("assets/salikhov.bib", "r"))
local entries = pandoc.read(f:read("*a"), "biblatex").meta.references
f:close()
local labels = {
  shale = "Оглавление", architecture = "Список работ соавтора", currency = "Список работ соавтора",
  ukraine = "Каталог Банка России", recession = "Каталог Банка России", georgia = "Каталог Банка России",
  coalitions = "ИМЭМО РАН", options = "КиберЛенинка", regions = "НИУ ВШЭ",
  housing = "НИУ ВШЭ", reset = "НИУ ВШЭ"
}
local function str(x) return pandoc.utils.stringify(x or "") end
function Div(div)
  if div.identifier ~= "journal-items" and div.identifier ~= "book-items" then return end
  for _, ref in ipairs(entries) do
    local article = str(ref.type) == "article-journal"
    if article == (div.identifier == "journal-items") then
      local names = {}
      for _, author in ipairs(ref.author) do
        table.insert(names, str(author.family) .. " " .. str(author.given))
      end
      local key = str(ref.id):match("%d+(%a+)$")
      local year = str(ref.issued):match("%d%d%d%d") or str(ref.id):match("%d%d%d%d")
      local publication = str(ref["container-title"] or ref.publisher)
      if ref.issue then publication = publication .. ", № " .. str(ref.issue) end
      if ref.page then publication = publication .. ", с. " .. str(ref.page):gsub("%-", "–") end
      local url = str(ref.URL or ref.url)
      local links = {pandoc.Link(labels[key] or (url:find("%.pdf") and "PDF" or "Источник"),url)}
      local doi = ref.DOI or ref.doi
      if doi then
        table.insert(links,pandoc.Str(" · "))
        table.insert(links,pandoc.Link("DOI " .. str(doi),"https://doi.org/" .. str(doi)))
      end
      local authors = pandoc.Para(table.concat(names,", "))
      if #names > 4 then
        authors = pandoc.Div({pandoc.RawBlock("html","<details><summary>Авторы (" .. #names .. ")</summary>"),authors,pandoc.RawBlock("html","</details>")})
      end
      div.content:insert(pandoc.Div({
        pandoc.Para({pandoc.Strong(year .. "  ·  " .. str(ref.title))}),
        authors,pandoc.Para(publication),pandoc.Para(links)
      },pandoc.Attr(str(ref.id),{"qv-citation"})))
    end
  end
  return div
end
