; extends

; The text between actions, parsed as one document in the language the
; template renders to. `set-gotmpl-host-lang!` (init.fnl) picks it from the
; file extension.
((text) @injection.content
  (#set-gotmpl-host-lang!)
  (#set! injection.combined))
