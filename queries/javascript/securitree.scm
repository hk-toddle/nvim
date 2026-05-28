; ==============================================
; SecuriTree query: Find plannerElementSetData missing id
; Safe version
; ==============================================

(
  (pair
    key: (property_identifier) @key
    value: (object) @obj)      ; only matches if value is an object
  (#eq? @key "plannerElementSetData")
  (#not-match? @obj ".*\\bid\\b.*")   ; filters objects without "id"
) @issue
