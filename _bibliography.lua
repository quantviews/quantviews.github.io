-- The downloadable BibTeX is also the source of the public bibliography.
local f = assert(io.open("assets/salikhov.bib", "r"))
local entries = pandoc.read(f:read("*a"), "biblatex").meta.references
f:close()
local labels = {
  shale = "Оглавление", energy = "Список работ соавтора", thesis = "Автореферат",
  ukraine = "Каталог Банка России", recession = "Каталог Банка России", georgia = "Каталог Банка России",
  coalitions = "ИМЭМО РАН", options = "КиберЛенинка", regions = "НИУ ВШЭ",
  housing = "НИУ ВШЭ", reset = "НИУ ВШЭ"
}
local function str(x) return pandoc.utils.stringify(x or "") end
local sections = {
  ["article-journal"] = "journal-items", book = "book-items", chapter = "book-items",
  report = "report-items", thesis = "thesis-items"
}
local function section(ref)
  local tag = str(ref.keyword)
  if tag == "translation" or tag == "interview" then return tag .. "-items" end
  return assert(sections[str(ref.type)], "Unknown type for " .. str(ref.id))
end

local function label(url)
  if url:find("scholar.google", 1, true) then return "Google Scholar" end
  if url:find("hse.ru", 1, true) then return "НИУ ВШЭ" end
  if url:find("fief.ru", 1, true) then return "ИЭФ" end
  if url:find("globalaffairs.ru", 1, true) then return "Текст статьи" end
  return url:find("%.pdf") and "PDF" or "Источник"
end

local function year(ref)
  return str(ref.issued):match("%d%d%d%d") or str(ref.id):match("%d%d%d%d")
end

table.sort(entries, function(a, b)
  if year(a) == year(b) then return str(a.id) < str(b.id) end
  return year(a) > year(b)
end)

function Div(div)
  if not div.identifier:match("%-items$") then return end
  for _, ref in ipairs(entries) do
    if section(ref) == div.identifier then
      local names = {}
      for _, author in ipairs(ref.author) do
        local name = str(author.literal or author.family)
        table.insert(names, name == "others" and "и др." or name .. " " .. str(author.given))
      end
      local key = str(ref.id):match("%d+(%a+)$")
      local publication = str(ref["container-title"] or ref.publisher)
      if str(ref.type) == "thesis" then publication = str(ref.genre) .. ", " .. publication end
      if ref["chapter-number"] then publication = publication .. ", гл. " .. str(ref["chapter-number"]) end
      if ref.volume then publication = publication .. ", т. " .. str(ref.volume) end
      if ref.issue then publication = publication .. ", № " .. str(ref.issue) end
      if str(ref.type) == "report" and ref.number then publication = publication .. ", № " .. str(ref.number) end
      if ref.page then publication = publication .. ", с. " .. str(ref.page):gsub("%-", "–") end
      local url = str(ref.URL or ref.url)
      local links = {pandoc.Link(labels[key] or label(url),url)}
      local doi = ref.DOI or ref.doi
      if doi then
        table.insert(links,pandoc.Str(" · "))
        table.insert(links,pandoc.Link("DOI " .. str(doi),"https://doi.org/" .. str(doi)))
      end
      local authors = pandoc.Para((table.concat(names,", "):gsub(", и др%.$", " и др.")))
      if #names > 4 and names[#names] ~= "и др." then
        authors = pandoc.Div({pandoc.RawBlock("html","<details><summary>Авторы (" .. #names .. ")</summary>"),authors,pandoc.RawBlock("html","</details>")})
      end
      div.content:insert(pandoc.Div({
        pandoc.Para({pandoc.Strong(year(ref) .. "  ·  " .. str(ref.title))}),
        authors,pandoc.Para(publication),pandoc.Para(links)
      },pandoc.Attr(str(ref.id),{"qv-citation"})))
    end
  end
  return div
end
