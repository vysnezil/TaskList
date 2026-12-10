{{- define "mongodb.selectorLabels" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "mongodb.labels" -}}
{{ include "mongodb.selectorLabels" . }}
app.kubernetes.io/version: {{ .Values.image.tag | quote }}
app.kubernetes.io/component: database
app.kubernetes.io/part-of: tasklist
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version }}
{{- end }}

{{/* Password: explicit value > existing Secret (keep on upgrade) > random */}}
{{- define "mongodb.rootPassword" -}}
{{- $existing := lookup "v1" "Secret" .Release.Namespace .Release.Name }}
{{- if .Values.auth.rootPassword }}
{{- .Values.auth.rootPassword }}
{{- else if $existing }}
{{- index $existing.data "password" | b64dec }}
{{- else }}
{{- randAlphaNum 24 }}
{{- end }}
{{- end }}
