{{/*
Expand the name of the chart.
*/}}
{{- define "shop-frontend.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "shop-frontend.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}

{{/*
Common labels applied to every resource in this chart.
*/}}
{{- define "shop-frontend.labels" -}}
app: {{ include "shop-frontend.name" . }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
managed-by: helm
env: {{ .Values.env }}
{{- end }}

{{/*
Selector labels — stable subset used in matchLabels.
*/}}
{{- define "shop-frontend.selectorLabels" -}}
app: {{ include "shop-frontend.name" . }}
component: {{ .component }}
{{- end }}
