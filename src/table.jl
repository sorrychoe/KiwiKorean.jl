# Text of one table cell, or `nothing` for cells with nothing to analyze.
# 표 셀 하나의 텍스트. 분석할 내용이 없는 셀은 `nothing`.
cell_text(::Union{Missing,Nothing}) = nothing
function cell_text(x)
    s = strip(string(x))  # Excel often stores numbers in text columns / Excel 텍스트 열에 숫자가 섞이는 경우
    isempty(s) ? nothing : String(s)
end

colname(c::Integer) = c
colname(c) = Symbol(c)

"""
    tidy_tokens([kiwi], table, column; id=nothing, tags=nothing, lemma=false) -> NamedTuple

Analyze the text column `column` of any Tables.jl table (a `DataFrame`, `CSV.File`, an XLSX
sheet, ...) and return one row per morpheme as columns `(doc, token, tag)`, ready for
`DataFrame(...)`. `doc` is the row number, or the value of the `id` column if given.
Missing, `nothing`, empty and whitespace-only cells are skipped; other non-string cells
(e.g. numbers from Excel) are analyzed as their string form. `tags` and `lemma` work as in
[`morphs`](@ref).

```julia
using CSV, DataFrames, KiwiKorean
df = CSV.read("articles.csv", DataFrame)
toks = DataFrame(tidy_tokens(df, :body; id=:article_id, tags=("NNG", "NNP")))
combine(groupby(toks, :token), nrow => :n)
```

Tables.jl 표(`DataFrame`, `CSV.File`, XLSX 시트 등)의 텍스트 열 `column`을 분석해, 형태소 하나가
한 행인 `(doc, token, tag)` 열 묶음을 돌려준다. `DataFrame(...)`으로 바로 바꿀 수 있다. `doc`은
행 번호이고, `id`를 주면 그 열의 값이다. 결측·`nothing`·빈 셀·공백만 있는 셀은 건너뛰고, 그 밖의
문자열이 아닌 셀(Excel의 숫자 등)은 문자열로 바꿔 분석한다. `tags`와 `lemma`는
[`morphs`](@ref)와 같다.
"""
function tidy_tokens(k::Kiwi, table, column; id=nothing, tags=nothing, lemma::Bool=false)
    cols = Tables.columns(table)
    texts = Tables.getcolumn(cols, colname(column))
    ids = id === nothing ? (1:length(texts)) : Tables.getcolumn(cols, colname(id))
    doc, token, tag = eltype(ids)[], String[], String[]
    for (i, x) in zip(ids, texts)
        s = cell_text(x)
        s === nothing && continue
        for t in tokenize(k, s)
            keep(t, tags) || continue
            push!(doc, i)
            push!(token, lemma ? KiwiKorean.lemma(t) : t.form)
            push!(tag, t.tag)
        end
    end
    (; doc, token, tag)
end
tidy_tokens(table, column; kw...) = tidy_tokens(default_kiwi(), table, column; kw...)
