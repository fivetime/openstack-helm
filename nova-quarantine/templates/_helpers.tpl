{{- define "nova-quarantine.check" }}
{{- if not (has .Values.mode (list "observe" "act")) }}
{{- fail "mode must be observe or act" }}
{{- end }}
{{- if not (regexMatch "^[a-z0-9]([a-z0-9-]*[a-z0-9])?$" .Values.driver.name) }}
{{- fail "driver.name is required: lower case letters, digits and hyphens" }}
{{- end }}
{{- if not .Values.nodeSelector }}
{{- fail "nodeSelector is required: it would otherwise select every node" }}
{{- end }}
{{- if not .Values.controller.nodeSelector }}
{{- fail "controller.nodeSelector is required: select nodes without tenant workload" }}
{{- end }}
{{- end }}

{{- define "nova-quarantine.env" }}
- {name: DRIVER, value: {{ required "driver.class is required" .Values.driver.class | quote }}}
{{- if .Values.gate.dir }}
- {name: NOVA_QUARANTINE_DIR, value: {{ .Values.gate.dir | quote }}}
{{- end }}
{{- if .Values.gate.tool }}
- {name: GATE_TOOL, value: {{ .Values.gate.tool | quote }}}
{{- end }}
{{- end }}
