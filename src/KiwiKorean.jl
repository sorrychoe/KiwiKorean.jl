"""
    KiwiKorean

Korean morphological analysis for Julia, via `ccall` bindings to the C API of
[Kiwi](https://github.com/bab2min/Kiwi).

Kiwi(https://github.com/bab2min/Kiwi) C API를 `ccall`로 호출하는 한국어 형태소 분석 패키지.
"""
module KiwiKorean

using Artifacts
using Kiwi_jll: Kiwi_jll
using Tables

export Kiwi, Token, tokenize, morphs, pos, nouns, lemma, split_sentences, space, extract_words,
       tidy_tokens

include("libkiwi.jl")   # library/model loading, errors, C structs and constants / 라이브러리·모델 로딩, 오류 처리, C 구조체와 상수
include("kiwi.jl")      # Kiwi analyzer construction and default analyzer / Kiwi 분석기 생성과 기본 분석기
include("analyze.jl")   # analysis, lemmas, sentence splitting, spacing / 형태소 분석, 기본형, 문장 분리, 띄어쓰기
include("extract.jl")   # new-word extraction / 신조어 추출
include("table.jl")     # Tables.jl / DataFrame input / 표(DataFrame) 입력

end # module
